<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>TheBlogHub</title>

<link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@300;400;700&display=swap" rel="stylesheet">

<style>
/* NAVBAR */
/* RESET */
*{
margin:0;
padding:0;
box-sizing:border-box;
}

body{
font-family: 'Merriweather', serif;
background:#f5f6f8;
}

/* ================= NAVBAR ================= */
.navbar{
display:flex;
justify-content:space-between;
align-items:center;
padding:14px 110px;
width:100%;
background:linear-gradient(90deg, #EEF5FF 0%, #F5F9FF 100%);
border-bottom:1px solid rgba(59,130,246,0.15);
border-radius:18px 18px 0 0; /* only top rounded */
box-shadow:0 4px 15px rgba(59,130,246,0.08);
position:sticky;
top:0;
z-index:1000;
}
/* LOGO */
.logo{
display:flex;
align-items:center;
gap:10px;
font-weight:700;
font-size:20px;
letter-spacing:0.5px;
color:#3B82F6;
}
.logo img{
width:30px;
}
/* NAV LINKS */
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
/* Hover underline animation */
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

/* AUTH BUTTONS */
.auth-buttons{
display:flex;
gap:14px;
}

.login-btn{

padding:8px 20px;
border:1px solid #3B82F6;
border-radius:30px;
color:#3B82F6;
text-decoration:none;
font-weight:600;
transition:0.3s;
}

.login-btn:hover{

background:#3B82F6;

color:#fff;

}

.register-btn{

padding:8px 22px;

background:#3B82F6;

border-radius:30px;

color:white;

text-decoration:none;

font-weight:600;

transition:0.3s;

}

.register-btn:hover{

background:#2563EB;

}

/* HERO */
.hero{
display:flex;
justify-content:space-between;
align-items:center;
padding:80px;
}

.hero-left{
width:50%;
}

.hero-left h1{
font-size:44px;
line-height:1.3;
margin-bottom:20px;
}

.hero-left p{
color:#555;
margin-bottom:25px;
}

.primary-btn{
font-family: 'Merriweather', serif;
background:#3B82F6;
color:white;
padding:12px 24px;
border:none;
border-radius:8px;
font-size:14px;
cursor:pointer;
}

.hero-right img{
width:520px;
border-radius:12px;
}

/* FEATURED */
.featured{
padding:40px 80px;
text-align:center;
}

.featured h2{
font-size:28px;
margin-bottom:40px;
}

.cards{
display:grid;
grid-template-columns: repeat(3, 1fr);
gap:30px;
}

.card{
background:#fff;
padding:15px;
border-radius:12px;
box-shadow:0 4px 20px rgba(0,0,0,0.05);
text-align:left;
}

.card img{
width:100%;
border-radius:10px;
}

.tag{
background:#e0ecff;
color:#3B82F6;
padding:4px 10px;
font-size:12px;
border-radius:20px;
display:inline-block;
margin-top:12px;
}

.card h3{
margin:12px 0;
font-size:18px;
}

.card p{
font-size:14px;
color:#555;
}

.card a{
display:inline-block;
margin-top:10px
font-size:14px;
text-decoration:none;
color:#3B82F6;
}

/* CATEGORIES */
.categories{
padding:40px 80px 20px 80px;
text-align:center;
}

.category-list{
margin-top:25px;
display:flex;
flex-wrap:wrap;
justify-content:center;
gap:15px;
}

.category-list span{
border:1px solid #3B82F6;
padding:8px 18px;
border-radius:25px;
color:#3B82F6;
font-size:14px;
}

/* TRENDING */
.trending{
text-align:center;
padding:40px 80px;
}

.trending-tags{
margin-top:15px;
display:flex;
justify-content:center;
gap:15px;
flex-wrap:wrap;
}

.trending-tags span{
background:#e0ecff;
color:#3B82F6;
padding:8px 18px;
border-radius:25px;
font-size:14px;
}

/* STATS */
.stats{
display:flex;
justify-content:center;
gap:80px;
padding:40px 80px;
background:white;
}

.stat-box{
text-align:center;
}

.stat-box h2{
color:#3B82F6;
font-size:32px;
}

.stat-box p{
color:#555;
}

/* NEWSLETTER */
.newsletter{
text-align:center;
padding:60px 80px 40px 80px;
background:#f9fafb;
}

.newsletter h2{
margin-bottom:10px;
}

.newsletter p{
color:#555;
margin-bottom:25px;
}

.newsletter-box{
display:flex;
justify-content:center;
gap:15px;
}

.newsletter-box input{
padding:10px 15px;
width:250px;
border:1px solid #ccc;
border-radius:8px;
font-family: 'Merriweather', serif;
}

/* blogs.jsp */

/* BLOG HEADER */
.blog-header{
text-align:center;
padding:60px 80px 30px;
}

.blog-header h1{
font-size:36px;
margin-bottom:10px;
}

.blog-header p{
color:#555;
}

/* CONTROLS */
.blog-controls{
display:flex;
justify-content:space-between;
align-items:center;
padding:20px 80px;
}

.search-input{
padding:10px 15px;
width:250px;
border:1px solid #3B82F6;
border-radius:8px;
outline:none;
font-family: 'Merriweather', serif;
}

.search-input:focus{
border:2px solid #3B82F6;
}

.filters select{
padding:8px 12px;
margin-left:10px;
border-radius:8px;
border:1px solid #3B82F6;
background:white;
color:#333;
outline:none;
cursor:pointer;
font-family: 'Merriweather', serif;
}

.filters select:focus{
border:2px solid #3B82F6;
}

/* BLOG GRID */
.blog-grid{
padding:20px 80px 60px;
}

.cards{
display:grid;
grid-template-columns: repeat(3, 1fr);
gap:30px;
}

/* PAGINATION */
.pagination{
text-align:center;
padding-bottom:60px;
}

.pagination a{
margin:0 8px;
text-decoration:none;
color:#3B82F6;
font-weight:500;
}

.pagination .active{
background:#3B82F6;
color:white;
padding:6px 12px;
border-radius:6px;
}

/* CATEGORIES PAGE */
.categories-page{
padding:70px 80px;
}

.categories-header{
text-align:center;
margin-bottom:50px;
}

.categories-header h1{
font-size:36px;
margin-bottom:10px;
}

.categories-header p{
color:#555;
}

.category-grid{
display:grid;
grid-template-columns: repeat(3, 1fr);
gap:40px;
}

.category-card{
background:#fff;
padding:30px;
border-radius:16px;
text-align:center;
box-shadow:0 4px 20px rgba(0,0,0,0.05);
transition:0.3s;
}

.category-card:hover{
transform:translateY(-5px);
box-shadow:0 8px 25px rgba(0,0,0,0.1);
}

.cat-icon{
font-size:40px;
margin-bottom:15px;
}

.category-card h3{
margin-bottom:10px;
}

.category-card p{
font-size:14px;
color:#555;
margin-bottom:10px;
}

.count{
display:block;
font-size:13px;
color:#3B82F6;
margin-bottom:15px;
}

/* Primary Outline Button */
.cat-btn{
display:inline-block;
padding:8px 20px;
border:1px solid #3B82F6;
border-radius:25px;
color:#3B82F6;
text-decoration:none;
font-weight:500;
transition:0.3s;
}

.cat-btn:hover{
background:#3B82F6;
color:#fff;
}

/* about.jsp */
/* HERO */
.about-hero{
text-align:center;
padding:90px 120px;
background:#f4f8ff;
}

.about-hero h1{
font-size:34px;
margin-bottom:15px;
}

.about-hero p{
max-width:700px;
margin:auto;
color:#555;
line-height:1.7;
}

/* STORY LAYOUT */
.about-story{
padding:90px 120px;
background:#ffffff;
}

.story-wrapper{
display:flex;
gap:80px;
align-items:flex-start;
}

.story-content{
flex:1;
}

.story-content h2{
margin-bottom:30px;
text-align:center;
color:#3B82F6;
font-size:28px;
font-weight:700;
}

.story-content p{
margin-bottom:18px;
color:#555;
line-height:1.8;
}

/* TIMELINE STYLE */
.story-timeline{
flex:1;
position:relative;
padding-left:30px;
border-left:3px solid #3B82F6;
}

.timeline-item{
margin-bottom:40px;
position:relative;
}

.timeline-item::before{
content:"";
position:absolute;
left:-38px;
top:5px;
width:14px;
height:14px;
background:#3B82F6;
border-radius:50%;
}

.year{
font-size:14px;
font-weight:600;
color:#3B82F6;
}

.timeline-item h4{
margin:6px 0;
}

.timeline-item p{
font-size:14px;
color:#666;
line-height:1.6;
}

/* TEAM SECTION */
.about-team{
padding:90px 120px;
background:#f9fbff;
text-align:center;
}

.team-header p{
max-width:600px;
margin:10px auto 50px;
color:#666;
}

.team-grid{
display:grid;
grid-template-columns: repeat(3, 1fr);
gap:40px;
}

.team-card{
background:white;
padding:30px;
border-radius:16px;
box-shadow:0 6px 20px rgba(0,0,0,0.05);
transition:0.3s;
}

.team-card:hover{
transform:translateY(-6px);
}

.team-card img{
width:120px;
height:120px;
border-radius:50%;
object-fit:cover;
margin-bottom:20px;
}

.team-card h3{
margin-bottom:5px;
}

.team-card span{
display:block;
font-size:14px;
color:#3B82F6;
margin-bottom:15px;
}

.team-card p{
font-size:14px;
color:#555;
line-height:1.6;
}

/* CTA */
.about-cta{
text-align:center;
padding:90px 120px;
}

.primary-btn{
padding:10px 24px;
background:#3B82F6;
border-radius:30px;
color:white;
text-decoration:none;
font-weight:600;
margin-right:15px;
}

.primary-btn:hover{
background:#2563EB;
}

.primary-outline-btn{
padding:10px 24px;
border:1px solid #3B82F6;
border-radius:30px;
color:#3B82F6;
text-decoration:none;
font-weight:600;
}

.primary-outline-btn:hover{
background:#3B82F6;
color:white;
}

/* contact.jsp */
/* HERO */
.contact-hero{
text-align:center;
padding:90px 120px;
background:#f4f8ff;
}

.contact-hero h1{
font-size:34px;
margin-bottom:10px;
}

.contact-hero p{
color:#555;
}

/* MAIN SECTION */
.contact-section{
display:flex;
gap:60px;
padding:90px 120px;
}

.contact-info{
flex:1;
background:#ffffff;
padding:40px;
border-radius:16px;
box-shadow:0 6px 20px rgba(0,0,0,0.05);
}

.contact-info h2{
margin-bottom:30px;
color:#3B82F6;
}

.info-item{
margin-bottom:25px;
}

.info-item h4{
margin-bottom:6px;
}

.info-item p{
color:#555;
}

.social-links{
margin-top:20px;
display:flex;
gap:15px;
}

.social-links a{
text-decoration:none;
color:#3B82F6;
font-weight:600;
}

/* FORM */
.contact-form{
flex:1;
background:#ffffff;
padding:40px;
border-radius:16px;
box-shadow:0 6px 20px rgba(0,0,0,0.05);
}

.contact-form h2{
margin-bottom:30px;
color:#3B82F6;
}

.form-group{
margin-bottom:20px;
}

.form-group input,
.form-group textarea{
width:100%;
padding:12px 15px;
border:1px solid #ddd;
border-radius:8px;
font-family:'Merriweather', serif;
font-size:14px;
transition:0.3s;
}

.form-group input:focus,
.form-group textarea:focus{
border-color:#3B82F6;
outline:none;
box-shadow:0 0 0 3px rgba(59,130,246,0.1);
}

.primary-btn{
padding:10px 24px;
background:#3B82F6;
border-radius:30px;
color:white;
text-decoration:none;
font-weight:600;
border:none;
cursor:pointer;
transition:0.3s;
}

.primary-btn:hover{
background:#2563EB;
}

/* FAQ */
/* FAQ SECTION */
.faq-section{
padding:100px 120px;
background:#f9fbff;
}

.faq-container{
display:flex;
gap:80px;
}

/* LEFT SIDE */
.faq-left{
flex:1;
}

.faq-left h2{
color:#3B82F6;
margin-bottom:20px;
}

.faq-left p{
color:#555;
margin-bottom:25px;
line-height:1.7;
}

.ask-btn{
display:inline-block;
padding:10px 22px;
border:1px solid #3B82F6;
border-radius:30px;
color:#3B82F6;
text-decoration:none;
font-weight:600;
transition:0.3s;
}

.ask-btn:hover{
background:#3B82F6;
color:white;
}

/* RIGHT SIDE ACCORDION */
.faq-right{
flex:1.5;
}

.faq-item{
background:white;
border-radius:12px;
margin-bottom:20px;
box-shadow:0 4px 15px rgba(0,0,0,0.05);
overflow:hidden;
}

.faq-question{
padding:18px 22px;
font-weight:600;
cursor:pointer;
display:flex;
justify-content:space-between;
align-items:center;
}

.faq-question:hover{
color:#3B82F6;
}

.faq-answer{
padding:0 22px 18px 22px;
color:#555;
display:none;
line-height:1.6;
}

.faq-item.active .faq-answer{
display:block;
}

.faq-item.active .icon{
color:#3B82F6;
}

/* MAP */
.map-section{
padding:0 120px 90px 120px;
}

.map-section iframe{
width:100%;
height:350px;
border-radius:16px;
}

.info-item{
display:flex;
gap:15px;
align-items:flex-start;
margin-bottom:25px;
}

.info-item img{
width:26px;
margin-top:3px;
}

.social-links{
margin-top:25px;
display:flex;
gap:15px;
}

.social-links img{
width:28px;
transition:0.3s;
}

.social-links img:hover{
transform:scale(1.1);
}

/* News */
/* HERO */
.news-hero{
text-align:center;
padding:90px 120px;
background:#f4f8ff;
}

.news-hero h1{
font-size:34px;
margin-bottom:10px;
}

.news-hero p{
color:#555;
}

/* FEATURED */
.featured-news{
padding:80px 120px;
}

.featured-grid{
display:grid;
grid-template-columns:1fr 1fr;
gap:50px;
align-items:center;
}

.featured-image img{
width:80%;
border-radius:18px;
}

.featured-content h2{
margin:15px 0;
}

.news-category{
font-size:13px;
font-weight:600;
color:#3B82F6;
}

.meta{
margin:20px 0;
display:flex;
gap:25px;
font-size:14px;
color:#777;
}

/* GRID */
.modern-news-grid{
padding:40px 120px 100px 120px;
display:grid;
grid-template-columns:repeat(3,1fr);
gap:40px;
}

.modern-card{
background:white;
border-radius:18px;
box-shadow:0 10px 30px rgba(0,0,0,0.05);
overflow:hidden;
transition:0.3s;
}

.modern-card:hover{
transform:translateY(-8px);
}

.modern-card img{
width:100%;
height:220px;
object-fit:cover;
}

.card-body{
padding:25px;
}

.card-body h3{
margin:12px 0;
}

.card-body p{
color:#555;
font-size:14px;
}

.card-body a{
display:inline-block;
margin-top:15px;
text-decoration:none;
color:#3B82F6;
font-weight:600;
}

/* Podcasts */
/* HERO */
.podcast-hero{
padding:120px 120px 80px 120px;
background:linear-gradient(135deg,#F4F8FF,#EAF2FF);
text-align:center;
}

.hero-badge{
display:inline-block;
padding:6px 16px;
background:rgba(59,130,246,0.1);
color:#3B82F6;
border-radius:20px;
font-size:13px;
margin-bottom:20px;
}

.podcast-hero h1{
font-size:42px;
margin-bottom:20px;
}

.podcast-hero p{
max-width:600px;
margin:auto;
color:#555;
}

/* PODCAST GRID */
.podcast-section{
padding:60px 120px 100px 120px;
}

.podcast-grid{
display:grid;
grid-template-columns:repeat(3,1fr);
gap:40px;
}

.podcast-card{
background:white;
border-radius:18px;
padding-bottom:25px;
box-shadow:0 10px 30px rgba(0,0,0,0.05);
transition:0.3s;
}

.podcast-card:hover{
transform:translateY(-8px);
}

.podcast-image{
position:relative;
}

.podcast-image img{
width:100%;
height:230px;
object-fit:cover;
border-radius:18px 18px 0 0;
}

.play-icon{
position:absolute;
left:20px;
bottom:20px;
background:white;
width:45px;
height:45px;
border-radius:50%;
display:flex;
justify-content:center;
align-items:center;
font-size:18px;
color:#3B82F6;
box-shadow:0 5px 15px rgba(0,0,0,0.1);
}

.duration{
position:absolute;
right:20px;
bottom:20px;
font-size:13px;
color:white;
background:rgba(0,0,0,0.5);
padding:5px 10px;
border-radius:20px;
}

.podcast-card h3{
padding:20px 25px 10px 25px;
}

.podcast-card p{
padding:0 25px;
font-size:14px;
color:#555;
}

.podcast-btn{
display:inline-block;
margin:20px 25px 0 25px;
padding:8px 18px;
border:1px solid #3B82F6;
border-radius:8px;
color:#3B82F6;
text-decoration:none;
font-weight:600;
transition:0.3s;
}

.podcast-btn:hover{
background:#3B82F6;
color:white;
}

/* =============================
RESOURCES HERO
============================= */
.resources-hero{
padding:120px 120px 80px 120px;
background:linear-gradient(135deg,#F4F8FF,#EAF2FF);
text-align:center;
}

.resources-hero h1{
font-size:42px;
margin-bottom:20px;
}

.resources-hero p{
max-width:650px;
margin:auto;
color:#555;
}

/* =============================
FEATURED RESOURCE
============================= */
.featured-resource{
padding:80px 120px;
display:flex;
gap:60px;
align-items:center;
}

.featured-image{
flex:1;
}

.featured-image img{
width:100%;
height:320px;
object-fit:cover;
border-radius:18px;
box-shadow:0 10px 30px rgba(0,0,0,0.05);
}

.featured-content{
flex:1;
}

.featured-content h2{
font-size:28px;
margin-bottom:15px;
}

.featured-content p{
color:#555;
margin-bottom:25px;
}

.resource-meta{
display:flex;
flex-wrap:wrap;
gap:25px;
margin-bottom:25px;
font-size:14px;
}

.resource-meta span{
color:#3B82F6;
font-weight:600;
}

.primary-btn{
display:inline-block;
padding:10px 22px;
background:#3B82F6;
border-radius:8px;
color:white;
text-decoration:none;
font-weight:600;
transition:0.3s;
}

.primary-btn:hover{
background:#2563EB;
}

/* =============================
RESOURCE GRID
============================= */
.resources-section{
padding:60px 120px 120px 120px;
}

.resources-grid{
display:grid;
grid-template-columns:repeat(3,1fr);
gap:40px;
}

.resource-card{
background:white;
border-radius:18px;
padding-bottom:25px;
box-shadow:0 10px 30px rgba(0,0,0,0.05);
transition:0.3s;
}

.resource-card:hover{
transform:translateY(-8px);
}

.resource-card img{
width:100%;
height:230px;
object-fit:cover;
border-radius:18px 18px 0 0;
}

.resource-card h3{
padding:20px 25px 10px 25px;
}

.resource-card p{
padding:0 25px;
font-size:14px;
color:#555;
}

.card-buttons{
display:flex;
gap:15px;
padding:20px 25px 0 25px;
}

.outline-btn{
padding:8px 18px;
border:1px solid #3B82F6;
border-radius:8px;
color:#3B82F6;
text-decoration:none;
font-weight:600;
transition:0.3s;
}

.outline-btn:hover{
background:#3B82F6;
color:white;
}

</style>
</head>
<body>
<nav class="navbar">
    <div class="logo">
        <img src="${pageContext.request.contextPath}/assets/images/logo.png" alt="Logo">
        The Blog Hub
    </div>
    <ul class="nav-links">
        <li><a href="${pageContext.request.contextPath}/home">Home</a></li>
        <li><a href="${pageContext.request.contextPath}/blogs">Blogs</a></li>
        <li><a href="${pageContext.request.contextPath}/podcasts">Podcasts</a></li>
        <li><a href="${pageContext.request.contextPath}/resources">Resources</a></li>
        <li><a href="${pageContext.request.contextPath}/about">About</a></li>
        <li><a href="${pageContext.request.contextPath}/contact">Contact</a></li>
    </ul>
    <div class="auth-buttons">
        <a href="${pageContext.request.contextPath}/auth/login" class="login-btn">Sign In</a>
        <a href="${pageContext.request.contextPath}/auth/register" class="register-btn">Join Now</a>
    </div>
</nav>
</body>
</html>