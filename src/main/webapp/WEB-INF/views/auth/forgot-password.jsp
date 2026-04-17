<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Forgot Password - The Blog Hub</title>

<link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@300;400;600;700&display=swap" rel="stylesheet">

<%-- jQuery CDN --%>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

<style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
        font-family: 'Merriweather', serif;
        height: 100vh;
        display: flex;
        justify-content: center;
        align-items: center;
        background: linear-gradient(135deg, #F4F8FF 0%, #EAF2FF 100%);
    }
    .forgot-card {
        width: 420px;
        background: white;
        padding: 45px;
        border-radius: 20px;
        box-shadow: 0 15px 40px rgba(59, 130, 246, 0.1);
        text-align: center;
    }
    .forgot-card h2 { margin-bottom: 15px; color: #3B82F6; }
    .forgot-card p  { font-size: 14px; margin-bottom: 25px; color: #555; line-height: 1.6; }
    .form-group { margin-bottom: 20px; text-align: left; }
    .form-group input {
        width: 100%; padding: 12px 15px; border: 2px solid #3B82F6; border-radius: 10px;
        font-family: 'Merriweather', serif; font-size: 14px; color: #000;
    }
    .form-group input:focus {
        outline: none;
        box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.15);
    }
    .form-group input.input-error { border: 2px solid #EF4444 !important; }
    .error-message {
        color: #EF4444; font-size: 12px; margin-top: 6px;
        display: block; text-align: left;
    }
    .primary-btn {
        width: 100%; padding: 12px; background: #3B82F6; border: none; border-radius: 10px;
        color: white; font-weight: 600; cursor: pointer; transition: 0.3s;
        font-family: 'Merriweather', serif; font-size: 14px;
    }
    .primary-btn:hover { background: #2563EB; transform: translateY(-1px); }
    .primary-btn:disabled { background: #93C5FD; cursor: not-allowed; transform: none; }
    .back-link { margin-top: 20px; font-size: 14px; }
    .back-link a { color: #3B82F6; font-weight: 600; text-decoration: none; }
    .back-link a:hover { text-decoration: underline; }
    /* Status boxes — same pattern as login.jsp */
    .status-box {
        padding: 10px 14px; border-radius: 8px; margin-bottom: 20px;
        font-size: 13px; text-align: left;
    }
    .status-error   { color: #ff4d4d; background: #ffe6e6; border: 1px solid #ffcccc; }
    .status-success { color: #16a34a; background: #dcfce7; border: 1px solid #bbf7d0; }
</style>
</head>
<body>

<div class="forgot-card">
    <h2>Forgot Password?</h2>
    <p>Enter your registered email address and we'll send a 6-digit OTP to reset your password.</p>

    <%-- ── Status / Error messages ── --%>
    <c:if test="${param.error == 'email_required'}">
        <div class="status-box status-error"><b>Error:</b> Please enter your email address.</div>
    </c:if>
    <c:if test="${param.error == 'email_not_found'}">
        <div class="status-box status-error"><b>Error:</b> No account found with this email.</div>
    </c:if>
    <c:if test="${param.error == 'email_send_failed'}">
        <div class="status-box status-error"><b>Error:</b> Failed to send OTP. Please try again later.</div>
    </c:if>
    <c:if test="${param.error == 'account_blocked'}">
        <div class="status-box status-error">
            <b>Account Blocked:</b> Too many OTP requests. Please try again after 24 hours.
        </div>
    </c:if>
    <c:if test="${param.error == 'max_attempts'}">
        <div class="status-box status-error">
            <b>Limit Reached:</b> You have requested OTP 3 times. Your account is now blocked for 24 hours.
        </div>
    </c:if>
    <c:if test="${param.error == 'session_expired'}">
        <div class="status-box status-error"><b>Session Expired:</b> Please start again.</div>
    </c:if>

    <%-- ── Form ── --%>
    <form id="forgotForm"
          action="${pageContext.request.contextPath}/auth/forgot-password"
          method="post">

        <div class="form-group">
            <input type="email"
                   id="email"
                   name="email"
                   placeholder="Enter your registered email"
                   autocomplete="email">
            <span class="error-message" id="emailError"></span>
        </div>

        <button type="submit" class="primary-btn" id="sendOtpBtn">
            Send OTP
        </button>
    </form>

    <div class="back-link">
        <a href="${pageContext.request.contextPath}/auth/login">← Back to Login</a>
    </div>
</div>

<%-- ── jQuery Validation ── --%>
<script>
$(document).ready(function () {

    var $form   = $('#forgotForm');
    var $email  = $('#email');
    var $error  = $('#emailError');
    var $btn    = $('#sendOtpBtn');

    // ── Real-time validation while typing ──
    $email.on('input blur', function () {
        validateEmail();
    });

    // ── On submit ──
    $form.on('submit', function (e) {
        if (!validateEmail()) {
            e.preventDefault();
            return false;
        }
        // Disable button to prevent double-submit
        $btn.prop('disabled', true).text('Sending OTP...');
    });

    // ── Validate function ──
    function validateEmail() {
        var val = $email.val().trim();

        // Empty check
        if (val === '') {
            showError('Email address is required.');
            return false;
        }

        // Basic format check
        var emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!emailRegex.test(val)) {
            showError('Please enter a valid email address.');
            return false;
        }

        clearError();
        return true;
    }

    function showError(msg) {
        $email.addClass('input-error');
        $error.text(msg);
    }

    function clearError() {
        $email.removeClass('input-error');
        $error.text('');
    }
});
</script>

</body>
</html>
