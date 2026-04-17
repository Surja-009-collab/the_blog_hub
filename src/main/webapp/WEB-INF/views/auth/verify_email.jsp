<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Verify OTP - The Blog Hub</title>

<link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@400;600;700&display=swap" rel="stylesheet">

<style>
body{ font-family: 'Merriweather', serif; }
.auth-section{
    min-height:100vh; display:flex; justify-content:center; align-items:center;
    background:linear-gradient(135deg,#EAF2FF,#F4F8FF); padding:40px 20px;
}
.auth-box{
    width:100%; max-width:420px; background:white; padding:50px 55px;
    border-radius:18px; box-shadow:0 15px 40px rgba(0,0,0,0.08);
}
.auth-box h2{ text-align:center; font-size:28px; margin-bottom:10px; color:#3B82F6; }
.auth-subtitle{ text-align:center; margin-bottom:30px; color:#666; font-size:14px; }

.input-group{ width:100%; margin-bottom:20px; }
.input-group label{ display:block; margin-bottom:6px; font-size:14px; font-weight:600; }
.input-group input{
    width:100%; padding:13px 16px; border-radius:8px; border:2px solid #3B82F6;
    font-size:22px; outline:none; transition:0.3s; background:white;
    letter-spacing:10px; text-align:center; font-weight:700; color:#1D4ED8;
}
.input-group input:focus{
    box-shadow:0 0 0 3px rgba(59,130,246,0.15);
}
.auth-btn{
    width:100%; padding:12px; margin-top:10px; border:none; border-radius:10px;
    background:#3B82F6; color:white; font-weight:600; font-size:15px; cursor:pointer;
}
.auth-btn:hover{ background:#2563EB; }
.switch-text{ text-align:center; margin-top:20px; font-size:14px; }
.switch-text a{ color:#3B82F6; font-weight:600; text-decoration:none; }
.error-message{ color:red; font-size:13px; margin-top:8px; text-align:center; display:block; }
.timer-text{ text-align:center; font-size:13px; color:#6B7280; margin-bottom:16px; }
#countdown{ font-weight:700; color:#3B82F6; }
#countdown.expired{ color:red; }
</style>
</head>
<body>

<section class="auth-section">
<div class="auth-box">

    <h2>Verify Your Email</h2>
    <p class="auth-subtitle">Enter the 6-digit OTP sent to your email address</p>

    <%-- Show error from servlet if any --%>
    <% if (request.getAttribute("otpError") != null) { %>
        <span class="error-message"><%= request.getAttribute("otpError") %></span>
        <br>
    <% } %>

    <p class="timer-text">OTP expires in: <span id="countdown">2:00</span></p>

    <form action="${pageContext.request.contextPath}/verify_email" method="post"
          onsubmit="return validateOtp()">

        <div class="input-group">
            <label>OTP Code</label>
            <input type="text" id="otp" name="otp"
                   maxlength="6" placeholder="······"
                   autocomplete="one-time-code">
            <span class="error-message" id="otpFieldError"></span>
        </div>

        <button type="submit" class="auth-btn">Verify Account</button>
    </form>

    <p class="switch-text">
        Didn't receive it?
        <a href="${pageContext.request.contextPath}/auth/register">Register again</a>
    </p>

</div>
</section>

<script>
// ── Countdown timer (2 minutes) ──────────────────────────────────
let seconds = 120;
const el = document.getElementById("countdown");
const timer = setInterval(() => {
    seconds--;
    const m = Math.floor(seconds / 60);
    const s = seconds % 60;
    el.textContent = m + ":" + (s < 10 ? "0" : "") + s;
    if (seconds <= 0) {
        clearInterval(timer);
        el.textContent = "Expired";
        el.classList.add("expired");
    }
}, 1000);

// ── Basic client-side validation ─────────────────────────────────
function validateOtp() {
    const otp = document.getElementById("otp").value.trim();
    const err = document.getElementById("otpFieldError");
    if (!/^\d{6}$/.test(otp)) {
        err.textContent = "Please enter a valid 6-digit OTP";
        return false;
    }
    err.textContent = "";
    return true;
}
</script>

</body>
</html>
