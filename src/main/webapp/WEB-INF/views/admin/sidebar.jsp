<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="fn" uri= "http://java.sun.com/jsp/jstl/functions" %>
<style>
    /* SIDEBAR STYLING - Compact & Integrated Format */
    .sidebar {
        width: 260px;
        background: linear-gradient(180deg, #f8fbff, #eef4ff);
        border-right: 1px solid #e2e8f0;
        border-top-right-radius: 30px;
        border-bottom-right-radius: 30px;
        box-shadow: 12px 0 35px rgba(37, 99, 235, 0.06);
        display: flex;
        flex-direction: column;
        justify-content: space-between;
        padding: 30px 20px;
        height: 100vh;
        position: sticky;
        top: 0;
    }

    .logo {
        display: flex;
        align-items: center;
        gap: 10px;
        font-family: 'Merriweather', serif;
        font-weight: 700;
        font-size: 20px;
        color: #3b82f6;
        margin-bottom: 35px;
        padding-bottom: 15px;
        border-bottom: 1px solid #e2e8f0;
        text-decoration: none;
    }

    .logo img { width: 32px; }

    .menu { flex-grow: 1; }

    .menu a {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 10px 16px;
        text-decoration: none;
        color: #475569;
        border-radius: 12px;
        margin-bottom: 6px;
        /* FIXED: Smaller Font Size */
        font-size: 13.5px; 
        font-weight: 500;
        transition: 0.2s ease;
    }

    .menu a img { 
        width: 17px; 
        height: 17px; 
        object-fit: contain;
        opacity: 0.8;
    }

    .menu a:hover { 
        background: #dbeafe; 
        color: #1e40af;
        transform: translateX(3px);
    }

    /* Active Highlight */
    .menu a.active {
        background: #bfdbfe;
        color: #1e3a8a;
        font-weight: 600;
    }

    /* BOTTOM BUTTONS - Integrated "Inside" Style */
    .sidebar-footer {
        display: flex;
        flex-direction: column;
        gap: 8px;
        padding-top: 20px;
        border-top: 1px solid #e2e8f0;
    }

    .footer-btn {
        display: block;
        text-align: center;
        padding: 10px;
        border-radius: 12px;
        text-decoration: none;
        font-weight: 600;
        font-size: 13px;
        transition: 0.2s;
    }

    .home-btn { background: #f0f9ff; color: #3b82f6; }
    .home-btn:hover { background: #e0f2fe; }

    .logout-btn { background: #fff1f2; color: #ef4444; }
    .logout-btn:hover { background: #ffe4e6; }
</style>

<div class="sidebar">
    <div>
        <a href="${pageContext.request.contextPath}/admin/dashboard" class="logo">
            <img src="${pageContext.request.contextPath}/assets/images/logo.png" alt="Logo">
            The Blog Hub
        </a>
   <div class="menu">
            <%-- Dashboard --%>
            <a href="${pageContext.request.contextPath}/admin/dashboard" 
               class="${fn.contains(pageContext.request.requestURI,'dashboard') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/admin/dashboard.png"> Dashboard
            </a>

            <%-- Write Blog --%>
            <a href="${pageContext.request.contextPath}/admin/write-blog"
               class="${fn.contains(pageContext.request.requestURI,'write_blog') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/admin/content-writing.png"> Write Blog
            </a>

            <%-- Manage Users --%>
            <a href="${pageContext.request.contextPath}/admin/manage-users"
               class="${fn.contains(pageContext.request.requestURI,'manage_users') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/admin/users.png"> Manage Users
            </a>

            <%-- Manage Blogs --%>
            <a href="${pageContext.request.contextPath}/admin/manage-blogs"
               class="${fn.contains(pageContext.request.requestURI,'manage_blogs') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/admin/manage_blogs.png"> Manage Blogs
            </a>

            <%-- Manage Podcasts --%>
            <a href="${pageContext.request.contextPath}/admin/manage-podcasts"
               class="${fn.contains(pageContext.request.requestURI,'manage_podcasts') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/admin/podcast.png"> Podcasts
            </a>

            <%-- Manage Resources --%>
            <a href="${pageContext.request.contextPath}/admin/manage-resources"
               class="${fn.contains(pageContext.request.requestURI,'manage_resources') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/admin/resource.png"> Resources
            </a>
            <a href="${pageContext.request.contextPath}/admin/inquiries" 
   class="${fn.contains(pageContext.request.requestURI,'inquiries') ? 'active' : ''}">
    <img src="${pageContext.request.contextPath}/assets/images/email.png"> Inquiries
</a>

<a href="${pageContext.request.contextPath}/admin/edit-contact"
   class="${fn.contains(pageContext.request.requestURI,'edit-contact') ? 'active' : ''}">
    <img src="${pageContext.request.contextPath}/assets/images/admin/content-writing.png"> Edit Contact
</a>

<%-- Edit About Us Content --%>
<a href="${pageContext.request.contextPath}/admin/edit-about"
   class="${fn.contains(pageContext.request.requestURI,'edit-about') ? 'active' : ''}">
    <img src="${pageContext.request.contextPath}/assets/images/admin/content-writing.png"> Edit About
</a>

            <%-- Reports --%>
            <%-- <a href="${pageContext.request.contextPath}/admin/reports"
               class="${fn.contains(pageContext.request.requestURI,'reports') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/admin/reports.png"> Analytics
            </a> --%>

            <%-- Profile --%>
            <a href="${pageContext.request.contextPath}/admin/profile"
               class="${fn.contains(pageContext.request.requestURI,'profile') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/admin/profile.png"> Profile
            </a>
            
        </div>
       
        
    </div><br/>

    <%-- INTEGRATED FOOTER SECTION --%>
    <%-- Corrected Logout Path: Hits AdminController logout --%>
        <a href="${pageContext.request.contextPath}/admin/logout" class="footer-btn logout-btn">Logout</a>
    
</div>