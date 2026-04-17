<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>The Blog Hub - Home</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&family=Merriweather:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <style>
        :root {
            --primary: #3b82f6;
            --primary-dark: #2563eb;
            --text-dark: #111827;
            --text-muted: #6b7280;
            --bg: #f9fafb;
            --card-shadow: 0 1px 3px rgba(0,0,0,0.08), 0 8px 24px rgba(0,0,0,0.04);
        }
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'Poppins',sans-serif; background:var(--bg); color:var(--text-dark); overflow-x:hidden; }

        /* ── HERO ──────────────────────────────────────────────── */
         /* ── HERO ─────────────────────────────────────────── */
        .hero {
            display:flex; align-items:center; gap:60px; padding:80px 8% 72px;
            background:linear-gradient(135deg, #fff 0%, #f0f7ff 55%, #e0eeff 100%);
            border-bottom:1px solid var(--border); position:relative; overflow:hidden;
        }
        .hero::after {
            content:''; position:absolute; right:-80px; top:-80px;
            width:400px; height:400px; border-radius:50%;
            background:radial-gradient(circle, rgba(59,130,246,0.07), transparent 70%);
            pointer-events:none;
        }
        .hero-content { flex:1; z-index:1; }
        .hero-badge {
            display:inline-flex; align-items:center; gap:7px;
            background:var(--primary-light); color:var(--primary);
            font-size:12px; font-weight:700; padding:6px 16px;
            border-radius:30px; margin-bottom:22px; letter-spacing:0.5px;
            text-transform:uppercase;
        }
        .hero-content h1 {
            font-family:'Merriweather',serif;
            font-size:clamp(30px,4.2vw,52px); font-weight:700;
            line-height:1.13; margin-bottom:20px;
        }
        .hero-content h1 em { color:var(--primary); font-style:normal; }
        .hero-content p {
            font-size:clamp(14px,1.4vw,17px); color:var(--text-muted);
            line-height:1.75; margin-bottom:32px; max-width:460px;
        }
        .hero-btns { display:flex; gap:14px; flex-wrap:wrap; }
        .btn-primary {
            display:inline-flex; align-items:center; gap:9px;
            background:var(--primary); color:white; padding:14px 28px;
            border-radius:12px; font-weight:700; font-size:15px;
            text-decoration:none; transition:all .25s;
            box-shadow:0 4px 14px rgba(59,130,246,.35);
        }
        .btn-primary:hover { background:var(--primary-dark); transform:translateY(-2px); box-shadow:0 6px 20px rgba(59,130,246,.45); }
        .btn-outline {
            display:inline-flex; align-items:center; gap:8px;
            background:transparent; color:var(--text-dark); padding:13px 24px;
            border-radius:12px; font-weight:600; font-size:15px;
            text-decoration:none; border:2px solid var(--border); transition:all .25s;
        }
        .btn-outline:hover { border-color:var(--primary); color:var(--primary); background:var(--primary-light); }
        .hero-img { flex:1; max-width:480px; z-index:1; }
        .hero-img img { width:100%; border-radius:20px; box-shadow:0 24px 60px rgba(59,130,246,.12), 0 8px 24px rgba(0,0,0,.07); display:block; }

     

        /* ── CATEGORY FILTER ──────────────────────────────────── */
        .filter-bar {
            padding:30px 8% 0;
            display:flex; gap:10px; flex-wrap:wrap; justify-content:center;
        }
        .cat-pill {
            padding:8px 22px; border-radius:30px;
            border:1.5px solid #e5e7eb; color:var(--text-muted);
            font-size:13px; font-weight:600; cursor:pointer;
            background:white; transition:0.2s;
        }
        .cat-pill:hover { border-color:var(--primary); color:var(--primary); }
        .cat-pill.active { background:var(--primary); color:white; border-color:var(--primary); }

        /* ── ARTICLES SECTION ─────────────────────────────────── */
        .articles { padding:40px 8% 80px; }
        .sec-header {
            display:flex; justify-content:space-between;
            align-items:center; margin-bottom:32px;
        }
        .sec-header h2 { font-size:clamp(20px,2vw,26px); font-weight:700; }
        .view-all {
            color:var(--primary); text-decoration:none;
            font-weight:600; font-size:14px;
            display:flex; align-items:center; gap:4px;
        }
        .view-all:hover { text-decoration:underline; }

        /* ── BLOG CARD GRID ───────────────────────────────────── */
        .blog-grid {
            display:grid;
            grid-template-columns:repeat(auto-fill, minmax(320px, 1fr));
            gap:28px;
        }
        .blog-card {
            background:white; border-radius:18px; overflow:hidden;
            box-shadow:var(--card-shadow); transition:0.3s;
            border:1px solid #f3f4f6; display:flex; flex-direction:column;
        }
        .blog-card:hover { transform:translateY(-6px); box-shadow:0 12px 40px rgba(0,0,0,0.1); }
        .blog-card.hidden { display:none; }

        /* ── CARD THUMBNAIL ───────────────────────────────────── */
        .card-thumb {
            position:relative; width:100%; height:210px;
            overflow:hidden; flex-shrink:0;
        }
        .card-thumb img {
            width:100%; height:100%; object-fit:cover;
            display:block; transition:transform 0.4s ease;
        }
        .blog-card:hover .card-thumb img { transform:scale(1.04); }

        /* Placeholder when no thumbnail */
        .card-thumb-placeholder {
            width:100%; height:210px;
            background:linear-gradient(135deg,#dbeafe 0%,#ede9fe 100%);
            display:flex; align-items:center; justify-content:center;
            font-size:52px; flex-shrink:0;
        }

        .cat-tag {
            position:absolute; top:14px; left:14px;
            background:rgba(255,255,255,0.95);
            color:var(--primary); font-size:11px; font-weight:700;
            padding:4px 12px; border-radius:20px;
            text-transform:uppercase; letter-spacing:0.3px;
        }

        /* ── CARD BODY ────────────────────────────────────────── */
        .card-body { padding:10px 22px 22px; flex:1; display:flex; flex-direction:column; }

        .card-body h3 {
            font-family:'Merriweather',serif;
            font-size:clamp(15px,1.4vw,17px);
            font-weight:700; line-height:1.45;
            margin-bottom:10px; color:var(--text-dark);
            display:-webkit-box; -webkit-line-clamp:2;
            -webkit-box-orient:vertical; overflow:hidden;
        }
        .card-excerpt {
            font-size:13px; color:var(--text-muted);
            line-height:1.65; margin-bottom:16px; flex:1;
            display:-webkit-box; -webkit-line-clamp:2;
            -webkit-box-orient:vertical; overflow:hidden;
        }

        /* ── CARD META ROW ────────────────────────────────────── */
        .card-meta {
            display:flex; justify-content:space-between;
            align-items:center; padding-top:14px;
            border-top:1px solid #f3f4f6; margin-top:auto;
        }
        .author-info {
            display:flex; align-items:center; gap:8px;
        }
        .author-avatar {
            width:30px; height:30px; border-radius:50%;
            object-fit:cover; border:2px solid #e5e7eb;
        }
        .author-details { display:flex; flex-direction:column; }
        .author-name { font-size:12px; font-weight:600; color:var(--text-dark); }
        .post-date   { font-size:11px; color:#9ca3af; }

        .card-stats { display:flex;
    gap:12px;
    align-items:center;}
        .stat {
             display:flex;
    align-items:center;
    gap:5px;
    font-size:12px;
    height:24px;
        }
        .stat:hover { color:var(--primary); }
        .stat.liked i { color:#ef4444; }

        /* ── READ MORE ROW ────────────────────────────────────── */
        .card-footer {
            display:flex; justify-content:flex-end;
            margin-top:12px;
        }
        .read-more {
            color:var(--primary); font-weight:600; font-size:13px;
            text-decoration:none; display:flex; align-items:center; gap:4px;
            transition:0.2s;
        }
        .read-more:hover { gap:7px; }

        /* ── EMPTY STATE ──────────────────────────────────────── */
        .empty-state {
            grid-column:1/-1; text-align:center; padding:80px 20px;
            color:var(--text-muted);
        }
        .empty-state i { font-size:56px; color:#d1d5db; display:block; margin-bottom:16px; }
        .empty-state h3 { font-size:18px; font-weight:600; margin-bottom:8px; }

        /* ── TOAST ────────────────────────────────────────────── */
        .toast {
            position:fixed; bottom:28px; right:28px;
            background:#1e293b; color:white;
            padding:12px 22px; border-radius:10px;
            font-size:14px; z-index:9999;
            opacity:0; transition:0.35s; pointer-events:none;
        }
        .toast.show { opacity:1; }

        /* ── RESPONSIVE ───────────────────────────────────────── */
        @media(max-width:900px) {
            .hero { flex-direction:column; padding:60px 6%; gap:40px; text-align:center; }
            .hero-img { max-width:100%; }
            .hero-text p { margin:0 auto 32px; }
            .filter-bar { padding:24px 5% 0; }
            .articles { padding:30px 5% 60px; }
            .blog-grid { grid-template-columns:repeat(auto-fill,minmax(280px,1fr)); gap:20px; }
        }
        @media(max-width:600px) {
            .hero { padding:40px 5%; }
            .articles { padding:24px 4% 50px; }
            .blog-grid { grid-template-columns:1fr; }
            .card-thumb, .card-thumb-placeholder { height:185px; }
        }
    </style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<%-- ══ HERO ══════════════════════════════════════════════════════ --%>
<section class="hero">
    <div class="hero-content">
        <div class="hero-badge"><i class="fa-solid fa-fire-flame-curved"></i> Trending Now</div>
        <h1>Unlocking Insights,<br><em>One Article</em> at a Time</h1>
        <p>Explore technology, design, AI, lifestyle and more — written by passionate authors. Join thousands of readers learning something new every day.</p>
        <div class="hero-btns">
            <a href="${pageContext.request.contextPath}/blogs" class="btn-primary">
                Explore Articles <i class="fa-solid fa-arrow-right"></i>
            </a>
            <a href="${pageContext.request.contextPath}/auth/register" class="btn-outline">
                Join Free <i class="fa-regular fa-user"></i>
            </a>
        </div>
    </div>
    <div class="hero-img">
        <img src="${pageContext.request.contextPath}/assets/images/visitor/home/hero.jpg"
             alt="The Blog Hub" onerror="this.parentElement.style.display='none'">
    </div>
</section>

<%-- ══ CATEGORY FILTER ══════════════════════════════════════════ --%>
<div class="filter-bar">
    <button class="cat-pill active" data-filter="All">All</button>
    <button class="cat-pill" data-filter="Technology">Technology</button>
    <button class="cat-pill" data-filter="AI">AI</button>
    <button class="cat-pill" data-filter="Design">Design</button>
    <button class="cat-pill" data-filter="Lifestyle">Lifestyle</button>
    <button class="cat-pill" data-filter="Business">Business</button>
    <button class="cat-pill" data-filter="Startup">Startup</button>
</div>

<%-- ══ LATEST ARTICLES ══════════════════════════════════════════ --%>
<section class="articles">
    <div class="sec-header">
        <h2>Latest Articles</h2>
        <a href="${pageContext.request.contextPath}/blogs" class="view-all">
            View All <i class="fa-solid fa-arrow-right"></i>
        </a>
    </div>

    <div class="blog-grid" id="blogGrid">
        <c:choose>
            <c:when test="${empty blogs}">
                <div class="empty-state">
                    <i class="fa-regular fa-newspaper"></i>
                    <h3>No articles published yet</h3>
                    <p>Check back soon — great content is on the way!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="blog" items="${blogs}">
                <div class="blog-card" data-category="${blog.category}">

                    <%-- THUMBNAIL ─────────────────────────────────────── --%>
                    <c:choose>
                        <c:when test="${not empty blog.thumbnail}">
                            <%--
                                🔥 FIX: blog.thumbnail already contains "assets/thumbnails/xxx.jpg"
                                   so src = contextPath + "/" + thumbnail = correct full URL
                            --%>
                            <div class="card-thumb">
                                <img src="${pageContext.request.contextPath}/${blog.thumbnail}"
                                     alt="${blog.title}"
                                     loading="lazy"
                                     onerror="this.parentElement.outerHTML='<div class=\'card-thumb-placeholder\'><i class=\'fa-regular fa-image\'></i></div>'">
                                <span class="cat-tag">${blog.category}</span>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="card-thumb-placeholder" style="position:relative;">
                                <i class="fa-regular fa-image" style="color:#93c5fd;"></i>
                                <span class="cat-tag">${blog.category}</span>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <%-- CARD BODY ───────────────────────────────────────── --%>
                    <div class="card-body">
                        <h3>${blog.title}</h3>
                        <p class="card-excerpt">${blog.excerpt}</p>

                        <%-- META: Author + Date + Stats ─────────────────── --%>
                        <div class="card-meta">
                            <div class="author-info">
                                <img class="author-avatar"
                                     src="${pageContext.request.contextPath}/${not empty blog.authorPhoto ? blog.authorPhoto : 'assets/images/default-user.png'}"
                                     alt="${blog.authorName}"
                                     onerror="this.src='https://i.pravatar.cc/30'">
                                <div class="author-details">
                                    <span class="author-name">${not empty blog.authorName ? blog.authorName : 'Author'}</span>
                                    <span class="post-date">
                                        <fmt:formatDate value="${blog.createdAt}" pattern="MMM dd"/>
                                    </span>
                                </div>
                            </div>

                            <div class="card-stats">
                                <%-- Like button ─ logged in: AJAX toggle; visitor: go to login --%>
                                <c:choose>
                                    <c:when test="${not empty sessionScope.userEmail}">
                                        <button class="stat like-btn"
                                                data-id="${blog.id}" data-type="blog"
                                                onclick="handleLike(this)">
                                            <i class="fa-regular fa-heart"></i>
                                            <span class="like-count">${blog.likes}</span>
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/auth/login?error=login_required"
                                           class="stat">
                                            <i class="fa-regular fa-heart"></i> ${blog.likes}
                                        </a>
                                    </c:otherwise>
                                </c:choose>

                                <span class="stat">
                                    <i class="fa-regular fa-eye"></i> ${blog.views}
                                </span>
                            </div>
                        </div>

                        <div class="card-footer">
                            <a href="${pageContext.request.contextPath}/auth/login?error=login_required"
                               class="read-more">
                                Read More <i class="fa-solid fa-arrow-right" style="font-size:11px;"></i>
                            </a>
                        </div>
                    </div>
                </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<div class="toast" id="toast"></div>
<jsp:include page="footer.jsp" />

<script>
    const CTX = '${pageContext.request.contextPath}';

    // ── Category filter ───────────────────────────────────────────
    document.querySelectorAll('.cat-pill').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.cat-pill').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            const f = btn.dataset.filter;
            document.querySelectorAll('.blog-card').forEach(card => {
                card.classList.toggle('hidden',
                    f !== 'All' && card.dataset.category !== f);
            });
        });
    });

    // ── AJAX Like toggle ──────────────────────────────────────────
    function handleLike(btn) {
        fetch(CTX + '/interact/like', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'contentId=' + btn.dataset.id + '&contentType=' + btn.dataset.type
        })
        .then(r => r.text())
        .then(res => {
            const [state, count] = res.split(':');
            const icon = btn.querySelector('i');
            btn.classList.toggle('liked', state === 'liked');
            icon.className = state === 'liked' ? 'fa-solid fa-heart' : 'fa-regular fa-heart';
            btn.querySelector('.like-count').textContent = count;
        });
    }

    function showToast(msg) {
        const t = document.getElementById('toast');
        t.textContent = msg; t.classList.add('show');
        setTimeout(() => t.classList.remove('show'), 3000);
    }
</script>
</body>
</html>
