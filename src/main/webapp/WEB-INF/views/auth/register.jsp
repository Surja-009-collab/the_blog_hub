<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Register - The Blog Hub</title>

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

.input-group input, .input-group select{
    width:100%; padding:13px 16px; border-radius:8px; border:2px solid #3B82F6;
    font-size:14px; outline:none; transition:0.3s; background:white;
}

.input-group input:focus, .input-group select:focus{
    box-shadow:0 0 0 3px rgba(59,130,246,0.15);
}

.auth-btn{
    width:100%; padding:12px; margin-top:10px; border:none; border-radius:10px;
    background:#3B82F6; color:white; font-weight:600; font-size:15px; cursor:pointer;
}
.auth-btn:hover{ background:#2563EB; }

.switch-text{ text-align:center; margin-top:20px; font-size:14px; }
.switch-text a{ color:#3B82F6; font-weight:600; text-decoration:none; }

.error-message{ color:red; font-size:13px; margin-top:5px; }
.input-error{ border:2px solid red !important; }
</style>

</head>
<body>

<section class="auth-section">
<div class="auth-box">
<h2>Create Your Account</h2>
<p class="auth-subtitle">Join The Blog Hub community today</p>

<form id="registerForm" action="${pageContext.request.contextPath}/register" method="post" onsubmit="return validateRegisterForm()">

    <!-- Name -->
    <div class="input-group">
        <label>Full Name</label>
        <input type="text" id="fullName" name="fullName">
        <span class="error-message" id="nameError"></span>
    </div>

    <!-- Email -->
    <div class="input-group">
        <label>Email</label>
        <input type="email" id="email" name="email">
        <span class="error-message" id="emailError"></span>
    </div>

    <!-- Gender -->
    <div class="input-group">
        <label>Gender</label>
        <select id="gender" name="gender">
            <option value="">Select Gender</option>
            <option value="Male">Male</option>
            <option value="Female">Female</option>
        </select>
    </div>

    <!-- DOB -->
    <div class="input-group">
        <label>Date of Birth</label>
        <input type="date" id="dob" name="dob">
        <span class="error-message" id="dobError"></span>
    </div>

    <!-- Phone -->
    <div class="input-group">
        <label>Phone Number</label>
        <input type="text" id="phone" name="phone" placeholder="+91XXXXXXXXXX">
        <span class="error-message" id="phoneError"></span>
    </div>

    <!-- Password -->
    <div class="input-group">
        <label>Password</label>
        <input type="password" id="password" name="password">
        <span class="error-message" id="passwordError"></span>
    </div>

    <!-- Confirm Password -->
    <div class="input-group">
        <label>Confirm Password</label>
        <input type="password" id="confirmPassword" name="confirmPassword">
        <span class="error-message" id="confirmPasswordError"></span>
    </div>
    
    <!-- Role -->
    <div class="input-group">
        <label>Role</label>
        <select id="role" name="role">
            <option value="">Select Role</option>
            <option value="Viewer">Viewer</option>
            <option value="Author">Author</option>
        </select>
    </div>

    <!-- Terms -->
    <div class="input-group">
        <div style="display:flex; align-items:center; gap:10px;">
            <input type="checkbox" id="terms" name="terms" style="width:auto;">
            <label for="terms" style="margin:0;">Accept Terms & Conditions</label>
        </div>
        <span class="error-message" id="termsError"></span>
    </div>

    <button type="submit" class="auth-btn">Register</button>
</form>

<p class="switch-text">
    Already have an account?
    <a href="${pageContext.request.contextPath}/auth/login">Sign In</a>
</p>

</div>
</section>

<script>
function validateRegisterForm() {

    let isValid = true;

    const name = document.getElementById("fullName");
    const email = document.getElementById("email");
    const gender = document.getElementById("gender");
    const dob = document.getElementById("dob");
    const phone = document.getElementById("phone");
    const pass = document.getElementById("password");
    const cPass = document.getElementById("confirmPassword");
    const terms = document.getElementById("terms");

    // Reset
    document.querySelectorAll("input, select").forEach(el => el.classList.remove("input-error"));
    document.querySelectorAll(".error-message").forEach(el => el.innerText = "");

    // Name
    if (!/^[A-Za-z ]{3,}$/.test(name.value)) {
        document.getElementById("nameError").innerText = "Enter valid name (min 3 letters)";
        name.classList.add("input-error");
        isValid = false;
    }

    // Email
    if (!/^[^ ]+@[^ ]+\.[a-z]{2,3}$/.test(email.value)) {
        document.getElementById("emailError").innerText = "Enter valid email";
        email.classList.add("input-error");
        isValid = false;
    }

    // Gender
    if (gender.value === "") {
        gender.classList.add("input-error");
        isValid = false;
    }

    // DOB
    let birthDate = new Date(dob.value);
    let age = new Date().getFullYear() - birthDate.getFullYear();

    if (!dob.value) {
        document.getElementById("dobError").innerText = "Date of Birth is required";
        dob.classList.add("input-error");
        isValid = false;
    } else if (age < 13) {
        document.getElementById("dobError").innerText = "Age must be at least 13";
        dob.classList.add("input-error");
        isValid = false;
    }

    // Phone
    if (!/^\+91[0-9]{10}$/.test(phone.value)) {
        document.getElementById("phoneError").innerText = "Use format +91XXXXXXXXXX";
        phone.classList.add("input-error");
        isValid = false;
    }

    // Password
    if (!/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$/.test(pass.value)) {
        document.getElementById("passwordError").innerText = "Min 8 chars with A-Z, a-z, number & special char";
        pass.classList.add("input-error");
        isValid = false;
    }

    // Confirm Password
    if (pass.value !== cPass.value) {
        document.getElementById("confirmPasswordError").innerText = "Passwords do not match";
        cPass.classList.add("input-error");
        isValid = false;
    }
    
    // role
    if (role.value === "") {
        role.classList.add("input-error");
        isValid = false;
    }

    // Terms
    if (!terms.checked) {
        document.getElementById("termsError").innerText = "Accept Terms & Conditions";
        isValid = false;
    }

    return isValid;
}
</script>

</body>
</html>