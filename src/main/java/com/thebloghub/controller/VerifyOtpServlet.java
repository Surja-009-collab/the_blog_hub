package com.thebloghub.controller;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import com.thebloghub.dao.UserDAO;


@WebServlet("/verify_email")
public class VerifyOtpServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // If no pending email in session, redirect back to register
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("pendingVerifyEmail") == null) {
            response.sendRedirect(request.getContextPath() + "/auth/register");
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/auth/verify_email.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("pendingVerifyEmail") == null) {
            response.sendRedirect(request.getContextPath() + "/auth/register");
            return;
        }

        String email      = (String) session.getAttribute("pendingVerifyEmail");
        String enteredOtp = request.getParameter("otp");

        UserDAO dao = new UserDAO();
        int result  = dao.verifyRegistrationOtp(email, enteredOtp); // returns 1=ok, 0=wrong, -1=expired

        if (result == 1) {
            // OTP correct → mark user as verified
            dao.activateUser(email);
            session.removeAttribute("pendingVerifyEmail");

            // Forward to success page (your existing check-email.jsp can be reused,
            // or forward to login with a success param)
            response.sendRedirect(request.getContextPath() + "/auth/login?verified=true");

        } else if (result == -1) {
            // OTP expired
            request.setAttribute("otpError", "OTP has expired (valid for 2 minutes). Please register again.");
            request.getRequestDispatcher("/WEB-INF/views/auth/verify_email.jsp")
                   .forward(request, response);

        } else {
            // Wrong OTP
            request.setAttribute("otpError", "Invalid OTP. Please check and try again.");
            request.getRequestDispatcher("/WEB-INF/views/auth/verify_email.jsp")
                   .forward(request, response);
        }
    }
}