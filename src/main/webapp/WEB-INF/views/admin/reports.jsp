<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String username = (String) session.getAttribute("username");
    if(username == null){
        username = "Admin";
    }
%>

<!DOCTYPE html>
<html>
<head>
<title>Reports & Analytics</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600&family=Merriweather:wght@700&display=swap" rel="stylesheet">

<style>
/* COMMON STYLES */
*{
    margin:0;
    padding:0;
    box-sizing:border-box;
    font-family:'Poppins', sans-serif;
}

body{
    display:flex; /* Required for sidebar and main alignment */
    height:100vh;
    background:#f1f5f9;
}

/* ===== MAIN CONTENT AREA ===== */
.main{
    flex:1;
    padding:40px;
    overflow-y:auto;
}

.header h1{
    font-size:28px;
    color:#0f172a;
}

.header p{
    color:#64748b;
    margin-bottom:30px;
}

/* ===== ANALYTICS GRID ===== */
.analytics-grid{
    display:grid;
    grid-template-columns:1fr 1fr;
    gap:20px;
    margin-bottom:30px;
}

.card{
    background:white;
    border:1px solid #e2e8f0;
    border-radius:18px;
    padding:25px;
    box-shadow:0 4px 15px rgba(0,0,0,0.04);
}

.card-header{
    display:flex;
    align-items:flex-start;
    gap:12px;
    margin-bottom:15px;
}

.card-icon{
    width:40px;
    height:40px;
    background:#e0f2fe;
    border-radius:10px;
    display:flex;
    align-items:center;
    justify-content:center;
}

.card-icon img{
    width:20px;
}

.card-header h3{
    font-size:17px;
    margin-bottom:2px;
    color:#0f172a;
}

.card-header span{
    font-size:13px;
    color:#64748b;
}

.metric{
    display:flex;
    justify-content:space-between;
    background:#f1f5f9;
    padding:12px 15px;
    border-radius:10px;
    margin-bottom:10px;
    font-size:14px;
    color:#475569;
}

/* ===== TRENDS SECTION ===== */
.trends{
    background:white;
    border:1px solid #e2e8f0;
    border-radius:18px;
    padding:30px;
    box-shadow:0 4px 15px rgba(0,0,0,0.04);
}

.trends h2{
    font-size:22px;
    margin-bottom:5px;
}

.trends p{
    color:#64748b;
    margin-bottom:20px;
}

.month{
    display:flex;
    justify-content:space-between;
    padding:15px 20px;
    border:1px solid #e2e8f0;
    border-radius:12px;
    margin-bottom:12px;
    font-size:14px;
    color:#475569;
}

.month span{
    margin-left:20px;
}
</style>
</head>

<body>

    <jsp:include page="sidebar.jsp" />

    <div class="main">

        <div class="header">
            <h1>Reports & Analytics</h1>
            <p>Comprehensive analytics and reports about the Blog Hub platform.</p>
        </div>

        <div class="analytics-grid">

            <div class="card">
                <div class="card-header">
                    <div class="card-icon">
                        <%-- Updated path to include /assets/ as per directory structure --%>
                        <img src="${pageContext.request.contextPath}/assets/images/admin/growth.png">
                    </div>
                    <div>
                        <h3>Platform Growth</h3>
                        <span>User and content growth metrics</span>
                    </div>
                </div>
                <div class="metric">New Users (This Month) <strong>234</strong></div>
                <div class="metric">New Posts (This Month) <strong>456</strong></div>
                <div class="metric">Active Users (Today) <strong>1,234</strong></div>
            </div>

            <div class="card">
                <div class="card-header">
                    <div class="card-icon">
                        <img src="${pageContext.request.contextPath}/assets/images/admin/statistics-report.png">
                    </div>
                    <div>
                        <h3>Content Statistics</h3>
                        <span>User and content growth metrics</span>
                    </div>
                </div>
                <div class="metric">Total Posts <strong>1,234</strong></div>
                <div class="metric">Total Comments <strong>5,678</strong></div>
                <div class="metric">Average Views per Post <strong>234</strong></div>
            </div>

            <div class="card">
                <div class="card-header">
                    <div class="card-icon">
                        <img src="${pageContext.request.contextPath}/assets/images/admin/statistics.png">
                    </div>
                    <div>
                        <h3>User Analytics</h3>
                        <span>User and content growth metrics</span>
                    </div>
                </div>
                <div class="metric">Total Users <strong>5,678</strong></div>
                <div class="metric">Active Authors <strong>567</strong></div>
                <div class="metric">User Retention Rate <strong>78.5%</strong></div>
            </div>

            <div class="card">
                <div class="card-header">
                    <div class="card-icon">
                        <img src="${pageContext.request.contextPath}/assets/images/admin/performance.png">
                    </div>
                    <div>
                        <h3>Platform Performance</h3>
                        <span>User and content growth metrics</span>
                    </div>
                </div>
                <div class="metric">Average Response Time <strong>124ms</strong></div>
                <div class="metric">Uptime (30 days) <strong>99.9%</strong></div>
                <div class="metric">Server Health <strong>Excellent</strong></div>
            </div>

        </div>

        <div class="trends">
            <h2>Monthly Trends</h2>
            <p>Platform metrics over the last 12 months</p>

            <div class="month">
                January
                <div>
                    <span>Users: 4,200</span>
                    <span>Posts: 320</span>
                    <span>Views: 24,500</span>
                </div>
            </div>

            <div class="month">
                February
                <div>
                    <span>Users: 4,456</span>
                    <span>Posts: 378</span>
                    <span>Views: 28,900</span>
                </div>
            </div>

            <div class="month">
                March
                <div>
                    <span>Users: 4,892</span>
                    <span>Posts: 412</span>
                    <span>Views: 32,100</span>
                </div>
            </div>

            <div class="month">
                April
                <div>
                    <span>Users: 5,234</span>
                    <span>Posts: 456</span>
                    <span>Views: 35,600</span>
                </div>
            </div>

            <div class="month">
                May
                <div>
                    <span>Users: 5,567</span>
                    <span>Posts: 489</span>
                    <span>Views: 38,900</span>
                </div>
            </div>

            <div class="month">
                June (Current)
                <div>
                    <span>Users: 5,678</span>
                    <span>Posts: 501</span>
                    <span>Views: 41,200</span>
                </div>
            </div>
        </div>

    </div>
</body>
</html>