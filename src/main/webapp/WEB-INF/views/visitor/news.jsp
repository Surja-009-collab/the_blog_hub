<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>News Page</title>
</head>
<body>

<jsp:include page="navbar.jsp" />

<!-- HERO -->
<!-- HERO -->

<section class="news-hero">
    <h1>Latest News & Updates</h1>
    <p>Stay informed with the latest developments in technology, startups, and digital innovation.</p>
</section>



<!-- FEATURED NEWS -->

<section class="featured-news">

    <div class="featured-grid">

        <div class="featured-image">
            <img src="<%= request.getContextPath() %>/assets/images/news1.jpg" alt="">
        </div>

        <div class="featured-content">
            <span class="news-category">Environment</span>
            <h2>Global Climate Summit Addresses Urgent Climate Action</h2>
            <p>
                World leaders gathered to discuss renewable energy targets,
                emission reductions, and sustainable development goals.
            </p>

            <div class="meta">
                <span>October 10, 2026</span>
                <span>By Editorial Team</span>
            </div>

            <a href="#" class="primary-outline-btn">Read More →</a>
        </div>

    </div>

</section>


<!-- NEWS CARDS -->

<section class="modern-news-grid">

    <div class="modern-card">
        <img src="<%= request.getContextPath() %>/assets/images/news2.jpg">
        <div class="card-body">
            <span class="news-category">Politics</span>
            <h3>A Decisive Victory for Progressive Policies</h3>
            <p>Major policy shifts signal new directions for governance.</p>
            <a href="#">Read More →</a>
        </div>
    </div>

    <div class="modern-card">
        <img src="<%= request.getContextPath() %>/assets/images/news3.jpg">
        <div class="card-body">
            <span class="news-category">Technology</span>
            <h3>Tech Giants Unveil Cutting-Edge AI Innovations</h3>
            <p>New breakthroughs promise to transform industries worldwide.</p>
            <a href="#">Read More →</a>
        </div>
    </div>

    <div class="modern-card">
        <img src="<%= request.getContextPath() %>/assets/images/news4.jpg">
        <div class="card-body">
            <span class="news-category">Health</span>
            <h3>COVID-19 Variants Continue to Evolve</h3>
            <p>Experts monitor global trends and vaccination updates.</p>
            <a href="#">Read More →</a>
        </div>
    </div>

</section>

<jsp:include page="footer.jsp" />

</body>
</html>