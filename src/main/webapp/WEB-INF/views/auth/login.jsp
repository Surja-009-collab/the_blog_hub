<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Login - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@300;400;600;700&display=swap" rel="stylesheet">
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
        .login-card {
            width: 420px;
            background: white;
            padding: 45px;
            border-radius: 20px;
            box-shadow: 0 15px 40px rgba(59, 130, 246, 0.1);
            text-align: center;
        }
        .login-card h2 { margin-bottom: 30px; color: #3B82F6; }
        .form-group { margin-bottom: 20px; }
        .form-group input {
            width: 100%; padding: 12px 15px; border: 2px solid #3B82F6; border-radius: 10px;
            font-family: 'Merriweather', serif; font-size: 14px; color: #000; background: white;
        }
        .form-group input:focus {
            outline: none; box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.15);
        }
        .extra-options {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 20px; font-size: 14px;
        }
        .extra-options label { display: flex; align-items: center; gap: 6px; cursor: pointer; }
        .extra-options input[type="checkbox"] { accent-color: #3B82F6; }
        .forgot-link { color: #3B82F6; text-decoration: none; font-weight: 600; }
        .forgot-link:hover { text-decoration: underline; }
        .primary-btn {
            width: 100%; padding: 12px; background: #3B82F6; border: none; border-radius: 10px;
            color: white; font-weight: 600; cursor: pointer; transition: 0.3s;
            font-family: 'Merriweather', serif;
        }
        .primary-btn:hover { background: #2563EB; }
        .auth-footer { margin-top: 20px; font-size: 14px; }
        .auth-footer a { color: #3B82F6; font-weight: 600; text-decoration: none; }
        .error-message {
            color: red; font-size: 13px; margin-top: 5px; text-align: left;
        }
        .input-error { border: 2px solid red !important; }
        .status-box {
            padding: 10px; border-radius: 8px; margin-bottom: 20px; font-size: 13px;
        }
        .back-btn {
    display: block;
    width: 100%;
    margin-top: 15px;
    padding: 12px;
    text-align: center;
    border-radius: 10px;
    border: 2px solid #3B82F6;
    color: #3B82F6;
    font-weight: 600;
    text-decoration: none;
    font-family: 'Merriweather', serif;
    transition: all 0.3s ease;
}

.back-btn:hover {
    background: #3B82F6;
    color: white;
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(59, 130, 246, 0.2);
}
    </style>
</head>
<body>

<div class="login-card">
    <h2>Login to The Blog Hub</h2>

    <%-- Error/Status Messages --%>
    <c:if test="${param.error == 'invalid_credentials'}">
        <div class="status-box" style="color: #ff4d4d; background: #ffe6e6; border: 1px solid #ffcccc;">
            <b>Error:</b> Invalid Email or Password!
        </div>
    </c:if>

    <c:if test="${param.error == 'please_login'}">
        <div class="status-box" style="color: #3B82F6; background: #EAF2FF; border: 1px solid #d0e2ff;">
            Please login first to access the dashboard.
        </div>
    </c:if>

    <form id="loginForm" action="${pageContext.request.contextPath}/auth/login" method="post" onsubmit="return validateForm()">
        <div class="form-group">
            <input type="email" id="email" name="email" placeholder="Email Address">
            <span class="error-message" id="emailError"></span>
        </div>

        <div class="form-group">
            <input type="password" id="password" name="password" placeholder="Password">
            <span class="error-message" id="passwordError"></span>
        </div>

        <div class="extra-options">
            <label><input type="checkbox" name="remember"> Remember Me</label>
            <a href="${pageContext.request.contextPath}/auth/forgot-password" class="forgot-link">Forgot Password?</a>
        </div>

        <button type="submit" class="primary-btn">Login</button>
    </form>

    <div class="auth-footer">
        Don’t have an account? <a href="${pageContext.request.contextPath}/auth/register">Register</a>
    </div>
    <a href="${pageContext.request.contextPath}/home" class="back-btn">
      Back to Home
    </a>
</div>

<script>
    function validateForm() {
        let isValid = true;
        const email = document.getElementById("email");
        const password = document.getElementById("password");

        const emailError = document.getElementById("emailError");
        const passwordError = document.getElementById("passwordError");

        // Reset previous errors
        [email, password].forEach(el => el.classList.remove("input-error"));
        [emailError, passwordError].forEach(el => el.innerText = "");

        // 1. Email Validation
        if (email.value.trim() === "") {
            emailError.innerText = "Email is required";
            email.classList.add("input-error");
            isValid = false;
        } else if (!email.value.includes("@")) {
            emailError.innerText = "Please enter a valid email";
            email.classList.add("input-error");
            isValid = false;
        }

        // 2. Password Validation
        if (password.value.trim() === "") {
            passwordError.innerText = "Password cannot be empty";
            password.classList.add("input-error");
            isValid = false;
        } else if (password.value.length < 3) {
            passwordError.innerText = "Password must be at least 3 characters";
            password.classList.add("input-error");
            isValid = false;
        }

        return isValid;
    }
</script>

</body>
</html>