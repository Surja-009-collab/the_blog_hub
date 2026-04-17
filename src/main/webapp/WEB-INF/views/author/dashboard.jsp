<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    if(session.getAttribute("userEmail") == null) {
        response.sendRedirect(request.getContextPath() + "/auth/login");
    }
%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <title>Author Dashboard - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&family=Merriweather:wght@700&display=swap" rel="stylesheet">
    <style>
        *{ margin:0; padding:0; box-sizing:border-box; font-family:'Poppins', sans-serif; }
        body{ display:flex; height:100vh; background:#f1f5f9; }

        /* SIDEBAR — identical to your original */
        .sidebar{ width:270px; background:linear-gradient(180deg,#f8fbff,#eef4ff); border-right:1px solid #e2e8f0; border-top-right-radius:24px; border-bottom-right-radius:24px; box-shadow:10px 0 35px rgba(37,99,235,0.08); display:flex; flex-direction:column; justify-content:space-between; padding:30px 22px; }
        .logo{ display:flex; align-items:center; gap:12px; font-family:'Merriweather', serif; font-weight:700; font-size:22px; color:#3b82f6; margin-bottom:40px; padding-bottom:20px; border-bottom:1px solid #e2e8f0; }
        .logo img{ width:36px; }
        .menu a{ display:flex; align-items:center; gap:12px; text-decoration:none; color:#475569; padding:12px 18px; border-radius:14px; margin-bottom:10px; transition:0.25s; font-weight:500; }
        .menu a img{ width:18px; }
        .menu a:hover{ background:#dbeafe; transform:translateX(4px); }
        .menu a.active{ background:#bfdbfe; color:#1e3a8a; font-weight:600; }
        .logout a, .Home a{ display:block; text-decoration:none; padding:12px; border-radius:14px; text-align:center; margin-top:10px; }
        .logout a{ color:#ef4444; background:#fff1f2; }
        .Home a{ color:#3b82f6; background:#eff6ff; }

        /* MAIN */
        .main{ flex:1; padding:40px; overflow-y:auto; }
        .welcome h1{ font-size:28px; color:#0f172a; }
        .welcome p{ color:#64748b; margin-top:5px; margin-bottom:30px; }

        /* STAT CARDS — identical layout to original */
        .stats{ display:grid; grid-template-columns:repeat(4,1fr); gap:20px; margin-bottom:30px; }
        .stat-card{ background:#ffffff; padding:22px; border-radius:14px; box-shadow:0 4px 18px rgba(0,0,0,0.05); border:1px solid #e2e8f0; }
        .card-top{ display:flex; justify-content:space-between; align-items:center; }
        .stat-card img{ width:28px; opacity:0.7; }
        .stat-card h3{ font-size:14px; color:#64748b; }
        .stat-card p.big-num{ font-size:24px; font-weight:700; margin-top:10px; color:#0f172a; }
        .stat-card small{ font-size:11px; color:#94a3b8; display:block; margin-top:3px; }

        /* PENDING ALERT */
        .pending-alert{ background:#fffbeb; border:1px solid #fde68a; border-radius:12px; padding:14px 18px; margin-bottom:24px; font-size:13px; color:#92400e; display:flex; align-items:center; gap:10px; }
        .pending-alert a{ color:#d97706; font-weight:700; text-decoration:none; }
        .pending-alert a:hover{ text-decoration:underline; }

        /* RECENT POSTS TABLE */
        .section{ background:#ffffff; padding:25px; border-radius:14px; box-shadow:0 4px 18px rgba(0,0,0,0.05); border:1px solid #e2e8f0; margin-bottom:30px; }
        .section-header{ display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
        .section-header h2{ font-size:16px; font-weight:700; color:#0f172a; }
        .write-btn{ background:#334155; color:white; padding:10px 18px; border-radius:8px; text-decoration:none; font-size:13px; }
        .write-btn:hover{ background:#1e293b; }

        .post{ padding:16px; border:1px solid #e2e8f0; border-radius:10px; margin-bottom:12px; display:flex; justify-content:space-between; align-items:center; transition:0.2s; }
        .post:hover{ background:#f8fafc; }
        .post:last-child{ margin-bottom:0; }
        .post-title{ font-size:14px; font-weight:600; color:#0f172a; margin-bottom:3px; }
        .post-meta{ font-size:12px; color:#64748b; }
        .post-right{ display:flex; align-items:center; gap:12px; }
        .post-views{ font-size:12px; color:#64748b; }

        /* STATUS BADGES */
        .status{ padding:4px 12px; border-radius:20px; font-size:11px; font-weight:600; }
        .status-published{ background:#dcfce7; color:#15803d; }
        .status-pending  { background:#fef9c3; color:#854d0e; }
        .status-rejected { background:#fee2e2; color:#991b1b; }
        .status-draft    { background:#f1f5f9; color:#475569; }

        /* BOTTOM CARDS */
        .bottom-cards{ display:grid; grid-template-columns:1fr 1fr; gap:25px; }
        .big-card{ background:#ffffff; padding:30px; border-radius:14px; border:1px solid #e2e8f0; box-shadow:0 4px 18px rgba(0,0,0,0.05); }
        .big-card h2{ margin-bottom:10px; color:#0f172a; font-size:16px; }
        .big-card p{ color:#64748b; margin-bottom:20px; font-size:13px; }
        .big-card a{ background:#334155; color:white; padding:10px 20px; border-radius:8px; text-decoration:none; font-size:13px; }
        .big-card a:hover{ background:#1e293b; }

        /* EMPTY */
        .empty-msg{ text-align:center; color:#94a3b8; font-size:13px; padding:24px 0; }
    </style>
</head>
<body>

<%-- ── SIDEBAR — unchanged from original ── --%>
<div class="sidebar">
    <div>
        <div class="logo">
            <img src="${pageContext.request.contextPath}/assets/images/logo.png" alt="Logo">
            The Blog Hub
        </div>
        <div class="menu">
            <a href="${pageContext.request.contextPath}/author/dashboard" class="active">
                <img src="${pageContext.request.contextPath}/assets/images/author/dashboard.png"> Dashboard
            </a>
            <a href="${pageContext.request.contextPath}/author/write-blog">
                <img src="${pageContext.request.contextPath}/assets/images/author/writing.png"> Write Post
            </a>
            <a href="${pageContext.request.contextPath}/author/my-blogs">
                <img src="${pageContext.request.contextPath}/assets/images/author/blogging.png"> My Blogs
            </a>
            <a href="${pageContext.request.contextPath}/author/my-podcasts">
                <img src="${pageContext.request.contextPath}/assets/images/author/podcast.png"> Podcasts
            </a>
            <a href="${pageContext.request.contextPath}/author/my-resources">
                <img src="${pageContext.request.contextPath}/assets/images/author/resouces.png"> Resources
            </a>
            <a href="${pageContext.request.contextPath}/author/my_inquiries">
                <img src="${pageContext.request.contextPath}/assets/images/author/inquiries.png"> My Inquiries
            </a>
            <a href="${pageContext.request.contextPath}/author/profile">
                <img src="${pageContext.request.contextPath}/assets/images/author/profile.png"> Profile
            </a>
        </div>
    </div>
    <div class="footer-links">
        <div class="Home"><a href="${pageContext.request.contextPath}/author/home">Home</a></div>
        <div class="logout"><a href="${pageContext.request.contextPath}/author/logout">Logout</a></div>
    </div>
</div>

<%-- ── MAIN CONTENT ── --%>
<div class="main">

    <%-- Admin notice (unchanged) --%>
    <c:if test="${not empty sessionScope.adminNotice}">
        <div style="background:#eff6ff;color:#1e40af;padding:15px;border-radius:12px;margin-bottom:25px;border:1px solid #bfdbfe;display:flex;align-items:center;gap:10px;">
            <span>🔔</span>
            <strong>Notification:</strong> ${sessionScope.adminNotice}
            <c:remove var="adminNotice" scope="session" />
        </div>
    </c:if>

    <%-- Pending blogs alert --%>
    <c:if test="${pendingCount > 0}">
        <div class="pending-alert">
            ⏳ You have <strong>${pendingCount}</strong> blog(s) awaiting admin approval.
            <a href="${pageContext.request.contextPath}/author/my-blogs">View My Blogs →</a>
        </div>
    </c:if>

    <div class="welcome">
        <h1>Welcome, ${not empty sessionScope.user.fullName ? sessionScope.user.fullName : 'Author'} 👋</h1>
        <p>Here's an overview of your content and engagement for <strong>${sessionScope.userEmail}</strong>.</p>
    </div>

    <%-- ── STAT CARDS — now dynamic ── --%>
    <div class="stats">
        <div class="stat-card">
            <div class="card-top">
                <h3>Total Blogs</h3>
                <img src="${pageContext.request.contextPath}/assets/images/author/blog.png">
            </div>
            <p class="big-num">${totalBlogs}</p>
            <small>${pendingCount} pending approval</small>
        </div>
        <div class="stat-card">
            <div class="card-top">
                <h3>Total Views</h3>
                <img src="${pageContext.request.contextPath}/assets/images/author/view.png">
            </div>
            <p class="big-num">${totalViews}</p>
            <small>Across all your blogs</small>
        </div>
        <div class="stat-card">
            <div class="card-top">
                <h3>Podcasts</h3>
                <img src="${pageContext.request.contextPath}/assets/images/author/podcast.png">
            </div>
            <p class="big-num">${totalPods}</p>
            <small>Uploaded episodes</small>
        </div>
        <div class="stat-card">
            <div class="card-top">
                <h3>Resources</h3>
                <img src="${pageContext.request.contextPath}/assets/images/author/resouces.png">
            </div>
            <p class="big-num">${totalResources}</p>
            <small>Shared resources</small>
        </div>
    </div>

    <%-- ── RECENT POSTS — dynamic ── --%>
    <div class="section">
        <div class="section-header">
            <h2>Recent Posts</h2>
            <a href="${pageContext.request.contextPath}/author/write-blog" class="write-btn">Write New Post</a>
        </div>

        <c:choose>
            <c:when test="${empty recentBlogs}">
                <div class="empty-msg">You haven't written any blogs yet. <a href="${pageContext.request.contextPath}/author/write-blog" style="color:#3b82f6;">Write your first post →</a></div>
            </c:when>
            <c:otherwise>
                <c:forEach var="blog" items="${recentBlogs}">
                <div class="post">
                    <div>
                        <div class="post-title">
                            ${blog.title.length() > 55 ? blog.title.substring(0,55).concat('...') : blog.title}
                        </div>
                        <div class="post-meta">
                            <fmt:formatDate value="${blog.createdAt}" pattern="MMM dd, yyyy"/>
                            · ${blog.category}
                        </div>
                    </div>
                    <div class="post-right">
                        <span class="post-views">${blog.views} views</span>
                        <span class="status
                            <c:choose>
                                <c:when test="${blog.status eq 'published'}">status-published</c:when>
                                <c:when test="${blog.status eq 'pending'}">status-pending</c:when>
                                <c:when test="${blog.status eq 'rejected'}">status-rejected</c:when>
                                <c:otherwise>status-draft</c:otherwise>
                            </c:choose>
                        ">${blog.status}</span>
                    </div>
                </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>

    <%-- ── BOTTOM CARDS — unchanged ── --%>
    <div class="bottom-cards">
        <div class="big-card">
            <h2>Start Writing</h2>
            <p>Create a new article and share your thoughts with the world.</p>
            <a href="${pageContext.request.contextPath}/author/write-blog">Write Post</a>
        </div>
        <div class="big-card">
            <h2>Manage Your Blogs</h2>
            <p>View, edit, and delete your published articles.</p>
            <a href="${pageContext.request.contextPath}/author/my-blogs">View All Posts</a>
        </div>
    </div>

</div>
</body>
</html>
