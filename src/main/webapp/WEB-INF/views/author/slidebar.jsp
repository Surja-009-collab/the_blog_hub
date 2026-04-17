<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="fn" uri= "http://java.sun.com/jsp/jstl/functions" %>
<style>
    /* SIDEBAR UI */
    .sidebar {
        width: 270px; background: linear-gradient(180deg,#f8fbff,#eef4ff);
        border-right: 1px solid #e2e8f0; border-top-right-radius: 24px;
        border-bottom-right-radius: 24px; box-shadow: 10px 0 35px rgba(37,99,235,0.08);
        display: flex; flex-direction: column; justify-content: space-between;
        padding: 30px 22px; height: 100vh; position: sticky; top: 0;
    }
    
    .logo {
        display: flex; align-items: center; gap: 12px; font-family: 'Merriweather', serif;
        font-weight: 700; font-size: 22px; color: #3b82f6; margin-bottom: 40px;
        padding-bottom: 20px; border-bottom: 1px solid #e2e8f0; text-decoration: none;
    }
    .logo img { width: 36px; }

    .menu a {
        display: flex; align-items: center; gap: 12px; text-decoration: none;
        color: #475569; padding: 12px 18px; border-radius: 14px; margin-bottom: 10px;
        transition: 0.25s; font-weight: 500;
    }

    /* FIXED: Huge Icons Fix */
    .menu a img { 
        width: 22px !important; 
        height: 22px !important; 
        object-fit: contain;
    }

    .menu a:hover { background: #dbeafe; transform: translateX(4px); }

    /* Active Highlight */
    .menu a.active {
        background: #bfdbfe;
        color: #1e3a8a;
        font-weight: 600;
    }

    .sidebar-footer { display: flex; flex-direction: column; gap: 10px; }
    .logout-btn, .home-btn {
        display: block; text-decoration: none; padding: 12px; border-radius: 14px;
        text-align: center; font-weight: 600; font-size: 14px;
    }
    .logout-btn { background: #fff1f2; color: #ef4444; }
    .home-btn { background: #f0f9ff; color: #3b82f6; }
</style>

<div class="sidebar">
    <div>
        <a href="${pageContext.request.contextPath}/author/home" class="logo">
            <img src="${pageContext.request.contextPath}/assets/images/logo.png">
            The Blog Hub
        </a>

        <div class="menu">
            <%-- Dashboard Logic --%>
            <a href="${pageContext.request.contextPath}/author/dashboard" 
               class="${fn.contains(pageContext.request.requestURI,'dashboard') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/author/dashboard.png"> Dashboard
            </a>

            <%-- Write Post Logic (Mapping: write-blog -> write_blog.jsp) --%>
            <a href="${pageContext.request.contextPath}/author/write-blog"
               class="${fn.contains(pageContext.request.requestURI,'write_blog') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/author/writing.png"> Write Post
            </a>

            <%-- My Blogs Logic --%>
            <a href="${pageContext.request.contextPath}/author/my-blogs"
               class="${fn.contains(pageContext.request.requestURI,'my_blogs') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/author/blogging.png"> My Blogs
            </a>

            <%-- Podcasts Logic (Mapping: my-podcasts -> author_podcasts.jsp) --%>
            <a href="${pageContext.request.contextPath}/author/my-podcasts"
               class="${fn.contains(pageContext.request.requestURI,'author_podcasts') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/author/podcast.png"> Podcasts
            </a>

            <%-- Resources Logic (Mapping: my-resources -> author_resources.jsp) --%>
            <a href="${pageContext.request.contextPath}/author/my-resources"
               class="${fn.contains(pageContext.request.requestURI,'author_resources') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/author/resouces.png"> Resources
            </a>
            
            <%-- My_Inquiries --%>
              <a href="${pageContext.request.contextPath}/author/my_inquiries"
               class="${fn.contains(pageContext.request.requestURI,'my_inquiries') ? 'active' : ''}">
               <img src="${pageContext.request.contextPath}/assets/images/author/inquiries.png">
                My Inquiries
              </a>

            <%-- Profile Logic --%>
            <a href="${pageContext.request.contextPath}/author/profile"
               class="${fn.contains(pageContext.request.requestURI,'profile') ? 'active' : ''}">
                <img src="${pageContext.request.contextPath}/assets/images/author/profile.png"> Profile
            </a>
        </div>
    </div>

    <div class="sidebar-footer">
        <a href="${pageContext.request.contextPath}/author/home" class="home-btn">Home</a>
        <a href="${pageContext.request.contextPath}/author/logout" class="logout-btn">Logout</a>
    </div>
</div>