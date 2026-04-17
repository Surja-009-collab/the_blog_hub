<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>The Blog Hub - Home</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&family=Merriweather:ital,wght@0,400;0,700;1,400&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <style>
        :root {
            --primary: #3b82f6;
            --primary-dark: #1d4ed8;
            --primary-light: #eff6ff;
            --text-dark: #0f172a;
            --text-muted: #64748b;
            --bg: #f8fafc;
            --border: #e2e8f0;
        }
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'Poppins',sans-serif; background:var(--bg); color:var(--text-dark); overflow-x:hidden; }

        /* HERO */
        .hero { display:flex; align-items:center; gap:56px; padding:68px 8% 60px; background:linear-gradient(135deg,#fff 0%,#f0f7ff 60%,#e0eeff 100%); border-bottom:1px solid var(--border); }
        .hero-content { flex:1; }
        .hero-tag { display:inline-flex; align-items:center; gap:7px; background:var(--primary-light); color:var(--primary); font-size:12px; font-weight:700; padding:6px 16px; border-radius:30px; margin-bottom:18px; }
        .hero-content h1 { font-family:'Merriweather',serif; font-size:clamp(26px,3.5vw,44px); font-weight:700; line-height:1.18; margin-bottom:16px; }
        .hero-content h1 em { color:var(--primary); font-style:normal; }
        .hero-content p { font-size:15px; color:var(--text-muted); line-height:1.75; margin-bottom:28px; max-width:420px; }
        .hero-btns { display:flex; gap:12px; flex-wrap:wrap; }
        .btn-p { display:inline-flex; align-items:center; gap:8px; background:var(--primary); color:white; padding:12px 24px; border-radius:11px; font-weight:700; font-size:14px; text-decoration:none; transition:.25s; box-shadow:0 4px 14px rgba(59,130,246,.3); }
        .btn-p:hover { background:var(--primary-dark); transform:translateY(-2px); }
        .btn-o { display:inline-flex; align-items:center; gap:7px; background:transparent; color:var(--text-dark); padding:11px 20px; border-radius:11px; font-weight:600; font-size:14px; text-decoration:none; border:2px solid var(--border); transition:.25s; }
        .btn-o:hover { border-color:var(--primary); color:var(--primary); background:var(--primary-light); }
        .hero-img { flex:1; max-width:440px; }
        .hero-img img { width:100%; border-radius:16px; box-shadow:0 16px 48px rgba(59,130,246,.13),0 4px 16px rgba(0,0,0,.06); display:block; }

        /* FILTER */
        .filter-wrap { background:white; border-bottom:1px solid var(--border); padding:14px 6%; }
        .pills { display:flex; gap:8px; flex-wrap:wrap; justify-content:center; }
        .pill { padding:7px 18px; border-radius:30px; border:1.5px solid var(--border); color:var(--text-muted); font-size:12px; font-weight:600; cursor:pointer; background:white; transition:.2s; font-family:'Poppins',sans-serif; }
        .pill:hover { border-color:var(--primary); color:var(--primary); background:var(--primary-light); }
        .pill.active { background:var(--primary); color:white; border-color:var(--primary); }

        /* SECTION */
        .articles { padding:36px 6% 80px; }
        .sec-head { display:flex; justify-content:space-between; align-items:center; margin-bottom:24px; }
        .sec-head h2 { font-size:clamp(18px,1.8vw,22px); font-weight:700; }
        .view-all { color:var(--primary); text-decoration:none; font-weight:700; font-size:13px; display:flex; align-items:center; gap:4px; transition:.2s; }
        .view-all:hover { gap:7px; }

        /* ═══════════════════════════════════════════
           GRID
           ═══════════════════════════════════════════ */
        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 28px;
        }

        /* ═══════════════════════════════════════════
           CARD — exact match to screenshot
           ═══════════════════════════════════════════ */
        .card {
            background: #ffffff;
            border-radius: 20px;
            overflow: hidden;
            border: 1px solid #f1f5f9;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06), 0 8px 28px rgba(0,0,0,0.04);
            display: flex;
            flex-direction: column;
            transition: transform .3s, box-shadow .3s;
        }
        .card.hidden { display: none !important; }
        .card:hover { transform: translateY(-5px); box-shadow: 0 14px 44px rgba(0,0,0,0.1); }

        /* ── Thumbnail — plain image, no tag overlay ── */
        .card-thumb {
            width: 100%;
            height: 220px;
            overflow: hidden;
            flex-shrink: 0;
            background: linear-gradient(135deg,#dbeafe 0%,#e0e7ff 55%,#ede9fe 100%);
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .card-thumb img {
            width: 100%; height: 100%;
            object-fit: cover; display: block;
            transition: transform .4s ease;
        }
        .card:hover .card-thumb img { transform: scale(1.04); }
        .card-thumb .no-img-icon { font-size: 48px; color: #a5b4fc; }

        /* ── Card Body ── */
        .card-body {
            padding: 22px 22px 20px;
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        /* Title — bold serif, 2 lines max */
        .card-body h3 {
            font-family: 'Merriweather', serif;
            font-size: 16px;
            font-weight: 700;
            line-height: 1.5;
            color: var(--text-dark);
            margin-bottom: 10px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        /* Excerpt — 2 lines, grey */
        .card-excerpt {
            font-size: 13px;
            color: var(--text-muted);
            line-height: 1.7;
            flex: 1;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        /* ── Thin divider ── */
        .divider {
            height: 1px;
            background: #f1f5f9;
            margin: 16px 0 14px;
        }

        /* ── Row: [avatar | name+date] ···· [❤ n  👁 n] ── */
        .meta-row {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 14px;
        }

        /* Circular avatar — strict size, no stretching */
        .av {
            width: 38px; height: 38px;
            min-width: 38px; max-width: 38px;
            border-radius: 50%;
            object-fit: cover;
            display: block;
            flex-shrink: 0;
            border: 2px solid #fff;
            box-shadow: 0 0 0 2px var(--primary);
            background: #dbeafe;
        }
        .av-init {
            width: 38px; height: 38px; min-width: 38px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            display: flex; align-items: center; justify-content: center;
            color: white; font-size: 14px; font-weight: 800;
            flex-shrink: 0;
            border: 2px solid #fff;
            box-shadow: 0 0 0 2px var(--primary);
        }

        /* Name + date stacked */
        .av-text { flex: 1; min-width: 0; }
        .av-name {
            font-size: 12px; font-weight: 700; color: var(--text-dark);
            display: block; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
        }
        .av-date { font-size: 11px; color: #94a3b8; display: block; margin-top: 1px; }

        /* Like + view — right side of same row */
        .card-stats {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-left: auto;   /* push to far right */
            flex-shrink: 0;
        }
        .stt {
            display: flex; align-items: center; gap: 4px;
            font-size: 12px; font-weight: 600; color: #94a3b8;
            background: none; border: none; cursor: pointer;
            font-family: 'Poppins', sans-serif;
            padding: 4px 6px; border-radius: 6px; transition: .2s;
        }
        .stt:hover { background: #f1f5f9; color: var(--primary); }
        .stt.liked i { color: #ef4444; }
        .stt i { font-size: 13px; }

        /* ── Read More — bottom right corner ── */
        .card-foot {
            display: flex;
            justify-content: flex-end;   /* aligns to right like screenshot */
        }
        .read-btn {
            color: var(--primary);
            font-size: 13px; font-weight: 700;
            text-decoration: none;
            display: inline-flex; align-items: center; gap: 5px;
            transition: gap .2s, color .2s;
        }
        .read-btn:hover { color: var(--primary-dark); gap: 8px; }
        .read-btn i { font-size: 11px; }

        /* EMPTY / TOAST */
        .empty { grid-column:1/-1; text-align:center; padding:70px 20px; color:var(--text-muted); }
        .empty i { font-size:48px; color:#cbd5e1; display:block; margin-bottom:12px; }
        .toast { position:fixed; bottom:26px; right:26px; background:#0f172a; color:white; padding:11px 20px; border-radius:11px; font-size:13px; z-index:9999; opacity:0; transition:.35s; pointer-events:none; }
        .toast.show { opacity:1; }

        /* RESPONSIVE */
        @media(max-width:1100px) { .grid { grid-template-columns: repeat(2,1fr); } }
        @media(max-width:960px)  { .hero { flex-direction:column; padding:48px 6%; gap:28px; text-align:center; } .hero-img { max-width:100%; } .hero-btns { justify-content:center; } }
        @media(max-width:600px)  { .hero { padding:32px 5%; } .articles { padding:20px 4% 56px; } .grid { grid-template-columns:1fr; } }
    </style>
</head>
<body>
<jsp:include page="navbar.jsp" />

<%-- HERO --%>
<section class="hero">
    <div class="hero-content">
        <div class="hero-tag">
            <i class="fa-solid fa-hand-wave"></i>
            Welcome, ${not empty sessionScope.user.fullName ? sessionScope.user.fullName : 'Author'}!
        </div>
        <h1>Your <em>Creative Space</em><br>to Read &amp; Write</h1>
        <p>Explore the latest articles, engage with the community, or share your knowledge with the world.</p>
        <div class="hero-btns">
            <a href="${pageContext.request.contextPath}/author/write-blog" class="btn-p">
                <i class="fa-solid fa-pen-to-square"></i> Write New Post
            </a>
            <a href="${pageContext.request.contextPath}/author/explore" class="btn-o">
                <i class="fa-solid fa-compass"></i> Explore All
            </a>
        </div>
    </div>
    <div class="hero-img">
        <img src="${pageContext.request.contextPath}/assets/images/visitor/home/hero.jpg"
             alt="The Blog Hub" onerror="this.parentElement.style.display='none'">
    </div>
</section>

<%-- FILTER --%>
<div class="filter-wrap">
    <div class="pills">
        <button class="pill active" data-filter="All">All</button>
        <button class="pill" data-filter="Technology">Technology</button>
        <button class="pill" data-filter="AI">AI</button>
        <button class="pill" data-filter="Design">Design</button>
        <button class="pill" data-filter="Lifestyle">Lifestyle</button>
        <button class="pill" data-filter="Business">Business</button>
        <button class="pill" data-filter="Startup">Startup</button>
        <button class="pill" data-filter="Fitness">Fitness</button>
        <button class="pill" data-filter="DevOps">DevOps</button>
    </div>
</div>

<%-- ARTICLES --%>
<section class="articles">
    <div class="sec-head">
        <h2>Latest Articles</h2>
        <a href="${pageContext.request.contextPath}/author/explore" class="view-all">
            View All <i class="fa-solid fa-arrow-right"></i>
        </a>
    </div>

    <div class="grid" id="grid">
        <c:choose>
            <c:when test="${empty blogs}">
                <div class="empty">
                    <i class="fa-regular fa-newspaper"></i>
                    <h3>No articles yet</h3>
                    <p style="margin-top:6px;">Check back soon!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach items="${blogs}" var="b">

                <%-- initials computed in JSP scope — safe, never inside onerror --%>
                <c:set var="fl" value="${not empty b.authorName ? b.authorName.substring(0,1).toUpperCase() : 'A'}"/>

                <div class="card" data-category="${b.category}">

                    <%-- THUMBNAIL --%>
                    <div class="card-thumb">
                        <c:choose>
                            <c:when test="${not empty b.thumbnail}">
                                <img src="${pageContext.request.contextPath}/${b.thumbnail}"
                                     alt="${b.title}" loading="lazy"
                                     onerror="this.style.display='none';this.parentElement.innerHTML+='<i class=\'no-img-icon fa-regular fa-image\'></i>'">
                            </c:when>
                            <c:otherwise>
                                <i class="no-img-icon fa-regular fa-image"></i>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <%-- BODY --%>
                    <div class="card-body">

                        <h3>${b.title}</h3>
                        <p class="card-excerpt">${b.excerpt}</p>

                        <div class="divider"></div>

                        <%-- Author | Like | View — all on ONE line --%>
                        <div class="meta-row">

                            <%-- circular avatar --%>
                            <c:choose>
                                <c:when test="${not empty b.authorPhoto}">
                                    <img class="av"
                                         src="${pageContext.request.contextPath}/${b.authorPhoto}"
                                         alt="${b.authorName}"
                                         onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                                    <div class="av-init" style="display:none;">${fl}</div>
                                </c:when>
                                <c:otherwise>
                                    <div class="av-init">${fl}</div>
                                </c:otherwise>
                            </c:choose>

                            <%-- name + date --%>
                            <div class="av-text">
                                <span class="av-name">${not empty b.authorName ? b.authorName : 'Author'}</span>
                                <span class="av-date">
                                    <fmt:formatDate value="${b.createdAt}" pattern="MMM dd"/>
                                </span>
                            </div>

                            <%-- like + view — right side --%>
                            <div class="card-stats">
                                <button class="stt like-btn ${b.likedByCurrentUser ? 'liked' : ''}"
                                        data-id="${b.id}" data-type="blog" onclick="doLike(this)">
                                    <i class="${b.likedByCurrentUser ? 'fa-solid' : 'fa-regular'} fa-heart"
                                       style="${b.likedByCurrentUser ? 'color:#ef4444' : ''}"></i>
                                    <span class="lc">${b.likes}</span>
                                </button>
                                <span class="stt" style="cursor:default;">
                                    <i class="fa-regular fa-eye"></i>
                                    ${b.views}
                                </span>
                            </div>
                        </div>

                        <%-- Read More — bottom right --%>
                        <div class="card-foot">
                            <a href="${pageContext.request.contextPath}/author/blog/${b.id}" class="read-btn">
                                Read More <i class="fa-solid fa-arrow-right"></i>
                            </a>
                        </div>

                    </div><%-- /card-body --%>
                </div><%-- /card --%>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<div class="toast" id="toast"></div>
<jsp:include page="footer.jsp" />

<script>
    var CTX = '${pageContext.request.contextPath}';

    document.querySelectorAll('.pill').forEach(function(btn) {
        btn.addEventListener('click', function() {
            document.querySelectorAll('.pill').forEach(function(b){ b.classList.remove('active'); });
            btn.classList.add('active');
            var f = btn.dataset.filter;
            document.querySelectorAll('.card').forEach(function(c) {
                c.classList.toggle('hidden', f !== 'All' && c.dataset.category !== f);
            });
        });
    });

    function doLike(btn) {
        fetch(CTX + '/interact/like', {
            method: 'POST',
            headers: {'Content-Type':'application/x-www-form-urlencoded'},
            body: 'contentId=' + btn.dataset.id + '&contentType=' + btn.dataset.type
        })
        .then(function(r){ return r.text(); })
        .then(function(res) {
            var p = res.split(':'), state = p[0], count = p[1];
            var icon = btn.querySelector('i'), liked = state === 'liked';
            btn.classList.toggle('liked', liked);
            icon.className   = liked ? 'fa-solid fa-heart' : 'fa-regular fa-heart';
            icon.style.color = liked ? '#ef4444' : '';
            btn.querySelector('.lc').textContent = count;
        });
    }

    function showToast(m) {
        var t = document.getElementById('toast');
        t.textContent = m; t.classList.add('show');
        setTimeout(function(){ t.classList.remove('show'); }, 3000);
    }
</script>
</body>
</html>
