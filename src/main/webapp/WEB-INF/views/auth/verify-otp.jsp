<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Verify OTP - The Blog Hub</title>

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
    .otp-card {
        width: 440px;
        background: white;
        padding: 45px;
        border-radius: 20px;
        box-shadow: 0 15px 40px rgba(59, 130, 246, 0.1);
        text-align: center;
    }
    .otp-card h2   { margin-bottom: 10px; color: #3B82F6; }
    .otp-card .subtitle {
        font-size: 13px; color: #6B7280; margin-bottom: 8px; line-height: 1.6;
    }
    .email-display {
        font-size: 13px; color: #3B82F6; font-weight: 600;
        background: #EFF6FF; padding: 6px 14px; border-radius: 20px;
        display: inline-block; margin-bottom: 28px;
    }

    /* ── 6 OTP boxes ── */
    .otp-boxes {
        display: flex;
        gap: 10px;
        justify-content: center;
        margin-bottom: 10px;
    }
    .otp-boxes input {
        width: 52px; height: 58px;
        border: 2px solid #3B82F6; border-radius: 12px;
        font-size: 24px; font-weight: 700; text-align: center;
        font-family: 'Merriweather', serif; color: #1D4ED8;
        outline: none; transition: all 0.2s;
        background: white;
    }
    .otp-boxes input:focus {
        border-color: #1D4ED8;
        box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.2);
        transform: translateY(-2px);
    }
    .otp-boxes input.input-error {
        border-color: #EF4444 !important;
        background: #FFF5F5;
        animation: shake 0.3s ease;
    }
    .otp-boxes input.input-success {
        border-color: #22C55E !important;
        background: #F0FDF4;
    }

    @keyframes shake {
        0%, 100% { transform: translateX(0); }
        25%  { transform: translateX(-4px); }
        75%  { transform: translateX(4px); }
    }

    .otp-error-msg {
        color: #EF4444; font-size: 12px; margin-bottom: 14px;
        min-height: 18px; display: block;
    }

    /* ── Timer ── */
    .timer-wrap {
        margin-bottom: 24px;
        font-size: 13px; color: #6B7280;
    }
    #timerDisplay {
        font-weight: 700; color: #3B82F6;
        font-size: 16px;
    }
    #timerDisplay.expired { color: #EF4444; }
    .timer-bar-track {
        height: 4px; background: #E5E7EB; border-radius: 99px;
        margin-top: 8px; overflow: hidden;
    }
    .timer-bar-fill {
        height: 100%; background: #3B82F6;
        border-radius: 99px; transition: width 1s linear;
        width: 100%;
    }

    /* ── Buttons ── */
    .primary-btn {
        width: 100%; padding: 12px; background: #3B82F6; border: none;
        border-radius: 10px; color: white; font-weight: 600; cursor: pointer;
        transition: 0.3s; font-family: 'Merriweather', serif; font-size: 14px;
        margin-bottom: 12px;
    }
    .primary-btn:hover  { background: #2563EB; transform: translateY(-1px); }
    .primary-btn:disabled { background: #93C5FD; cursor: not-allowed; transform: none; }

    .resend-btn {
        background: none; border: 2px solid #3B82F6; color: #3B82F6;
        width: 100%; padding: 11px; border-radius: 10px; font-weight: 600;
        cursor: pointer; font-family: 'Merriweather', serif; font-size: 14px;
        transition: 0.3s;
    }
    .resend-btn:hover:not(:disabled) { background: #EFF6FF; }
    .resend-btn:disabled { opacity: 0.45; cursor: not-allowed; }

    /* ── Status boxes ── */
    .status-box {
        padding: 10px 14px; border-radius: 8px;
        margin-bottom: 20px; font-size: 13px; text-align: left;
    }
    .status-error   { color: #ff4d4d; background: #ffe6e6; border: 1px solid #ffcccc; }
    .status-success { color: #16a34a; background: #dcfce7; border: 1px solid #bbf7d0; }
    .status-info    { color: #1D4ED8; background: #EFF6FF; border: 1px solid #BFDBFE; }

    .back-link { margin-top: 18px; font-size: 13px; }
    .back-link a { color: #3B82F6; font-weight: 600; text-decoration: none; }
    .back-link a:hover { text-decoration: underline; }

    /* Attempts badge */
    .attempts-info {
        font-size: 12px; color: #9CA3AF; margin-bottom: 18px;
    }
    .attempts-info span { color: #EF4444; font-weight: 700; }
</style>
</head>
<body>

<div class="otp-card">
    <h2>Enter OTP</h2>
    <p class="subtitle">
        A 6-digit code has been sent to your email.
    </p>
    <div class="email-display">
        <%-- Show masked email from session --%>
        ${sessionScope.otpEmail}
    </div>

    <%-- ── Status messages ── --%>
    <c:if test="${param.status == 'otp_sent'}">
        <div class="status-box status-success"><b>OTP Sent!</b> Check your inbox.</div>
    </c:if>
    <c:if test="${param.status == 'otp_resent'}">
        <div class="status-box status-success"><b>OTP Resent!</b> Check your inbox again.</div>
    </c:if>
    <c:if test="${param.error == 'wrong_otp'}">
        <div class="status-box status-error" id="wrongOtpBox">
            <b>Wrong OTP!</b> The code you entered is incorrect. Please try again.
        </div>
    </c:if>
    <c:if test="${param.error == 'otp_expired'}">
        <div class="status-box status-error"><b>OTP Expired!</b> Please request a new OTP.</div>
    </c:if>
    <c:if test="${param.error == 'account_blocked'}">
        <div class="status-box status-error">
            <b>Account Blocked!</b> Too many OTP requests. Please try again after 24 hours.
        </div>
    </c:if>
    <c:if test="${param.error == 'max_attempts'}">
        <div class="status-box status-error">
            <b>Limit Reached!</b> You can only generate OTP 3 times. Account blocked for 24 hours.
        </div>
    </c:if>
    <c:if test="${param.error == 'session_expired'}">
        <div class="status-box status-error"><b>Session Expired.</b> Please start the process again.</div>
    </c:if>
    <c:if test="${param.error == 'email_send_failed'}">
        <div class="status-box status-error"><b>Email Error:</b> Could not send OTP. Please try again.</div>
    </c:if>

    <%-- ── OTP Form ── --%>
    <form id="otpForm"
          action="${pageContext.request.contextPath}/auth/verify-otp"
          method="post">

        <%-- Hidden field — assembled by JS before submit --%>
        <input type="hidden" name="otp" id="otpHidden">

        <div class="otp-boxes">
            <input type="text" maxlength="1" class="otp-digit" id="d1" autocomplete="off" inputmode="numeric">
            <input type="text" maxlength="1" class="otp-digit" id="d2" autocomplete="off" inputmode="numeric">
            <input type="text" maxlength="1" class="otp-digit" id="d3" autocomplete="off" inputmode="numeric">
            <input type="text" maxlength="1" class="otp-digit" id="d4" autocomplete="off" inputmode="numeric">
            <input type="text" maxlength="1" class="otp-digit" id="d5" autocomplete="off" inputmode="numeric">
            <input type="text" maxlength="1" class="otp-digit" id="d6" autocomplete="off" inputmode="numeric">
        </div>

        <span class="otp-error-msg" id="otpClientError"></span>

        <%-- Attempts info --%>
        <div class="attempts-info">
            OTP can be generated maximum <span>3 times</span>. After that, account is locked 24 hrs.
        </div>

        <%-- Timer --%>
        <div class="timer-wrap">
            OTP expires in: <span id="timerDisplay">01:00</span>
            <div class="timer-bar-track">
                <div class="timer-bar-fill" id="timerBar"></div>
            </div>
        </div>

        <button type="submit" class="primary-btn" id="verifyBtn">Verify OTP</button>
    </form>

    <%-- Resend OTP form (separate POST) --%>
    <form id="resendForm"
          action="${pageContext.request.contextPath}/auth/resend-otp"
          method="post">
        <button type="submit" class="resend-btn" id="resendBtn" disabled>
            Resend OTP
        </button>
    </form>

    <div class="back-link">
        <a href="${pageContext.request.contextPath}/auth/forgot-password">← Back</a>
    </div>
</div>

<script>
$(document).ready(function () {

    var TOTAL_SECONDS = 60;
    var remaining    = TOTAL_SECONDS;
    var timerInterval;
    var timerExpired = false;

    // ── Start countdown ──────────────────────────────────────────
    function startTimer() {
        timerExpired = false;
        remaining    = TOTAL_SECONDS;
        $('#resendBtn').prop('disabled', true);
        $('#verifyBtn').prop('disabled', false);
        updateTimerDisplay();

        timerInterval = setInterval(function () {
            remaining--;
            updateTimerDisplay();
            if (remaining <= 0) {
                clearInterval(timerInterval);
                timerExpired = true;
                $('#timerDisplay').addClass('expired').text('Expired');
                $('#timerBar').css('width', '0%');
                $('#resendBtn').prop('disabled', false);
                $('#verifyBtn').prop('disabled', true);
                setAllDigitState('error');
            }
        }, 1000);
    }

    function updateTimerDisplay() {
        var mins = Math.floor(remaining / 60);
        var secs = remaining % 60;
        var label = (mins < 10 ? '0' : '') + mins + ':' + (secs < 10 ? '0' : '') + secs;
        $('#timerDisplay').text(label);
        var pct = (remaining / TOTAL_SECONDS) * 100;
        $('#timerBar').css('width', pct + '%');
        // Bar colour: green → orange → red
        if (pct > 50) {
            $('#timerBar').css('background', '#3B82F6');
        } else if (pct > 20) {
            $('#timerBar').css('background', '#F59E0B');
        } else {
            $('#timerBar').css('background', '#EF4444');
        }
    }

    startTimer();

    // ── OTP digit input behaviour ────────────────────────────────
    var $digits = $('.otp-digit');

    $digits.on('keydown', function (e) {
        var $this = $(this);
        var idx   = $digits.index($this);

        // Allow only digits and control keys
        if (e.key === 'Backspace') {
            if ($this.val() === '' && idx > 0) {
                $digits.eq(idx - 1).val('').focus();
            } else {
                $this.val('');
            }
            clearErrors();
            e.preventDefault();
            return;
        }
        if (e.key === 'ArrowLeft'  && idx > 0) { $digits.eq(idx - 1).focus(); return; }
        if (e.key === 'ArrowRight' && idx < 5) { $digits.eq(idx + 1).focus(); return; }

        // Block non-numeric
        if (!/^\d$/.test(e.key)) { e.preventDefault(); return; }
    });

    $digits.on('input', function () {
        var $this = $(this);
        var val   = $this.val().replace(/\D/g, '');
        $this.val(val.slice(0, 1)); // only 1 digit

        clearErrors();

        // Handle paste of 6 digits
        if (val.length > 1) {
            distributeOtp(val);
            return;
        }

        // Auto-advance to next box
        var idx = $digits.index($this);
        if (val && idx < 5) {
            $digits.eq(idx + 1).focus();
        }

        // Auto-submit when all 6 filled
        if (getFullOtp().length === 6) {
            submitOtp();
        }
    });

    // Handle paste event anywhere on the form
    $digits.on('paste', function (e) {
        e.preventDefault();
        var pasted = (e.originalEvent.clipboardData || window.clipboardData)
                        .getData('text').replace(/\D/g, '').slice(0, 6);
        if (pasted) distributeOtp(pasted);
    });

    function distributeOtp(str) {
        var digits = str.replace(/\D/g, '').slice(0, 6).split('');
        $digits.each(function (i) {
            $(this).val(digits[i] || '');
        });
        // Focus the next empty or last
        var lastFilled = Math.min(digits.length, 5);
        $digits.eq(lastFilled).focus();
        if (getFullOtp().length === 6) submitOtp();
    }

    function getFullOtp() {
        return $digits.map(function () { return $(this).val(); }).get().join('');
    }

    // ── Validate + submit ─────────────────────────────────────────
    function submitOtp() {
        var otp = getFullOtp();

        if (timerExpired) {
            showClientError('OTP has expired. Please request a new one.');
            setAllDigitState('error');
            return false;
        }

        if (otp.length < 6) {
            showClientError('Please enter all 6 digits.');
            setAllDigitState('error');
            return false;
        }

        $('#otpHidden').val(otp);
        setAllDigitState('success');
        $('#verifyBtn').prop('disabled', true).text('Verifying...');
        $('#otpForm')[0].submit();
        return true;
    }

    $('#otpForm').on('submit', function (e) {
        e.preventDefault();
        submitOtp();
    });

    // ── Helpers ───────────────────────────────────────────────────
    function showClientError(msg) {
        $('#otpClientError').text(msg);
    }
    function clearErrors() {
        $('#otpClientError').text('');
        $digits.removeClass('input-error input-success');
    }
    function setAllDigitState(state) {
        $digits.removeClass('input-error input-success');
        if (state === 'error')   $digits.addClass('input-error');
        if (state === 'success') $digits.addClass('input-success');
    }

    // ── Focus first box on load ───────────────────────────────────
    $digits.eq(0).focus();

    // ── Resend clears timer ───────────────────────────────────────
    $('#resendForm').on('submit', function () {
        clearInterval(timerInterval);
        // Let it submit; the redirect back to this page will restart timer
    });
});
</script>

</body>
</html>
