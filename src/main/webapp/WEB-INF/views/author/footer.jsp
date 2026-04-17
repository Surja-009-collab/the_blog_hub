<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<style>
/* ================= UI 100% SAME AS PROVIDED ================= */
.author-footer{
    margin-top:100px;
    background:#fff;
    border-top:1px solid rgba(59,130,246,0.15);
    padding:60px 110px 30px 110px;
}

.footer-wrapper{
    display:flex;
    justify-content:space-between;
    gap:80px;
    margin-bottom:40px;
}

.footer-col{ flex:1; }
.footer-col h3{ color:#3B82F6; margin-bottom:15px; }
.footer-col h4{ margin-bottom:15px; font-size:16px; }
.footer-col p{ color:#666; font-size:14px; line-height:1.6; }
.footer-col ul{ list-style:none; padding:0; }
.footer-col ul li{ margin-bottom:10px; }
.footer-col ul li a{ text-decoration:none; color:#555; font-size:14px; transition:0.3s; }
.footer-col ul li a:hover{ color:#3B82F6; }

.footer-bottom{
    text-align:center;
    font-size:13px;
    color:#777;
    border-top:1px solid rgba(59,130,246,0.1);
    padding-top:15px;
}

.footer-logo{ display:flex; align-items:center; gap:10px; margin-bottom:15px; }
.footer-logo img{ width:32px; }
.footer-logo h3{ color:#3B82F6; font-size:18px; margin:0; }
</style>

<footer class="author-footer">

    <div class="footer-wrapper">

        <div class="footer-col">
            <div class="footer-logo">
                <%-- Correct path for logo in webapp/assets --%>
                <img src="${pageContext.request.contextPath}/assets/images/logo.png" alt="Logo">
                <h3>The Blog Hub</h3>
            </div>
            <p>
                Author Panel to manage your blogs,
                track analytics and grow your audience.
            </p>
        </div>

        <div class="footer-col">
            <h4>Quick Links</h4>
            <ul>
                <li><a href="${pageContext.request.contextPath}/author/home">Home</a></li>
                <li><a href="${pageContext.request.contextPath}/author/write-blog">Write Blog</a></li>
                <li><a href="${pageContext.request.contextPath}/author/my-blogs">My Blogs</a></li>
                <li><a href="${pageContext.request.contextPath}/author/dashboard">Analytics</a></li>
            </ul>
        </div>

        <div class="footer-col">
            <h4>Account</h4>
            <ul>
                <li><a href="${pageContext.request.contextPath}/author/profile">Profile</a></li>
                <li><a href="${pageContext.request.contextPath}/author/profile">Settings</a></li>
                <li><a href="${pageContext.request.contextPath}/author/logout" style="color: #ef4444;">Logout</a></li>
            </ul>
        </div>

    </div>

    <div class="footer-bottom">
        © 2026 The Blog Hub • Author Panel
    </div>

</footer>