package com.thebloghub.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import jakarta.servlet.http.HttpSession;
import com.thebloghub.dao.UserDAO;
import com.thebloghub.model.User;
import com.thebloghub.util.EmailUtil;

@Controller
@RequestMapping("/auth")
public class AuthController {

    // ------------------ GET MAPPINGS ------------------
    @GetMapping("/landing")
    public String landing() {
        return "auth/landing";
    }

    @GetMapping("/login")
    public String login() {
        return "auth/login";
    }

    @GetMapping("/register")
    public String register() {
        return "auth/register";
    }

    @GetMapping("/forgot-password")
    public String forgotPassword() {
        return "auth/forgot-password";
    }

    @GetMapping("/verify-otp")
    public String verifyOtpPage(HttpSession session) {
        // If no OTP session exists, redirect back
        if (session.getAttribute("otpEmail") == null) {
            return "redirect:/auth/forgot-password?error=session_expired";
        }
        return "auth/verify-otp";
    }

    @GetMapping("/reset-password")
    public String resetPasswordPage(HttpSession session) {
        // Only allow if OTP was verified
        if (session.getAttribute("otpVerified") == null
                || !(boolean) session.getAttribute("otpVerified")) {
            return "redirect:/auth/forgot-password?error=otp_required";
        }
        return "auth/reset-password";
    }

    // ------------------ LOGIN LOGIC ------------------
    @PostMapping("/login")
    public String processLogin(
            @RequestParam("email") String email,
            @RequestParam("password") String password,
            HttpSession session) {

        if (email == null || email.isEmpty() || password == null || password.isEmpty()) {
            return "redirect:/auth/login?error=empty_fields";
        }

        UserDAO dao = new UserDAO();
        User user = dao.validateUser(email, password);

        if (user != null) {
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId());
            session.setAttribute("userEmail", user.getEmail());
            session.setAttribute("userRole", user.getRole());

            if ("admin".equalsIgnoreCase(user.getRole())) {
                return "redirect:/admin/dashboard";
            } else if ("author".equalsIgnoreCase(user.getRole())) {
                return "redirect:/author/home";
            } else {
                return "redirect:/viewer/home";  // viewer goes here
            }
        } else {
            return "redirect:/auth/login?error=invalid_credentials";
        }
    }

    // ------------------ REGISTER ------------------
    @PostMapping("/register")
    public String processRegister() {
        return "redirect:/auth/login?status=registered";
    }

    // ------------------ FORGOT PASSWORD: STEP 1 — Send OTP ------------------
    /**
     * POST /auth/forgot-password
     * Checks if email exists → generates 6-digit OTP → sends email → stores in session.
     * Tracks attempt count; blocks account after 3 attempts within 24 hours.
     */
    @PostMapping("/forgot-password")
    public String processForgotPassword(
            @RequestParam("email") String email,
            HttpSession session) {

        if (email == null || email.trim().isEmpty()) {
            return "redirect:/auth/forgot-password?error=email_required";
        }

        email = email.trim().toLowerCase();
        UserDAO dao = new UserDAO();

        // 1. Check if user exists
        User user = dao.getUserByEmail(email);
        if (user == null) {
            return "redirect:/auth/forgot-password?error=email_not_found";
        }

        // 2. Check if account is blocked
        if (dao.isOtpBlocked(email)) {
            return "redirect:/auth/forgot-password?error=account_blocked";
        }

        // 3. Check attempt count (max 3 per 24 hours)
        int attempts = dao.getOtpAttemptCount(email);
        if (attempts >= 3) {
            dao.blockOtpForUser(email); // Block for 24 hours
            return "redirect:/auth/forgot-password?error=max_attempts";
        }

        // 4. Generate 6-digit OTP
        String otp = String.valueOf((int)(Math.random() * 900000) + 100000);

        // 5. Save OTP in DB with timestamp + increment attempt count
        dao.saveOtp(email, otp);

        // 6. Send OTP via email
        try {
            EmailUtil.sendOtpEmail(email, otp, user.getFullName());
        } catch (Exception e) {
            e.printStackTrace();
            return "redirect:/auth/forgot-password?error=email_send_failed";
        }

        // 7. Store email in session (NOT the OTP — always verify from DB)
        session.setAttribute("otpEmail", email);
        session.setAttribute("otpVerified", false);
        session.removeAttribute("otpGenTime"); // legacy cleanup

        // Store timestamp for client-side 60-second countdown
        session.setAttribute("otpSentAt", System.currentTimeMillis());

        return "redirect:/auth/verify-otp?status=otp_sent";
    }

    // ------------------ FORGOT PASSWORD: STEP 2 — Verify OTP ------------------
    /**
     * POST /auth/verify-otp
     * Verifies submitted OTP against DB. Max 3 wrong attempts → block.
     */
    @PostMapping("/verify-otp")
    public String processVerifyOtp(
            @RequestParam("otp") String otp,
            HttpSession session) {

        String email = (String) session.getAttribute("otpEmail");
        if (email == null) {
            return "redirect:/auth/forgot-password?error=session_expired";
        }

        UserDAO dao = new UserDAO();

        // Check if OTP is expired (10 minutes validity)
        if (dao.isOtpExpired(email)) {
            return "redirect:/auth/verify-otp?error=otp_expired";
        }

        // Verify OTP
        boolean valid = dao.verifyOtp(email, otp.trim());

        if (valid) {
            // Mark OTP as used and set verified flag in session
            dao.markOtpUsed(email);
            session.setAttribute("otpVerified", true);
            return "redirect:/auth/reset-password";
        } else {
            return "redirect:/auth/verify-otp?error=wrong_otp";
        }
    }

    // ------------------ FORGOT PASSWORD: STEP 3 — Reset Password ------------------
    /**
     * POST /auth/reset-password
     * Updates password only if OTP was verified in this session.
     */
    @PostMapping("/reset-password")
    public String processResetPassword(
            @RequestParam("newPassword") String newPassword,
            @RequestParam("confirmPassword") String confirmPassword,
            HttpSession session) {

        // Guard: OTP must have been verified
        Boolean verified = (Boolean) session.getAttribute("otpVerified");
        String email     = (String)  session.getAttribute("otpEmail");

        if (verified == null || !verified || email == null) {
            return "redirect:/auth/forgot-password?error=otp_required";
        }

        if (!newPassword.equals(confirmPassword)) {
            return "redirect:/auth/reset-password?error=password_mismatch";
        }

        if (newPassword.length() < 6) {
            return "redirect:/auth/reset-password?error=password_too_short";
        }

        UserDAO dao = new UserDAO();
        boolean result = dao.resetPassword(email, newPassword);

        if (result) {
            // Clean up session
            session.removeAttribute("otpEmail");
            session.removeAttribute("otpVerified");
            session.removeAttribute("otpSentAt");
            return "redirect:/auth/login?status=password_reset";
        }

        return "redirect:/auth/reset-password?error=reset_failed";
    }

    // ------------------ RESEND OTP ------------------
    /**
     * POST /auth/resend-otp
     * Allows resending OTP (still counts as an attempt).
     */
    @PostMapping("/resend-otp")
    public String resendOtp(HttpSession session) {
        String email = (String) session.getAttribute("otpEmail");
        if (email == null) {
            return "redirect:/auth/forgot-password?error=session_expired";
        }

        UserDAO dao = new UserDAO();

        if (dao.isOtpBlocked(email)) {
            return "redirect:/auth/verify-otp?error=account_blocked";
        }

        int attempts = dao.getOtpAttemptCount(email);
        if (attempts >= 3) {
            dao.blockOtpForUser(email);
            return "redirect:/auth/verify-otp?error=max_attempts";
        }

        String otp = String.valueOf((int)(Math.random() * 900000) + 100000);
        dao.saveOtp(email, otp);

        User user = dao.getUserByEmail(email);
        try {
            EmailUtil.sendOtpEmail(email, otp, user != null ? user.getFullName() : "User");
        } catch (Exception e) {
            e.printStackTrace();
            return "redirect:/auth/verify-otp?error=email_send_failed";
        }

        session.setAttribute("otpSentAt", System.currentTimeMillis());
        return "redirect:/auth/verify-otp?status=otp_resent";
    }

    // ------------------ LOGOUT ------------------
    @GetMapping("/logout")
    public String logout(HttpSession session) {
        if (session != null) {
            session.invalidate();
        }
        return "redirect:/auth/login?status=logged_out";
    }
}