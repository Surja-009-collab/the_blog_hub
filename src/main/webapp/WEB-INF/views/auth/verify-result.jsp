<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
<title>Email Verification</title>

<link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@400;600;700&display=swap" rel="stylesheet">

<style>
body{
    font-family: 'Merriweather', serif;
    display:flex;
    justify-content:center;
    align-items:center;
    height:100vh;
    background:linear-gradient(135deg,#EAF2FF,#F4F8FF);
}
.box{
    background:white;
    padding:50px;
    border-radius:18px;
    text-align:center;
    box-shadow:0 15px 40px rgba(0,0,0,0.08);
    max-width:400px;
}
h2{
    color:#3B82F6;
}
a{
    display:inline-block;
    margin-top:20px;
    padding:12px 20px;
    background:#3B82F6;
    color:white;
    text-decoration:none;
    border-radius:10px;
    font-weight:600;
}
a:hover{
    background:#2563EB;
}
</style>

</head>
<body>

<div class="box">
    <h2>${message}</h2>

    <a href="${pageContext.request.contextPath}/auth/login">
        Go to Login
    </a>
</div>

</body>
</html>