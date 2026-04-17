<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Categories Page</title>
</head>
<body>


	<jsp:include page="navbar.jsp" />
	
	
<section class="categories-page">

    <div class="categories-header">
        <h1>Explore Categories</h1>
        <p>Browse articles by topics that interest you the most.</p>
    </div>

    <div class="category-grid">

        <!-- Category 1 -->
        <div class="category-card">
            <div class="cat-icon">💻</div>
            <h3>Technology</h3>
            <p>AI, Web Development, Cloud and more.</p>
            <span class="count">25 Articles</span>
            <a href="blogs.jsp" class="cat-btn">Explore</a>
        </div>

        <!-- Category 2 -->
        <div class="category-card">
            <div class="cat-icon">🌿</div>
            <h3>Lifestyle</h3>
            <p>Healthy habits and sustainable living tips.</p>
            <span class="count">18 Articles</span>
            <a href="blogs.jsp" class="cat-btn">Explore</a>
        </div>

        <!-- Category 3 -->
        <div class="category-card">
            <div class="cat-icon">🚀</div>
            <h3>Startup</h3>
            <p>Entrepreneurship and business growth.</p>
            <span class="count">12 Articles</span>
            <a href="blogs.jsp" class="cat-btn">Explore</a>
        </div>

        <!-- Category 4 -->
        <div class="category-card">
            <div class="cat-icon">📈</div>
            <h3>Marketing</h3>
            <p>Brand strategy and digital marketing insights.</p>
            <span class="count">15 Articles</span>
            <a href="blogs.jsp" class="cat-btn">Explore</a>
        </div>

        <!-- Category 5 -->
        <div class="category-card">
            <div class="cat-icon">🎨</div>
            <h3>Design</h3>
            <p>UI/UX principles and creative inspiration.</p>
            <span class="count">10 Articles</span>
            <a href="blogs.jsp" class="cat-btn">Explore</a>
        </div>

        <!-- Category 6 -->
        <div class="category-card">
            <div class="cat-icon">❤️</div>
            <h3>Health</h3>
            <p>Wellness, fitness and mental health guides.</p>
            <span class="count">8 Articles</span>
            <a href="blogs.jsp" class="cat-btn">Explore</a>
        </div>

    </div>

</section>

	<jsp:include page="footer.jsp" />
</body>
</html>