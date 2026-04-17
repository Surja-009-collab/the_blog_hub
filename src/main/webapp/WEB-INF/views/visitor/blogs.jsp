<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Blogs - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&family=Merriweather:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <style>
        :root { --primary:#3b82f6; --primary-dark:#2563eb; --text-dark:#111827; --text-muted:#6b7280; --bg:#f9fafb; }
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'Poppins',sans-serif; background:var(--bg); color:var(--text-dark); }

        /* ── PAGE HEADER ──────────────────────────────────── */
        .page-header { padding:56px 8% 30px; text-align:center; background:white; border-bottom:1px solid #f3f4f6; }
        .page-header h1 { font-size:clamp(26px,3.5vw,38px); font-weight:700; margin-bottom:10px; }
        .page-header p  { color:var(--text-muted); font-size:15px; max-width:500px; margin:0 auto; }

        /* ── CONTROLS ─────────────────────────────────────── */
        .controls { display:flex; justify-content:space-between; align-items:center; padding:24px 8%; gap:16px; flex-wrap:wrap; background:white; border-bottom:1px solid #f3f4f6; }
        .search-wrap { position:relative; flex:1; max-width:360px; }
        .search-wrap i { position:absolute; left:14px; top:50%; transform:translateY(-50%); color:#9ca3af; font-size:14px; }
        .search-input {
            width:100%; padding:11px 16px 11px 40px;
            border:1.5px solid #e5e7eb; border-radius:10px;
            font-size:14px; outline:none; transition:0.2s;
            font-family:'Poppins',sans-serif; background:var(--bg);
        }
        .search-input:focus { border-color:var(--primary); background:white; }
        .cat-select {
            padding:11px 16px; border:1.5px solid #e5e7eb; border-radius:10px;
            font-size:14px; font-family:'Poppins',sans-serif; outline:none;
            background:var(--bg); color:var(--text-dark); cursor:pointer; transition:0.2s;
        }
        .cat-select:focus { border-color:var(--primary); }

        /* ── GRID ─────────────────────────────────────────── */
        .blogs-section { padding:36px 8% 80px; }
        .blogs-grid {
            display:grid;
            grid-template-columns:repeat(auto-fill, minmax(300px,1fr));
            gap:28px;
        }

        /* ── BLOG CARD ────────────────────────────────────── */
        .blog-card {
            background:white; border-radius:18px; overflow:hidden;
            box-shadow:0 1px 4px rgba(0,0,0,0.06), 0 6px 20px rgba(0,0,0,0.04);
            transition:0.3s; border:1px solid #f3f4f6;
            display:flex; flex-direction:column;
        }
        .blog-card:hover { transform:translateY(-6px); box-shadow:0 12px 36px rgba(0,0,0,0.1); }
        .blog-card.hidden { display:none !important; }

        /* Thumbnail */
        .card-thumb { position:relative; width:100%; height:200px; overflow:hidden; flex-shrink:0; }
        .card-thumb img {
            width:100%; height:100%; object-fit:cover;
            display:block; transition:transform 0.4s;
        }
        .blog-card:hover .card-thumb img { transform:scale(1.05); }
        .card-thumb-ph {
            width:100%; height:200px; flex-shrink:0;
            background:linear-gradient(135deg,#dbeafe,#ede9fe);
            display:flex; align-items:center; justify-content:center;
            font-size:48px; color:#93c5fd;
        }
        .cat-tag {
            position:absolute; top:12px; left:12px;
            background:rgba(255,255,255,0.95); color:var(--primary);
            font-size:11px; font-weight:700; padding:4px 12px;
            border-radius:20px; text-transform:uppercase;
        }

        /* Body */
        .card-body { padding:20px 22px 22px; flex:1; display:flex; flex-direction:column; }
        .card-body h3 {
            font-family:'Merriweather',serif; font-size:18px; font-weight:700;
            line-height:1.45; margin-bottom:10px;
            display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden;
        }
        .card-excerpt {
            font-size:13px; color:var(--text-muted); line-height:1.65;
            flex:1; margin-bottom:16px;
            display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden;
        }

        /* Meta row */
        .card-meta { display:flex; justify-content:space-between; align-items:center; padding-top:14px; border-top:1px solid #f3f4f6; margin-top:auto; }
        .author-wrap { display:flex; align-items:center; gap:8px; }
        .author-wrap img { width:30px; height:30px; border-radius:50%; object-fit:cover; border:2px solid #e5e7eb; }
        .author-name { font-size:12px; font-weight:600; }
        .author-date { font-size:11px; color:#9ca3af; }
        .meta-stats {
    display:flex;
    gap:12px;
    align-items:center;
}

.stat {
     display:flex;
    align-items:center;
    gap:5px;
    font-size:12px;
    height:24px;
}

button.stat {
    padding:0;
    margin:0;
    line-height:1;
}
        .stat:hover { color:var(--primary); }
        .stat.liked i { color:#ef4444; }

        .read-more {
            display:flex; justify-content:flex-end; margin-top:12px;
        }
        .read-more a {
            color:var(--primary); font-weight:600; font-size:13px; text-decoration:none;
            display:flex; align-items:center; gap:4px; transition:0.2s;
        }
        .read-more a:hover { gap:7px; }

        /* Empty state */
        .empty { grid-column:1/-1; text-align:center; padding:80px 20px; color:var(--text-muted); }
        .empty i { font-size:56px; color:#d1d5db; display:block; margin-bottom:16px; }

        /* Toast */
        .toast { position:fixed; bottom:28px; right:28px; background:#1e293b; color:white; padding:12px 22px; border-radius:10px; font-size:14px; z-index:9999; opacity:0; transition:0.35s; pointer-events:none; }
        .toast.show { opacity:1; }

        /* Responsive */
        @media(max-width:900px) {
            .page-header, .blogs-section { padding-left:5%; padding-right:5%; }
            .controls { padding:18px 5%; }
            .blogs-grid { grid-template-columns:repeat(auto-fill,minmax(260px,1fr)); gap:20px; }
        }
        @media(max-width:600px) {
            .page-header { padding:36px 5% 20px; }
            .blogs-section { padding:20px 4% 50px; }
            .blogs-grid { grid-template-columns:1fr; }
            .controls { flex-direction:column; align-items:stretch; }
            .search-wrap { max-width:100%; }
        }
    </style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<%-- ══ PAGE HEADER ══════════════════════════════════════════════ --%>
<section class="page-header">
    <h1>All Blog Articles</h1>
    <p>Explore insights across technology, lifestyle, startup and more.</p>
</section>

<%-- ══ SEARCH + FILTER ═════════════════════════════════════════ --%>
<div class="controls">
    <div class="search-wrap">
        
        <input type="text" id="searchInput" class="search-input"
               placeholder="Search articles..." oninput="applyFilters()">
    </div>
    <select id="catSelect" class="cat-select" onchange="applyFilters()">
        <option value="All" ${selectedCategory == 'All' || empty selectedCategory ? 'selected' : ''}>All Categories</option>
        <option value="Technology"   ${selectedCategory == 'Technology'   ? 'selected' : ''}>Technology</option>
        <option value="AI"           ${selectedCategory == 'AI'           ? 'selected' : ''}>AI / ML</option>
        <option value="Design"       ${selectedCategory == 'Design'       ? 'selected' : ''}>Design</option>
        <option value="Lifestyle"    ${selectedCategory == 'Lifestyle'    ? 'selected' : ''}>Lifestyle</option>
        <option value="Startup"      ${selectedCategory == 'Startup'      ? 'selected' : ''}>Startup</option>
        <option value="Business"     ${selectedCategory == 'Business'     ? 'selected' : ''}>Business</option>
        <option value="Travel"       ${selectedCategory == 'Travel'       ? 'selected' : ''}>Travel</option>
        <option value="Fitness"      ${selectedCategory == 'Fitness'      ? 'selected' : ''}>Fitness</option>
        <option value="DevOps"       ${selectedCategory == 'DevOps'       ? 'selected' : ''}>DevOps</option>
    </select>
</div>

<%-- ══ BLOGS GRID ══════════════════════════════════════════════ --%>
<section class="blogs-section">
    <div class="blogs-grid" id="blogsGrid">
        <c:choose>
            <c:when test="${empty blogs}">
                <div class="empty">
                    <i class="fa-regular fa-newspaper"></i>
                    <h3>No blogs published yet</h3>
                    <p style="margin-top:8px;">Check back soon — great content is on the way!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="blog" items="${blogs}">
                <div class="blog-card"
                     data-category="${blog.category}"
                     data-title="${blog.title}">

                    <%-- THUMBNAIL --%>
                    <c:choose>
                        <c:when test="${not empty blog.thumbnail}">
                            <div class="card-thumb">
                                <img src="${pageContext.request.contextPath}/${blog.thumbnail}"
                                     alt="${blog.title}" loading="lazy"
                                     onerror="this.parentElement.outerHTML='<div class=\'card-thumb-ph\'><i class=\'fa-regular fa-image\'></i></div>'">
                                <span class="cat-tag">${blog.category}</span>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="card-thumb-ph" style="position:relative;">
                                <i class="fa-regular fa-image"></i>
                                <span class="cat-tag" style="position:absolute;top:12px;left:12px;">${blog.category}</span>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <%-- BODY --%>
                    <div class="card-body">
                        <h3>${blog.title}</h3>
                        <p class="card-excerpt">${blog.excerpt}</p>

                        <div class="card-meta">
                            <div class="author-wrap">
                                <img src="${pageContext.request.contextPath}/${not empty blog.authorPhoto ? blog.authorPhoto : 'assets/images/default-user.png'}"
                                     alt="" onerror="this.src='https://i.pravatar.cc/30'">
                                <div>
                                    <div class="author-name">${not empty blog.authorName ? blog.authorName : 'Author'}</div>
                                    <div class="author-date"><fmt:formatDate value="${blog.createdAt}" pattern="MMM dd"/></div>
                                </div>
                            </div>
                            <div class="meta-stats">
                                <c:choose>
                                    <c:when test="${not empty sessionScope.userEmail}">
                                        <button class="stat like-btn" data-id="${blog.id}" data-type="blog" onclick="handleLike(this)">
                                            <i class="fa-regular fa-heart"></i>
                                            <span class="like-count">${blog.likes}</span>
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/auth/login?error=login_required" class="stat">
                                            <i class="fa-regular fa-heart"></i> ${blog.likes}
                                        </a>
                                    </c:otherwise>
                                </c:choose>
                                <span class="stat"><i class="fa-regular fa-eye"></i> ${blog.views}</span>
                            </div>
                        </div>

                        <div class="read-more">
                            <a href="${pageContext.request.contextPath}/auth/login?error=login_required">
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

    function applyFilters() {
        const search = document.getElementById('searchInput').value.toLowerCase();
        const cat    = document.getElementById('catSelect').value;
        document.querySelectorAll('.blog-card').forEach(card => {
            const titleMatch = card.dataset.title.toLowerCase().includes(search);
            const catMatch   = cat === 'All' || card.dataset.category === cat;
            card.classList.toggle('hidden', !(titleMatch && catMatch));
        });
    }

    function handleLike(btn) {
        fetch(CTX + '/interact/like', {
            method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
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
