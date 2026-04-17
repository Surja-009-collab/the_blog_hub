<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Podcasts — The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700;800&family=Lora:ital,wght@0,400;0,600;0,700;1,400&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <style>
 :root {
    --bg:      #f5f4f0;
    --surface: #ffffff;
    --ink:     #111110;
    --ink2:    #4a4a46;
    --ink3:    #8a8a84;
    --rule:    #e8e6e0;
    --accent:  #4f46e5;
    --accent2: #7c3aed;
    --accent-h:#4338ca;
    --tag-bg:  #eef2ff;
    --tag-txt: #3730a3;
    --red:     #ef4444;
    --radius:  14px;
    --shadow:  0 2px 16px rgba(0,0,0,0.07);
    --shadow-h:0 8px 32px rgba(0,0,0,0.12);
}
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'Sora',sans-serif; background:var(--bg); color:var(--ink); overflow-x:hidden; }

        /* ── HERO ── */
.hero {
    background: var(--surface);
    border-bottom: 1px solid var(--rule);
    padding: 72px 7% 60px;
    position: relative; overflow: hidden;
}
.hero::before {
    content:''; position:absolute; inset:0;
    background: radial-gradient(ellipse 60% 80% at 80% 50%, rgba(79,70,229,0.06) 0%, transparent 70%);
    pointer-events:none;
}
.hero-eyebrow {
    display:inline-flex; align-items:center; gap:8px;
    background:var(--tag-bg); border:1px solid #c7d2fe;
    color:var(--accent); padding:6px 18px; border-radius:30px;
    font-size:12px; font-weight:600; letter-spacing:1.5px; text-transform:uppercase;
    margin-bottom:24px;
}
.hero-inner { 
    position:relative; z-index:1; 
    display:flex; align-items:center; justify-content:space-between; 
    gap:40px; flex-wrap:wrap; 
}
.hero-text { flex:1; }
 .hero h1 {
    font-family:'Lora',serif; font-size:clamp(28px,4vw,48px); font-weight:700;
    line-height:1.15; margin-bottom:14px; color:var(--ink);
}
.hero h1 span { color:var(--accent); }
.hero p.hero-sub { color:var(--ink2); font-size:15px; line-height:1.7; max-width:400px; margin:0; }
.hero-stats { 
    display:flex; gap:36px; flex-wrap:wrap; flex-shrink:0;
    background:transparent; border:none; padding:0;
}
.hero-stat { text-align:center; }
.hero-stat-num { 
    font-size:32px; font-weight:700; color:var(--accent); line-height:1;
    font-family:'Lora',serif;
}
.hero-stat-label { font-size:11px; color:var(--ink3); margin-top:4px; letter-spacing:1px; text-transform:uppercase; }

        /* ── FILTER ── */
        .filter-section { padding:0 7% 28px; display:flex; gap:10px; flex-wrap:wrap; }
        .filter-btn {
    padding:8px 20px; border-radius:30px;
    border:1.5px solid var(--rule); background:transparent;
    color:var(--ink2); font-size:13px; font-weight:500;
    cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif;
}
.filter-btn:hover, .filter-btn.active {
    background:var(--accent); color:#ffffff; border-color:var(--accent);
}
        /* ── GRID ── */
        .podcasts-section { padding:0 7% 100px; }
        .section-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:28px; }
        .section-title { font-family:'Lora',serif; font-size:22px; font-weight:600; color:var(--ink); }
.podcast-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:22px; align-items:start; }

        /* ── CARD ── */
        .podcast-card {
    background:var(--surface); border:1px solid var(--rule);
    border-radius:var(--radius); overflow:hidden;
    transition:transform 0.35s,box-shadow 0.35s,border-color 0.35s;
    position:relative; display:flex; flex-direction:column;
}
.podcast-card:hover { transform:translateY(-4px); box-shadow:var(--shadow-h); border-color:#c7d2fe; }
.card-body { background:var(--surface); padding:18px 20px 14px; flex:1; display:flex; flex-direction:column; }
.card-footer { background:var(--surface); padding:0 20px 18px; display:flex; align-items:center; gap:8px; }

        /* Cover */
        .card-cover { position:relative; height:195px; overflow:hidden; }
        .card-cover img { width:100%; height:100%; object-fit:cover; transition:transform 0.5s; }
        .podcast-card:hover .card-cover img { transform:scale(1.04); }
        .cover-placeholder {
    width:100%; height:100%;
    background:linear-gradient(135deg,#eef2ff,#e0e7ff);
    display:flex; align-items:center; justify-content:center;
}
.cover-placeholder i { font-size:52px; color:#a5b4fc; }
        .cover-overlay {
            position:absolute; inset:0;
            background:linear-gradient(to top,rgba(11,15,26,0.75) 0%,transparent 55%);
        }
        .cover-category {
            position:absolute; top:12px; left:12px;
            background:rgba(99,102,241,0.92); color:#ffffff;
            padding:4px 12px; border-radius:20px; font-size:11px; font-weight:700;
            letter-spacing:0.5px;
        }
        .lock-badge {
            position:absolute; bottom:12px; left:12px;
            background:rgba(0,0,0,0.75); color:#fbbf24;
            padding:5px 12px; border-radius:20px; font-size:11px;
            display:flex; align-items:center; gap:5px; font-weight:600;
        }
        .views-badge {
            position:absolute; bottom:12px; right:12px;
            background:rgba(0,0,0,0.65); color:#e2e8f0;
            padding:4px 10px; border-radius:12px; font-size:11px;
            display:flex; align-items:center; gap:5px;
        }

        /* Card Body */
        /* .card-body {
            /* FIX: force dark background on card body explicitly */
            background: #111827;
            padding:18px 20px 14px;
        } */
        .card-title { font-family:'Lora',serif; font-size:17px; font-weight:700; color:var(--ink); line-height:1.45; margin-bottom:8px; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; }
.card-desc { font-size:13px; color:var(--ink2); line-height:1.65; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; margin-bottom:14px; }
.card-meta { display:flex; align-items:center; gap:12px; font-size:12px; color:var(--ink3); padding-top:12px; border-top:1px solid var(--rule); flex-wrap:wrap; }
        .card-author { display:flex; align-items:center; gap:8px; margin-right:auto; }
        .author-avatar {
            width:28px; height:28px; border-radius:50%;
            background:linear-gradient(135deg,var(--accent),var(--accent2));
            display:flex; align-items:center; justify-content:center;
            font-size:11px; font-weight:700; color:#ffffff;
            flex-shrink:0; overflow:hidden;
        }
        img.author-avatar {
            display:block;
            background: none;
        }
        .author-name { font-size:13px; font-weight:600; color:var(--ink); }
.card-meta-date { display:flex; align-items:center; gap:5px; color:var(--ink3); font-size:12px; }

        /* Card Footer */
        /* .card-footer {
            /* FIX: force dark footer background */
            background: #111827;
            padding:0 20px 18px; display:flex; align-items:center; gap:8px;
        } */
        /* Card Footer */
        .btn-login-listen {
            flex:1; padding:10px 16px; border-radius:11px;
            background:linear-gradient(135deg,#94a3b8,#64748b);
            color:#ffffff; border:none; font-size:13px; font-weight:600;
            cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif;
            text-align:center; display:inline-flex; align-items:center; justify-content:center; gap:6px;
        }
        .btn-login-listen:hover { opacity:0.9; transform:translateY(-1px); }
        .btn-icon {
            width:38px; height:38px; border-radius:10px;
            border:1.5px solid var(--rule); background:white;
            color:var(--ink3); cursor:pointer; transition:0.2s;
            display:flex; align-items:center; justify-content:center;
            font-size:14px; flex-shrink:0;
        }
        .btn-icon:hover { background:var(--rule); color:var(--ink); }
    display:flex; align-items:center; justify-content:center; font-size:14px;
    text-decoration:none;
}
.btn-icon:hover { background:#f1f5f9; color:var(--ink); }
        /* ── LOGIN TOAST ── */
        .login-toast {
            position:fixed; bottom:28px; left:50%; transform:translateX(-50%) translateY(20px);
            background:#1a2235; border:1px solid rgba(99,102,241,0.4);
            color:#f1f5f9; padding:14px 28px; border-radius:14px;
            font-size:13px; z-index:9997; opacity:0; transition:0.35s; pointer-events:none;
            display:flex; align-items:center; gap:10px; white-space:nowrap;
        }
        .login-toast.show { opacity:1; transform:translateX(-50%) translateY(0); pointer-events:auto; }
        .login-toast a { color:#a5b4fc; font-weight:700; text-decoration:none; margin-left:4px; }
        .login-toast a:hover { text-decoration:underline; }

        /* ── EMPTY STATE ── */
        .empty-state { grid-column:1/-1; text-align:center; padding:80px 20px; }
        .empty-icon {
            width:80px; height:80px; border-radius:50%;
            background:rgba(99,102,241,0.1);
            display:flex; align-items:center; justify-content:center;
            margin:0 auto 20px; font-size:32px;
        }
        .empty-state h3 { font-size:20px; margin-bottom:8px; color:#f1f5f9; }
        .empty-state p { color:#94a3b8; font-size:14px; }

        @media(max-width:900px) { .podcast-grid { grid-template-columns:repeat(2,1fr); } }
@media(max-width:600px) { .podcast-grid { grid-template-columns:1fr; } }
@media(max-width:700px) { .hero { padding:60px 5% 44px; } .hero-stats { gap:24px; padding:12px 18px; } }
    </style>
</head>
<body>
<jsp:include page="navbar.jsp" />

<!-- HERO -->
<!-- HERO -->
<section class="hero">
    <div class="hero-inner">
        <div class="hero-text">
            <div class="hero-eyebrow"><i class="fa-solid fa-podcast"></i> Audio Insights</div>
            <h1>Conversations That<br><span>Shape the Future</span></h1>
            <p class="hero-sub">Expert discussions on AI, startups, technology, and innovation — curated and approved by our editorial team.</p>
        </div>
        <div class="hero-stats">
            <div class="hero-stat">
                <div class="hero-stat-num">${fn:length(podcasts)}</div>
                <div class="hero-stat-label">Episodes</div>
            </div>
            <div class="hero-stat">
                <div class="hero-stat-num">Free</div>
                <div class="hero-stat-label">Always</div>
            </div>
            <div class="hero-stat">
                <div class="hero-stat-num">HD</div>
                <div class="hero-stat-label">Audio</div>
            </div>
        </div>
    </div>
</section>

<!-- FILTER -->
<div class="filter-section">
    <button class="filter-btn active" onclick="filterCards('all',this)">All Episodes</button>
    <button class="filter-btn" onclick="filterCards('AI',this)">🤖 AI</button>
    <button class="filter-btn" onclick="filterCards('Technology',this)">💻 Technology</button>
    <button class="filter-btn" onclick="filterCards('Startup',this)">🚀 Startup</button>
    <button class="filter-btn" onclick="filterCards('Business',this)">💼 Business</button>
    <button class="filter-btn" onclick="filterCards('Science',this)">🔬 Science</button>
    <button class="filter-btn" onclick="filterCards('Education',this)">🎓 Education</button>
</div>

<!-- GRID -->
<section class="podcasts-section">
    <div class="section-header">
        <h2 class="section-title">Latest Episodes</h2>
    </div>
    <div class="podcast-grid" id="podcastGrid">
        <c:choose>
            <c:when test="${empty podcasts}">
                <div class="empty-state">
                    <div class="empty-icon">🎙️</div>
                    <h3>No episodes yet</h3>
                    <p>Our hosts are recording — check back soon!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="pod" items="${podcasts}">
                    <div class="podcast-card" data-category="${pod.category}">
                        <%-- Cover --%>
                        <div class="card-cover">
                            <c:choose>
                                <c:when test="${not empty pod.coverImage}">
                                    <img src="${pageContext.request.contextPath}/${pod.coverImage}" alt="${pod.title}"
                                         onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
                                    <div class="cover-placeholder" style="display:none;position:absolute;inset:0;"><i class="fa-solid fa-podcast"></i></div>
                                </c:when>
                                <c:otherwise>
                                    <div class="cover-placeholder"><i class="fa-solid fa-podcast"></i></div>
                                </c:otherwise>
                            </c:choose>
                            <div class="cover-overlay"></div>
                            <c:if test="${not empty pod.category}">
                                <span class="cover-category">${pod.category}</span>
                            </c:if>
                            <span class="lock-badge"><i class="fa-solid fa-lock"></i> Login to Listen</span>
                            <span class="views-badge"><i class="fa-solid fa-headphones"></i> ${pod.views}</span>
                        </div>

                        <div class="card-body">
                            <div class="card-title">${pod.title}</div>
                            <div class="card-desc">${pod.description}</div>
                            <div class="card-meta">
                                <div class="card-author">
                                    <c:choose>
                                        <c:when test="${not empty pod.authorProfilePhoto}">
                                            <img src="${pageContext.request.contextPath}/${pod.authorProfilePhoto}"
                                                 alt="${pod.authorName}"
                                                 class="author-avatar"
                                                 style="object-fit:cover;"
                                                 onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
                                            <div class="author-avatar" style="display:none;">
                                                <c:choose>
                                                    <c:when test="${not empty pod.authorName}">${fn:substring(pod.authorName,0,1)}</c:when>
                                                    <c:otherwise>A</c:otherwise>
                                                </c:choose>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="author-avatar">
                                                <c:choose>
                                                    <c:when test="${not empty pod.authorName}">${fn:substring(pod.authorName,0,1)}</c:when>
                                                    <c:otherwise>A</c:otherwise>
                                                </c:choose>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                    <span class="author-name">
                                        <c:choose>
                                            <c:when test="${not empty pod.authorName}">${pod.authorName}</c:when>
                                            <c:otherwise>Author</c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                                <div class="card-meta-date">
                                    <i class="fa-regular fa-calendar"></i>
                                    <fmt:formatDate value="${pod.createdAt}" pattern="MMM dd, yyyy"/>
                                </div>
                            </div>
                        </div>

                        <div class="card-footer">
                            <button class="btn-login-listen"
                                onclick="window.location.href='${pageContext.request.contextPath}/auth/login?error=login_required'">
                                <i class="fa-solid fa-lock"></i>
                                <c:choose>
                                    <c:when test="${pod.mediaType == 'video'}">Login to Watch</c:when>
                                    <c:otherwise>Login to Listen</c:otherwise>
                                </c:choose>
                            </button>
                            <button class="btn-icon" title="Login to like"
                                onclick="window.location.href='${pageContext.request.contextPath}/auth/login?error=login_required'">
                                <i class="fa-regular fa-heart"></i>
                            </button>
                            <button class="btn-icon" title="Login to share"
                                onclick="window.location.href='${pageContext.request.contextPath}/auth/login?error=login_required'">
                                <i class="fa-solid fa-share-nodes"></i>
                            </button>
                        </div>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<div class="login-toast" id="loginToast">
    <i class="fa-solid fa-lock"></i>
    Please <a href="${pageContext.request.contextPath}/auth/login">login</a> to access this feature.
</div>

<jsp:include page="footer.jsp" />

<script>
    function filterCards(cat, btn) {
        document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        document.querySelectorAll('.podcast-card').forEach(card => {
            const c = card.dataset.category || '';
            card.style.display = (cat === 'all' || c === cat) ? '' : 'none';
        });
    }
</script>
</body>
</html>
