<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Reset Password - The Blog Hub</title>

<link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@300;400;600;700&display=swap" rel="stylesheet">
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
    .reset-card {
        width: 420px;
        background: white;
        padding: 45px;
        border-radius: 20px;
        box-shadow: 0 15px 40px rgba(59, 130, 246, 0.1);
        text-align: center;
    }
    .reset-card h2 { margin-bottom: 10px; color: #3B82F6; }
    .reset-card p  { font-size: 14px; margin-bottom: 28px; color: #555; line-height: 1.6; }

    .form-group { margin-bottom: 20px; text-align: left; }
    .form-group label {
        display: block; font-size: 12px; color: #6B7280;
        margin-bottom: 6px; font-weight: 600; letter-spacing: 0.5px;
    }
    /* Wrapper keeps eye icon locked to input regardless of content below */
    .input-wrap { position: relative; }
    .input-wrap input {
        width: 100%; padding: 12px 44px 12px 15px;
        border: 2px solid #3B82F6; border-radius: 10px;
        font-family: 'Merriweather', serif; font-size: 14px; color: #000;
        background: white;
    }
    .input-wrap input:focus {
        outline: none;
        box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.15);
    }
    .input-wrap input.input-error   { border: 2px solid #EF4444 !important; }
    .input-wrap input.input-success { border: 2px solid #22C55E !important; }

    /* Hide browser's native password reveal button (Edge, Chrome, IE) */
    input[type="password"]::-ms-reveal,
    input[type="password"]::-ms-clear,
    input[type="password"]::-webkit-contacts-auto-fill-button,
    input[type="password"]::-webkit-credentials-auto-fill-button {
        display: none !important;
        visibility: hidden;
        pointer-events: none;
    }

    /* Eye toggle — always sits inside input on the right */
    .toggle-eye {
        position: absolute;
        top: 50%; right: 14px;
        transform: translateY(-50%);
        cursor: pointer; color: #9CA3AF;
        user-select: none; line-height: 1;
        display: flex; align-items: center;
    }
    .toggle-eye:hover { color: #3B82F6; }

    .error-message  { color: #EF4444; font-size: 12px; margin-top: 5px; display: block; }
    .success-message { color: #22C55E; font-size: 12px; margin-top: 5px; display: block; }

    /* Password strength bar */
    .strength-bar {
        display: flex; gap: 4px; margin-top: 8px;
    }
    .strength-segment {
        flex: 1; height: 4px; background: #E5E7EB; border-radius: 99px;
        transition: background 0.3s;
    }
    .strength-label {
        font-size: 11px; margin-top: 4px; color: #9CA3AF; text-align: right;
    }

    .primary-btn {
        width: 100%; padding: 12px; background: #3B82F6; border: none;
        border-radius: 10px; color: white; font-weight: 600; cursor: pointer;
        transition: 0.3s; font-family: 'Merriweather', serif; font-size: 14px;
    }
    .primary-btn:hover { background: #2563EB; transform: translateY(-1px); }
    .primary-btn:disabled { background: #93C5FD; cursor: not-allowed; transform: none; }

    .status-box {
        padding: 10px 14px; border-radius: 8px;
        margin-bottom: 20px; font-size: 13px; text-align: left;
    }
    .status-error { color: #ff4d4d; background: #ffe6e6; border: 1px solid #ffcccc; }

    .back-link { margin-top: 18px; font-size: 13px; }
    .back-link a { color: #3B82F6; font-weight: 600; text-decoration: none; }
    .back-link a:hover { text-decoration: underline; }

    /* Success tick (shown after reset) */
    .success-icon {
        display: none;
        font-size: 48px; margin-bottom: 16px;
    }
</style>
</head>
<body>

<div class="reset-card">
    <div class="success-icon" id="successIcon">✅</div>
    <h2 id="cardTitle">Reset Password</h2>
    <p id="cardSubtitle">Create a new strong password for your account.</p>

    <%-- ── Error messages ── --%>
    <c:if test="${param.error == 'password_mismatch'}">
        <div class="status-box status-error"><b>Error:</b> Passwords do not match.</div>
    </c:if>
    <c:if test="${param.error == 'password_too_short'}">
        <div class="status-box status-error"><b>Error:</b> Password must be at least 6 characters.</div>
    </c:if>
    <c:if test="${param.error == 'reset_failed'}">
        <div class="status-box status-error"><b>Error:</b> Password reset failed. Please try again.</div>
    </c:if>
    <c:if test="${param.error == 'otp_required'}">
        <div class="status-box status-error"><b>Unauthorized:</b> Please complete OTP verification first.</div>
    </c:if>

    <%-- ── Form ── --%>
    <form id="resetForm"
          action="${pageContext.request.contextPath}/auth/reset-password"
          method="post">

        <div class="form-group">
            <label for="newPassword">New Password</label>
            <div class="input-wrap">
                <input type="password" id="newPassword" name="newPassword"
                       placeholder="At least 6 characters" autocomplete="new-password">
                <span class="toggle-eye" id="toggleNew"><svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg></span>
            </div>
            <div class="strength-bar">
                <div class="strength-segment" id="s1"></div>
                <div class="strength-segment" id="s2"></div>
                <div class="strength-segment" id="s3"></div>
                <div class="strength-segment" id="s4"></div>
            </div>
            <div class="strength-label" id="strengthLabel"></div>
            <span class="error-message" id="newPassError"></span>
        </div>

        <div class="form-group">
            <label for="confirmPassword">Confirm Password</label>
            <div class="input-wrap">
                <input type="password" id="confirmPassword" name="confirmPassword"
                       placeholder="Re-enter new password" autocomplete="new-password">
                <span class="toggle-eye" id="toggleConfirm"><svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg></span>
            </div>
            <span class="error-message"  id="confirmPassError"></span>
            <span class="success-message" id="confirmPassMatch" style="display:none;">✓ Passwords match</span>
        </div>

        <button type="submit" class="primary-btn" id="resetBtn">Reset Password</button>
    </form>

    <div class="back-link">
        <a href="${pageContext.request.contextPath}/auth/login">← Back to Login</a>
    </div>
</div>

<script>
$(document).ready(function () {

    var $newPass     = $('#newPassword');
    var $confirmPass = $('#confirmPassword');
    var $newErr      = $('#newPassError');
    var $confErr     = $('#confirmPassError');
    var $confMatch   = $('#confirmPassMatch');
    var $btn         = $('#resetBtn');

    var eyeOpen = '<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>';
    var eyeOff  = '<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"/><path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"/><line x1="1" y1="1" x2="23" y2="23"/></svg>';

    // ── Toggle eye for new password ──
    $('#toggleNew').on('click', function () {
        var type = $newPass.attr('type') === 'password' ? 'text' : 'password';
        $newPass.attr('type', type);
        $(this).html(type === 'text' ? eyeOff : eyeOpen);
    });

    // ── Toggle eye for confirm password ──
    $('#toggleConfirm').on('click', function () {
        var type = $confirmPass.attr('type') === 'password' ? 'text' : 'password';
        $confirmPass.attr('type', type);
        $(this).html(type === 'text' ? eyeOff : eyeOpen);
    });

    // ── Password strength ────────────────────────────────────────
    $newPass.on('input', function () {
        var val = $(this).val();
        var score = 0;
        if (val.length >= 6)  score++;
        if (val.length >= 10) score++;
        if (/[A-Z]/.test(val) && /[a-z]/.test(val)) score++;
        if (/\d/.test(val) || /[\W_]/.test(val))     score++;

        var colors  = ['#EF4444', '#F59E0B', '#3B82F6', '#22C55E'];
        var labels  = ['Weak', 'Fair', 'Good', 'Strong'];
        for (var i = 1; i <= 4; i++) {
            var seg = $('#s' + i);
            seg.css('background', i <= score ? colors[score - 1] : '#E5E7EB');
        }
        $('#strengthLabel').text(score > 0 ? labels[score - 1] : '')
                           .css('color', score > 0 ? colors[score - 1] : '#9CA3AF');

        validateNewPass();
        if ($confirmPass.val()) validateConfirm();
    });

    $newPass.on('blur', validateNewPass);
    $confirmPass.on('input blur', validateConfirm);

    function validateNewPass() {
        var val = $newPass.val();
        if (val === '') {
            $newErr.text('Password is required.');
            $newPass.addClass('input-error').removeClass('input-success');
            return false;
        }
        if (val.length < 6) {
            $newErr.text('Password must be at least 6 characters.');
            $newPass.addClass('input-error').removeClass('input-success');
            return false;
        }
        $newErr.text('');
        $newPass.removeClass('input-error').addClass('input-success');
        return true;
    }

    function validateConfirm() {
        var newVal  = $newPass.val();
        var confVal = $confirmPass.val();
        if (confVal === '') {
            $confErr.text('Please confirm your password.');
            $confMatch.hide();
            $confirmPass.addClass('input-error').removeClass('input-success');
            return false;
        }
        if (newVal !== confVal) {
            $confErr.text('Passwords do not match.');
            $confMatch.hide();
            $confirmPass.addClass('input-error').removeClass('input-success');
            return false;
        }
        $confErr.text('');
        $confMatch.show();
        $confirmPass.removeClass('input-error').addClass('input-success');
        return true;
    }

    // ── Form submit validation ────────────────────────────────────
    $('#resetForm').on('submit', function (e) {
        var v1 = validateNewPass();
        var v2 = validateConfirm();
        if (!v1 || !v2) {
            e.preventDefault();
            return false;
        }
        $btn.prop('disabled', true).text('Resetting...');
    });
});
</script>

</body>
</html>
