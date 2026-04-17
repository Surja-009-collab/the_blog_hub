<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
<title>About Us - The Blog Hub</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<style>
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
body { background:#f5f7fb; color:#1e293b; }

/* HERO */
.about-hero {
    text-align:center;
    padding:90px 20px 80px;
    background:#eef2fb;
}
.about-hero h1 {
    font-size:32px;
    font-weight:700;
    max-width:750px;
    margin:0 auto 16px;
    line-height:1.4;
}
.about-hero p {
    color:#555;
    font-size:15px;
    max-width:550px;
    margin:0 auto;
    line-height:1.7;
}

/* STORY */
.about-story {
    padding:80px 120px;
    background:white;
}
.story-wrapper {
    display:flex;
    justify-content:space-between;
    gap:80px;
    align-items:flex-start;
}
.story-content { width:48%; }
.story-content h2 {
    font-size:24px;
    font-weight:700;
    color:#3b82f6;
    margin-bottom:24px;
}
.story-content p {
    color:#555;
    font-size:14px;
    line-height:1.9;
    margin-bottom:16px;
}

/* TIMELINE */
.story-timeline {
    width:45%;
    padding-left:24px;
    border-left:2px solid #3b82f6;
    position:relative;
}
.timeline-item {
    margin-bottom:34px;
    position:relative;
}
.timeline-item::before {
    content:'';
    width:12px; height:12px;
    background:#3b82f6;
    border-radius:50%;
    position:absolute;
    left:-31px;
    top:4px;
}
.year {
    font-size:12px;
    color:#3b82f6;
    font-weight:700;
    letter-spacing:1px;
}
.timeline-item h4 {
    font-size:15px;
    font-weight:600;
    margin:4px 0 6px;
    color:#1e293b;
}
.timeline-item p {
    font-size:13px;
    color:#64748b;
    line-height:1.6;
}

/* TEAM */
.about-team {
    padding:80px 120px;
    background:#f8fafc;
    text-align:center;
}
.about-team h2 {
    font-size:26px;
    font-weight:700;
    margin-bottom:8px;
    color:#1e293b;
}
.about-team > p {
    color:#64748b;
    font-size:14px;
    margin-bottom:48px;
}
.team-grid {
    display:flex;
    gap:24px;
    justify-content:center;
    flex-wrap:wrap;
}
.team-card {
    background:white;
    padding:36px 28px;
    width:290px;
    border-radius:16px;
    box-shadow:0 4px 20px rgba(0,0,0,0.06);
    border:1px solid #e2e8f0;
    transition:transform 0.2s, box-shadow 0.2s;
}
.team-card:hover {
    transform:translateY(-4px);
    box-shadow:0 8px 30px rgba(0,0,0,0.1);
}
.team-card img {
    width:80px; height:80px;
    border-radius:50%;
    object-fit:cover;
    margin-bottom:14px;
    border:3px solid #e2e8f0;
}
.team-card h3 {
    font-size:16px;
    font-weight:600;
    color:#1e293b;
    margin-bottom:4px;
}
.team-card .role {
    font-size:13px;
    color:#3b82f6;
    font-weight:500;
    margin-bottom:10px;
    display:block;
}
.team-card p {
    font-size:13px;
    color:#64748b;
    line-height:1.6;
}

/* CTA */
.about-cta {
    text-align:center;
    padding:70px 40px;
    background:white;
}
.about-cta h3 {
    font-size:22px;
    font-weight:700;
    margin-bottom:8px;
}
.about-cta p {
    color:#64748b;
    font-size:14px;
    margin-bottom:28px;
}
.btn {
    padding:11px 26px;
    border-radius:25px;
    border:none;
    cursor:pointer;
    font-size:13px;
    font-weight:600;
    margin:5px;
    transition:0.2s;
}
.btn-primary { background:#3b82f6; color:white; }
.btn-primary:hover { background:#2563eb; }
.btn-outline { border:1.5px solid #3b82f6; color:#3b82f6; background:transparent; }
.btn-outline:hover { background:#eff6ff; }

@media(max-width:900px){
    .about-story, .about-team { padding:60px 24px; }
    .story-wrapper { flex-direction:column; gap:40px; }
    .story-content, .story-timeline { width:100%; }
}
</style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<!-- HERO -->
<section class="about-hero">
    <h1>${about.heroTitle}</h1>
    <p>${about.heroSubtitle}</p>
</section>

<!-- STORY + TIMELINE -->
<section class="about-story">
    <div class="story-wrapper">

        <div class="story-content">
            <h2>Our Story</h2>
            <p>${about.story1}</p>
            <p>${about.story2}</p>
            <p>${about.story3}</p>
        </div>

        <div class="story-timeline">
            <div class="timeline-item">
                <span class="year">${about.year1}</span>
                <h4>${about.title1}</h4>
                <p>${about.desc1}</p>
            </div>
            <div class="timeline-item">
                <span class="year">${about.year2}</span>
                <h4>${about.title2}</h4>
                <p>${about.desc2}</p>
            </div>
            <div class="timeline-item">
                <span class="year">${about.year3}</span>
                <h4>${about.title3}</h4>
                <p>${about.desc3}</p>
            </div>
        </div>

    </div>
</section>

<!-- TEAM -->
<section class="about-team">
    <h2>Meet The Team</h2>
    <p>The passionate minds behind The Blog Hub, working together to deliver meaningful digital experiences.</p>

    <div class="team-grid">

        <div class="team-card">
            <img src="${pageContext.request.contextPath}/assets/images/visitor/about/team1.jpg"
                 onerror="this.src='https://ui-avatars.com/api/?name=${about.teamName1}&background=3b82f6&color=fff&size=80'">
            <h3>${about.teamName1}</h3>
            <span class="role">${about.teamRole1}</span>
            <p>${about.teamBio1}</p>
        </div>

        <div class="team-card">
            <img src="${pageContext.request.contextPath}/assets/images/visitor/about/team2.jpg"
                 onerror="this.src='https://ui-avatars.com/api/?name=${about.teamName2}&background=3b82f6&color=fff&size=80'">
            <h3>${about.teamName2}</h3>
            <span class="role">${about.teamRole2}</span>
            <p>${about.teamBio2}</p>
        </div>

        <div class="team-card">
            <img src="${pageContext.request.contextPath}/assets/images/visitor/about/team3.jpg"
                 onerror="this.src='https://ui-avatars.com/api/?name=${about.teamName3}&background=3b82f6&color=fff&size=80'">
            <h3>${about.teamName3}</h3>
            <span class="role">${about.teamRole3}</span>
            <p>${about.teamBio3}</p>
        </div>

    </div>
</section>

<!-- CTA -->
<section class="about-cta">
    <h3>Be Part of Our Journey</h3>
    <p>Start exploring insights or contribute your own ideas today.</p>
    <button class="btn btn-primary" onclick="location.href='${pageContext.request.contextPath}/author/explore'">Explore Articles</button>
    <button class="btn btn-outline" onclick="location.href='${pageContext.request.contextPath}/auth/register'">Join as Author</button>
</section>

<jsp:include page="footer.jsp" />

</body>
</html>