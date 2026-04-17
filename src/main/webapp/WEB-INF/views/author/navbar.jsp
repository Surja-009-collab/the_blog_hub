<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>The Blog Hub</title>
<link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@300;400;700&display=swap" rel="stylesheet">
</head>
<style>
/* ================= UI 100% SAME AS PROVIDED ================= */
*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

body{
    font-family: 'Merriweather', serif;
    background:#f5f6f8;
}

.navbar{
    display:flex;
    justify-content:space-between;
    align-items:center;
    padding:14px 110px;
    width:100%;
    background:linear-gradient(90deg, #EEF5FF 0%, #F5F9FF 100%);
    border-bottom:1px solid rgba(59,130,246,0.15);
    position:sticky;
    top:0;
    z-index:1000;
}

.logo{
    display:flex;
    align-items:center;
    gap:10px;
    font-weight:700;
    font-size:20px;
    letter-spacing:0.5px;
    color:#3B82F6;
    text-decoration: none;
}

.logo img{
    width:30px;
}

.nav-links{
    list-style:none;
    display:flex;
    gap:50px;
}

.nav-links a{
    text-decoration:none;
    color:#333;
    font-size:16px;
    font-weight:600;
    position:relative;
    transition:0.3s;
}

.nav-links a::after{
    content:"";
    position:absolute;
    left:0;
    bottom:-6px;
    width:0%;
    height:2px;
    background:#3B82F6;
    transition:0.3s;
}

.nav-links a:hover{
    color:#3B82F6;
}

.nav-links a:hover::after{
    width:100%;
}

.profile-dropdown{
    position:relative;
    display:flex;
    align-items:center;
    cursor:pointer;
}

.profile-img{
    width:38px;
    height:38px;
    border-radius:50%;
    object-fit:cover;
    border:2px solid #3B82F6;
    transition:0.3s;
}

.profile-img:hover{
    transform:scale(1.05);
}

.dropdown-content{
    display:none;
    position:absolute;
    right:0;
    top:55px;
    background:white;
    min-width:170px;
    border-radius:10px;
    box-shadow:0 8px 20px rgba(0,0,0,0.08);
    overflow:hidden;
}

.dropdown-content a{
    display:block;
    padding:12px 18px;
    text-decoration:none;
    color:#333;
    font-size:14px;
    transition:0.2s;
}

.dropdown-content a:hover{
    background:#F4F8FF;
    color:#3B82F6;
}

/* Hero, Featured, and Other CSS Retained */
.hero{ display:flex; justify-content:space-between; align-items:center; padding:80px; }
.hero-left{ width:50%; }
.hero-left h1{ font-size:44px; line-height:1.3; margin-bottom:20px; }
.hero-left p{ color:#555; margin-bottom:25px; }
.primary-btn{ font-family: 'Merriweather', serif; background:#3B82F6; color:white; padding:12px 24px; border:none; border-radius:8px; font-size:14px; cursor:pointer; }
.hero-right img{ width:520px; border-radius:12px; }
.featured{ padding:40px 80px; text-align:center; }
.featured h2{ font-size:28px; margin-bottom:40px; }
.cards{ display:grid; grid-template-columns: repeat(3, 1fr); gap:30px; }
.card{ background:#fff; padding:15px; border-radius:12px; box-shadow:0 4px 20px rgba(0,0,0,0.05); text-align:left; }
.card img{ width:100%; border-radius:10px; }
.tag{ background:#e0ecff; color:#3B82F6; padding:4px 10px; font-size:12px; border-radius:20px; display:inline-block; margin-top:12px; }
.card h3{ margin:12px 0; font-size:18px; }
.card p{ font-size:14px; color:#555; }
.card a{ display:inline-block; margin-top:10px; font-size:14px; text-decoration:none; color:#3B82F6; }
.categories{ padding:40px 80px 20px 80px; text-align:center; }
.category-list{ margin-top:25px; display:flex; flex-wrap:wrap; justify-content:center; gap:15px; }
.category-list span{ border:1px solid #3B82F6; padding:8px 18px; border-radius:25px; color:#3B82F6; font-size:14px; }
.trending{ text-align:center; padding:40px 80px; }
.trending-tags{ margin-top:15px; display:flex; justify-content:center; gap:15px; flex-wrap:wrap; }
.trending-tags span{ background:#e0ecff; color:#3B82F6; padding:8px 18px; border-radius:25px; font-size:14px; }
.stats{ display:flex; justify-content:center; gap:80px; padding:40px 80px; background:white; }
.stat-box{ text-align:center; }
.stat-box h2{ color:#3B82F6; font-size:32px; }
.stat-box p{ color:#555; }
.newsletter{ text-align:center; padding:60px 80px 40px 80px; background:#f9fafb; }
.newsletter h2{ margin-bottom:10px; }
.newsletter p{ color:#555; margin-bottom:25px; }
.newsletter-box{ display:flex; justify-content:center; gap:15px; }
.newsletter-box input{ padding:10px 15px; width:250px; border:1px solid #ccc; border-radius:8px; font-family: 'Merriweather', serif; }
.blog-header{ text-align:center; padding:60px 80px 30px; }
.blog-header h1{ font-size:36px; margin-bottom:10px; }
.blog-header p{ color:#555; }
.blog-controls{ display:flex; justify-content:space-between; align-items:center; padding:20px 80px; }
.search-input{ padding:10px 15px; width:250px; border:1px solid #3B82F6; border-radius:8px; outline:none; font-family: 'Merriweather', serif; }
.search-input:focus{ border:2px solid #3B82F6; }
.filters select{ padding:8px 12px; margin-left:10px; border-radius:8px; border:1px solid #3B82F6; background:white; color:#333; outline:none; cursor:pointer; font-family: 'Merriweather', serif; }
.filters select:focus{ border:2px solid #3B82F6; }
.blog-grid{ padding:20px 80px 60px; }
.pagination{ text-align:center; padding-bottom:60px; }
.pagination a{ margin:0 8px; text-decoration:none; color:#3B82F6; font-weight:500; }
.pagination .active{ background:#3B82F6; color:white; padding:6px 12px; border-radius:6px; }
</style>

<body>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/author/home" class="logo">
        <%-- Path updated to webapp/assets --%>
        <img src="${pageContext.request.contextPath}/assets/images/logo.png" alt="Logo">
        The Blog Hub
    </a>

    <ul class="nav-links">
        <li><a href="${pageContext.request.contextPath}/author/home">Home</a></li>
        <li><a href="${pageContext.request.contextPath}/author/explore">Explore</a></li>
        <li><a href="${pageContext.request.contextPath}/author/podcasts">Podcasts</a></li>
        <li><a href="${pageContext.request.contextPath}/author/resources">Resources</a></li>
         <li><a href="${pageContext.request.contextPath}/author/about">About</a></li>
        <li><a href="${pageContext.request.contextPath}/author/contact">Contact</a></li>
    </ul>

    <div class="profile-dropdown">
        <%-- Profile Image path: assets/images/admin/admin.jpg --%>
    <c:choose>
    <c:when test="${not empty sessionScope.user.profilePhoto}">
        <img src="${pageContext.request.contextPath}/${sessionScope.user.profilePhoto}"
             class="profile-img" id="profileToggle"
             onerror="this.src='${pageContext.request.contextPath}/assets/images/default-user.png'">
    </c:when>
    <c:otherwise>
        <img src="${pageContext.request.contextPath}/assets/images/default-user.png"
             class="profile-img" id="profileToggle">
    </c:otherwise>
</c:choose>

        <div class="dropdown-content" id="profileMenu">
            <a href="${pageContext.request.contextPath}/author/profile">Profile</a>
            <a href="${pageContext.request.contextPath}/author/dashboard">Dashboard</a>
            <a href="${pageContext.request.contextPath}/author/write-blog">Write Blog</a>
            <hr style="border:0.5px solid #eee; margin: 5px 0;">
            <%-- Redirects to controller logout method --%>
            <a href="${pageContext.request.contextPath}/author/logout" style="color: #ef4444;">Logout</a>
        </div>
    </div>
</nav>

<script>
    document.addEventListener("DOMContentLoaded", function(){
        const toggle = document.getElementById("profileToggle");
        const menu = document.getElementById("profileMenu");

        if(toggle){
            toggle.addEventListener("click", function(e){
                e.stopPropagation();
                menu.style.display = (menu.style.display === "block") ? "none" : "block";
            });

            document.addEventListener("click", function(){
                menu.style.display = "none";
            });
        }
    });
</script>

</body>
</html>