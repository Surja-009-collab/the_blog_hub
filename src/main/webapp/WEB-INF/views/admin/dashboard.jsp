<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&family=Merriweather:wght@700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        body { display: flex; height: 100vh; background: #f1f5f9; }

        /* MAIN CONTENT AREA */
        .main { flex: 1; padding: 40px; overflow-y: auto; }
        .header h1 { font-size: 30px; margin-bottom: 8px; color: #0f172a; }
        .header p  { color: #64748b; margin-bottom: 30px; }

        /* STAT CARDS */
        .stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; margin-bottom: 30px; }
        .stat-card {
            background: white; padding: 25px; border-radius: 16px; border: 1px solid #e2e8f0;
            display: flex; justify-content: space-between; align-items: center;
            box-shadow: 0 4px 15px rgba(0,0,0,0.04);
        }
        .stat-info h4  { font-size: 13px; color: #64748b; font-weight: 500; }
        .stat-info h2  { font-size: 28px; margin-top: 6px; font-weight: 700; color: #0f172a; }
        .stat-info small { font-size: 11px; color: #94a3b8; margin-top: 2px; display: block; }
        .stat-icon { width: 52px; height: 52px; border-radius: 14px; display: flex; align-items: center; justify-content: center; font-size: 22px; }
        .blue   { background: #dbeafe; }
        .green  { background: #dcfce7; }
        .purple { background: #ede9fe; }
        .orange { background: #ffedd5; }
        .red    { background: #fee2e2; }
        .teal   { background: #ccfbf1; }

        /* BADGE ROW */
        .badge-row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 30px; }
        .badge-card {
            background: white; padding: 18px 22px; border-radius: 14px; border: 1px solid #e2e8f0;
            display: flex; align-items: center; gap: 14px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.04);
        }
        .badge-icon { width: 42px; height: 42px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 18px; flex-shrink: 0; }
        .badge-info h4 { font-size: 13px; color: #64748b; font-weight: 500; }
        .badge-info p  { font-size: 20px; font-weight: 700; color: #0f172a; }
        .badge-link { font-size: 11px; color: #3b82f6; text-decoration: none; font-weight: 600; }
        .badge-link:hover { text-decoration: underline; }

        /* TWO-COLUMN LAYOUT */
        .two-col { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; margin-bottom: 30px; }

        /* SECTION */
        .section { background: white; padding: 25px; border-radius: 16px; border: 1px solid #e2e8f0; box-shadow: 0 4px 15px rgba(0,0,0,0.04); }
        .section-title { font-size: 16px; font-weight: 700; color: #0f172a; margin-bottom: 18px; display: flex; justify-content: space-between; align-items: center; }
        .section-title a { font-size: 12px; color: #3b82f6; text-decoration: none; font-weight: 600; }
        .section-title a:hover { text-decoration: underline; }

        /* ACTIVITY ITEM */
        .activity-item { display: flex; justify-content: space-between; align-items: flex-start; padding: 14px 0; border-bottom: 1px solid #f1f5f9; }
        .activity-item:last-child { border-bottom: none; padding-bottom: 0; }
        .activity-left { display: flex; gap: 12px; align-items: flex-start; }
        .dot { width: 8px; height: 8px; border-radius: 50%; margin-top: 5px; flex-shrink: 0; }
        .dot-blue   { background: #3b82f6; }
        .dot-green  { background: #22c55e; }
        .dot-orange { background: #f97316; }
        .dot-red    { background: #ef4444; }
        .activity-text strong { font-size: 13px; display: block; color: #0f172a; }
        .activity-text span   { font-size: 12px; color: #64748b; }
        .activity-time { font-size: 11px; color: #94a3b8; white-space: nowrap; margin-top: 2px; }

        /* STATUS BADGES */
        .status { padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: 600; }
        .status-published { background: #dcfce7; color: #15803d; }
        .status-pending   { background: #fef9c3; color: #854d0e; }
        .status-rejected  { background: #fee2e2; color: #991b1b; }
        .status-draft     { background: #f1f5f9; color: #475569; }

        /* USER ROW */
        .user-row { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; border-bottom: 1px solid #f1f5f9; }
        .user-row:last-child { border-bottom: none; }
        .user-info  { display: flex; align-items: center; gap: 10px; }
        .user-avatar { width: 34px; height: 34px; border-radius: 50%; background: #dbeafe; display: flex; align-items: center; justify-content: center; font-size: 13px; font-weight: 700; color: #2563eb; flex-shrink: 0; }
        .user-name  { font-size: 13px; font-weight: 600; color: #0f172a; }
        .user-email { font-size: 11px; color: #94a3b8; }
        .role-pill  { padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: 600; }
        .role-admin  { background: #ede9fe; color: #6d28d9; }
        .role-author { background: #dbeafe; color: #1d4ed8; }
        .role-user   { background: #f1f5f9; color: #475569; }

        /* EMPTY */
        .empty-msg { text-align: center; color: #94a3b8; font-size: 13px; padding: 24px 0; }
    </style>
</head>
<body>

<jsp:include page="sidebar.jsp" />

<div class="main">
    <div class="header">
        <h1>Admin Dashboard</h1>
        <p>Welcome, <strong>${sessionScope.userEmail}</strong>! Overview of platform performance.</p>
    </div>

    <%-- ── ROW 1: Main stat cards ── --%>
    <div class="stats">
        <div class="stat-card">
            <div class="stat-info">
                <h4>Total Blogs</h4>
                <h2>${totalBlogs}</h2>
                <small>${pendingBlogs} pending approval</small>
            </div>
            <div class="stat-icon blue">📝</div>
        </div>
        <div class="stat-card">
            <div class="stat-info">
                <h4>Total Users</h4>
                <h2>${totalUsers}</h2>
                <small>Registered accounts</small>
            </div>
            <div class="stat-icon green">👥</div>
        </div>
        <div class="stat-card">
            <div class="stat-info">
                <h4>Total Views</h4>
                <h2>${totalViews}</h2>
                <small>Across all blogs</small>
            </div>
            <div class="stat-icon purple">👁</div>
        </div>
        <div class="stat-card">
            <div class="stat-info">
                <h4>Podcasts</h4>
                <h2>${totalPods}</h2>
                <small>Uploaded episodes</small>
            </div>
            <div class="stat-icon orange">🎙</div>
        </div>
    </div>

    <%-- ── ROW 2: Quick alert badges ── --%>
    <div class="badge-row">
        <div class="badge-card">
            <div class="badge-icon orange">⏳</div>
            <div class="badge-info">
                <h4>Blogs Pending</h4>
                <p>${pendingBlogs}</p>
            </div>
            <a href="${pageContext.request.contextPath}/admin/manage-blogs" class="badge-link" style="margin-left:auto;">Review →</a>
        </div>
        <div class="badge-card">
            <div class="badge-icon red">📬</div>
            <div class="badge-info">
                <h4>New Inquiries</h4>
                <p>${newInquiries}</p>
            </div>
            <a href="${pageContext.request.contextPath}/admin/inquiries" class="badge-link" style="margin-left:auto;">View →</a>
        </div>
        <div class="badge-card">
            <div class="badge-icon teal">📦</div>
            <div class="badge-info">
                <h4>Resources Pending</h4>
                <p>${pendingResources}</p>
            </div>
            <a href="${pageContext.request.contextPath}/admin/manage-resources" class="badge-link" style="margin-left:auto;">Review →</a>
        </div>
    </div>

    <%-- ── ROW 3: Recent Blogs + Recent Users ── --%>
    <div class="two-col">

        <%-- Recent Blogs --%>
        <div class="section">
            <div class="section-title">
                Recent Blogs
                <a href="${pageContext.request.contextPath}/admin/manage-blogs">View All →</a>
            </div>
            <c:choose>
                <c:when test="${empty recentBlogs}">
                    <div class="empty-msg">No blogs yet.</div>
                </c:when>
                <c:otherwise>
                    <c:forEach var="blog" items="${recentBlogs}">
                    <div class="activity-item">
                        <div class="activity-left">
                            <div class="dot
                                <c:choose>
                                    <c:when test="${blog.status eq 'published'}">dot-green</c:when>
                                    <c:when test="${blog.status eq 'pending'}">dot-orange</c:when>
                                    <c:when test="${blog.status eq 'rejected'}">dot-red</c:when>
                                    <c:otherwise>dot-blue</c:otherwise>
                                </c:choose>
                            "></div>
                            <div class="activity-text">
                                <strong>${blog.title.length() > 40 ? blog.title.substring(0,40).concat('...') : blog.title}</strong>
                                <span>By ${not empty blog.authorName ? blog.authorName : blog.authorEmail} · ${blog.views} views</span>
                            </div>
                        </div>
                        <div style="display:flex;flex-direction:column;align-items:flex-end;gap:4px;">
                            <span class="status
                                <c:choose>
                                    <c:when test="${blog.status eq 'published'}">status-published</c:when>
                                    <c:when test="${blog.status eq 'pending'}">status-pending</c:when>
                                    <c:when test="${blog.status eq 'rejected'}">status-rejected</c:when>
                                    <c:otherwise>status-draft</c:otherwise>
                                </c:choose>
                            ">${blog.status}</span>
                            <span class="activity-time">
                                <fmt:formatDate value="${blog.createdAt}" pattern="MMM dd"/>
                            </span>
                        </div>
                    </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- Recent Users --%>
        <div class="section">
            <div class="section-title">
                Recent Users
                <a href="${pageContext.request.contextPath}/admin/manage-users">View All →</a>
            </div>
            <c:choose>
                <c:when test="${empty recentUsers}">
                    <div class="empty-msg">No users yet.</div>
                </c:when>
                <c:otherwise>
                    <c:forEach var="u" items="${recentUsers}">
                    <div class="user-row">
                        <div class="user-info">
                            <div class="user-avatar">
                                ${not empty u.fullName ? u.fullName.substring(0,1).toUpperCase() : '?'}
                            </div>
                            <div>
                                <div class="user-name">${u.fullName}</div>
                                <div class="user-email">${u.email}</div>
                            </div>
                        </div>
                        <span class="role-pill
                            <c:choose>
                                <c:when test="${u.role eq 'admin'}">role-admin</c:when>
                                <c:when test="${u.role eq 'author'}">role-author</c:when>
                                <c:otherwise>role-user</c:otherwise>
                            </c:choose>
                        ">${u.role}</span>
                    </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>

    </div>
</div>

</body>
</html>
