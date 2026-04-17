<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<title>Check Email</title>

<style>
body {
    font-family: 'Merriweather', serif;
    background: #f4f8ff;
    display:flex;
    justify-content:center;
    align-items:center;
    height:100vh;
}

.box {
    background:white;
    padding:40px;
    border-radius:15px;
    text-align:center;
    box-shadow:0 10px 30px rgba(0,0,0,0.1);
    width:350px;
}

.check {
    font-size:50px;
    color:white;
    background:#4CAF50;
    width:80px;
    height:80px;
    border-radius:50%;
    display:flex;
    align-items:center;
    justify-content:center;
    margin:auto;
    margin-bottom:20px;
}

button {
    background:#4CAF50;
    color:white;
    border:none;
    padding:10px 20px;
    border-radius:8px;
    cursor:pointer;
}
</style>

</head>
<body>

<div class="box">
    <div class="check">✔</div>
    <h2>Success</h2>
    <p>Check your email to verify your account.</p>
    <button onclick="window.location.href='auth/login'">OK</button>
</div>

</body>
</html>