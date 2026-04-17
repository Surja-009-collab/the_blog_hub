package com.thebloghub.controller;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.Random;
import com.thebloghub.dao.UserDAO;
import com.thebloghub.model.User;
import com.thebloghub.util.EmailUtil;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fullName       = request.getParameter("fullName");
        String email          = request.getParameter("email");
        String password       = request.getParameter("password");
        String gender         = request.getParameter("gender");
        String dob            = request.getParameter("dob");
        String phone          = request.getParameter("phone");
        String role           = request.getParameter("role"); // "Author" or "Viewer"

        // ── FIX 1: normalize role to lowercase to match DB & servlet checks ──
        if (role == null || role.trim().isEmpty()) {
            role = "viewer";
        } else {
            role = role.trim().toLowerCase(); // "Author" → "author", "Viewer" → "viewer"
        }
        if (!role.equals("author") && !role.equals("viewer")) {
            role = "viewer"; // safe default
        }

        // Build user object
        User user = new User();
        user.setFullName(fullName);
        user.setEmail(email);
        user.setPassword(password);
        user.setRole(role);
        user.setGender(gender);
        user.setDob(dob);
        user.setPhone(phone);

        // ── FIX 2: Generate 6-digit OTP instead of UUID token link ──────────
        String otp = String.format("%06d", new Random().nextInt(999999));

        UserDAO dao = new UserDAO();
        boolean registered = dao.registerUserWithOtp(user, otp);

        if (registered) {
            try {
                // Send OTP email using existing sendOtpEmail method
                EmailUtil.sendOtpEmail(email, otp, fullName);
            } catch (Exception e) {
                e.printStackTrace();
            }

            // Store email in session so  page knows who to verify
            HttpSession session = request.getSession();
            session.setAttribute("pendingVerifyEmail", email);

            // Redirect to OTP entry page (no UI change on register.jsp itself)
            response.sendRedirect(request.getContextPath() + "/verify_email");
        } else {
            // Email already exists or DB error
            response.sendRedirect(request.getContextPath() + "/auth/register?error=exists");
        }
    }
}