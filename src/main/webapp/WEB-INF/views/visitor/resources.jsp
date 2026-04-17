<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Resources — The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700;800&family=Lora:ital,wght@0,400;0,600;0,700;1,400&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <style>
        :root {
            --bg: #f8fafc;
            --bg2: #ffffff;
            --accent: #6366f1;
            --accent2: #8b5cf6;
            --text: #0f172a;
            --muted: #64748b;
            --border: #e2e8f0;
            --shadow: 0 4px 24px rgba(0,0,0,0.06);
        }
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'Sora',sans-serif; background:var(--bg); color:var(--text); }

        /* HERO */
        .hero {
            padding: 100px 7% 70px;
            text-align: center;
            background: linear-gradient(135deg, #f0f4ff 0%, #faf5ff 50%, #f0fdf4 100%);
            position: relative; overflow: hidden;
        }
        .hero::before {
            content:'';
            position:absolute; top:-50%; left:-20%;
            width:80%; height:80%;
            background:radial-gradient(ellipse, rgba(99,102,241,0.08) 0%, transparent 70%);
            pointer-events:none;
        }
        .hero-badge {
            display:inline-flex; align-items:center; gap:7px;
            background:#eef2ff; border:1px solid #c7d2fe; color:#4f46e5;
            padding:6px 16px; border-radius:30px;
            font-size:12px; font-weight:600; letter-spacing:1px; text-transform:uppercase;
            margin-bottom:24px;
        }
        .hero h1 {
            font-family:'Lora',serif;
            font-size: clamp(32px, 4.5vw, 56px);
            font-weight:700; line-height:1.2; color:#0f172a; margin-bottom:18px;
        }
        .hero p { color:var(--muted); font-size:16px; max-width:560px; margin:0 auto 36px; line-height:1.75; }

        /* Filter bar */
        .filter-bar {
            padding:0 7% 28px;
            display:flex; gap:10px; flex-wrap:wrap;
        }
        .filter-pill {
            padding:7px 18px; border-radius:30px;
            border:1.5px solid var(--border); background:white;
            color:var(--muted); font-size:13px; font-weight:500;
            cursor:pointer; transition:0.2s;
            display:inline-flex; align-items:center; gap:6px;
        }
        .filter-pill:hover, .filter-pill.active {
            background:var(--accent); color:white; border-color:var(--accent);
        }

        /* Grid */
        .resources-section { padding: 0 7% 90px; }
        .resource-grid {
            display:grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap:22px;
        }

        /* Card */
        .resource-card {
            background:var(--bg2); border-radius:20px;
            border:1px solid var(--border);
            box-shadow:var(--shadow);
            overflow:hidden;
            transition:transform 0.3s ease, box-shadow 0.3s ease, border-color 0.3s ease;
            display:flex; flex-direction:column;
        }
        .resource-card:hover {
            transform:translateY(-5px);
            box-shadow:0 12px 40px rgba(99,102,241,0.12);
            border-color:rgba(99,102,241,0.3);
        }

        /* Cover */
        .card-cover {
            height:180px; position:relative; overflow:hidden;
            background:linear-gradient(135deg, #eef2ff, #f5f3ff);
        }
        .card-cover img { width:100%; height:100%; object-fit:cover; }
        .cover-placeholder {
            width:100%; height:100%;
            display:flex; align-items:center; justify-content:center;
        }
        .type-icon-big { font-size:52px; }
        .card-cover .type-badge {
            position:absolute; top:12px; left:12px;
            background:rgba(99,102,241,0.9); color:white;
            padding:4px 12px; border-radius:20px;
            font-size:11px; font-weight:700;
        }
        .card-cover .vis-badge {
            position:absolute; top:12px; right:12px;
            background:rgba(255,255,255,0.9); color:var(--muted);
            padding:4px 10px; border-radius:20px;
            font-size:11px; font-weight:600;
        }

        /* Body */
        .card-body { padding:20px 22px 16px; flex:1; }
        .card-title {
            font-family:'Lora',serif;
            font-size:17px; font-weight:600; color:#0f172a;
            margin-bottom:10px; line-height:1.4;
            display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden;
        }
        /* ★ DESCRIPTION visible to all users ★ */
        .card-desc {
            font-size:13px; color:var(--muted); line-height:1.65; margin-bottom:14px;
            display:-webkit-box; -webkit-line-clamp:3; -webkit-box-orient:vertical; overflow:hidden;
        }
        .card-meta {
            display:flex; gap:14px; font-size:12px; color:#94a3b8;
            padding-top:12px; border-top:1px solid var(--border);
        }
        .meta-item { display:flex; align-items:center; gap:5px; }

        /* Footer */
        .card-footer { padding:14px 22px 18px; display:flex; gap:8px; align-items:center; }
        .btn-download {
            flex:1; padding:10px 16px; border-radius:11px;
            background:linear-gradient(135deg,var(--accent),var(--accent2));
            color:white; border:none; font-size:13px; font-weight:600;
            cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif;
            text-decoration:none; text-align:center;
            display:inline-flex; align-items:center; justify-content:center; gap:6px;
        }
        .btn-download:hover { opacity:0.9; transform:translateY(-1px); }
        .btn-download.locked { background:linear-gradient(135deg,#94a3b8,#64748b); }
        .btn-icon-sm {
            width:38px; height:38px; border-radius:10px;
            border:1.5px solid var(--border); background:white;
            color:var(--muted); cursor:pointer; transition:0.2s;
            display:flex; align-items:center; justify-content:center;
            font-size:14px;
        }
        .btn-icon-sm:hover { background:var(--border); color:var(--text); }
        .btn-icon-sm.liked i { color:#ef4444; }

        /* Toast */
        .toast {
            position:fixed; bottom:26px; right:26px;
            background:#0f172a; color:white; padding:12px 22px;
            border-radius:12px; font-size:13px; z-index:9998;
            opacity:0; transform:translateY(8px); transition:0.3s; pointer-events:none;
        }
        .toast.show { opacity:1; transform:translateY(0); }

        /* Empty */
        .empty-state { text-align:center; padding:80px 20px; color:var(--muted); }
        .empty-state i { font-size:52px; margin-bottom:18px; display:block; color:#cbd5e1; }

        @media(max-width:680px) {
            .resource-grid { grid-template-columns:1fr; }
            .hero { padding:70px 5% 50px; }
        }
    </style>
</head>
<body>
<jsp:include page="navbar.jsp" />

<!-- HERO -->
<section class="hero">
    <div class="hero-badge"><i class="fa-solid fa-books"></i> Learning Hub</div>
    <h1>Resources to Fuel<br>Your Growth</h1>
    <p>Curated PDFs, docs, courses, and links — handpicked by our expert authors for learners and professionals.</p>
</section>

<!-- FILTER BAR -->
<div class="filter-bar">
    <button class="filter-pill active" onclick="filterRes('all',this)">📚 All</button>
    <button class="filter-pill" onclick="filterRes('PDF',this)">📄 PDF</button>
    <button class="filter-pill" onclick="filterRes('DOC',this)">📝 DOC</button>
    <button class="filter-pill" onclick="filterRes('Ebook',this)">📖 Ebook</button>
    <button class="filter-pill" onclick="filterRes('Course',this)">🎓 Course</button>
    <button class="filter-pill" onclick="filterRes('Link',this)">🔗 Link</button>
    <button class="filter-pill" onclick="filterRes('Tool',this)">🛠️ Tool</button>
</div>

<!-- GRID -->
<section class="resources-section">
    <div class="resource-grid" id="resourceGrid">
        <c:choose>
            <c:when test="${empty resources}">
                <div class="empty-state" style="grid-column:1/-1;">
                    <i class="fa-solid fa-folder-open"></i>
                    <h3>No resources yet</h3>
                    <p>Our authors are adding content — check back soon!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="res" items="${resources}">
                    <div class="resource-card" data-type="${res.type}">
                        <%-- Cover --%>
                        <div class="card-cover">
                            <c:choose>
                                <c:when test="${not empty res.coverImage}">
                                    <img src="${pageContext.request.contextPath}/${res.coverImage}" alt="${res.title}"
                                         onerror="this.parentElement.innerHTML=getPlaceholder('${res.type}')">
                                </c:when>
                                <c:otherwise>
                                    <div class="cover-placeholder">
                                        <span class="type-icon-big">
                                            <c:choose>
                                                <c:when test="${res.type eq 'PDF'}">📄</c:when>
                                                <c:when test="${res.type eq 'DOC'}">📝</c:when>
                                                <c:when test="${res.type eq 'Ebook'}">📖</c:when>
                                                <c:when test="${res.type eq 'Course'}">🎓</c:when>
                                                <c:when test="${res.type eq 'Tool'}">🛠️</c:when>
                                                <c:otherwise>🔗</c:otherwise>
                                            </c:choose>
                                        </span>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                            <span class="type-badge">${res.type}</span>
                            <c:if test="${not empty res.visibility}">
                                <span class="vis-badge">
                                    <c:choose>
                                        <c:when test="${res.visibility eq 'public'}">🌍 Public</c:when>
                                        <c:otherwise>🔒 Private</c:otherwise>
                                    </c:choose>
                                </span>
                            </c:if>
                        </div>

                        <%-- Body --%>
                        <div class="card-body">
                            <div class="card-title">${res.title}</div>
                            <%-- Description visible to ALL (visitors and logged-in users) --%>
                            <div class="card-desc">${res.description}</div>
                            <div class="card-meta">
                                <div class="meta-item">
                                    <i class="fa-regular fa-calendar"></i>
                                    <fmt:formatDate value="${res.createdAt}" pattern="MMM dd, yyyy"/>
                                </div>
                                <div class="meta-item">
                                    <i class="fa-solid fa-download"></i>
                                    ${res.downloads} downloads
                                </div>
                            </div>
                        </div>

                        <%-- Footer: Download + Like + Share --%>
                        <%-- Footer: Download + Like + Share --%>
<div class="card-footer">
    <c:choose>
        <c:when test="${not empty sessionScope.userEmail}">
            <%-- Logged in: full access --%>
            <a href="${pageContext.request.contextPath}/resource/download/${res.id}"
               class="btn-download">
                <i class="fa-solid fa-download"></i> Download
            </a>
            <button class="btn-icon-sm like-btn" data-id="${res.id}" data-type="resource"
                    title="Like" onclick="handleLike(this)">
                <i class="fa-regular fa-heart"></i>
            </button>
            <button class="btn-icon-sm" title="Share"
                    onclick="shareResource('${res.title}', '${pageContext.request.contextPath}/resource/${res.id}')">
                <i class="fa-solid fa-share-nodes"></i>
            </button>
        </c:when>
        <c:otherwise>
            <%-- Visitor: all actions require login --%>
            <a href="${pageContext.request.contextPath}/auth/login?error=login_required&next=/resource/${res.id}"
               class="btn-download locked">
                <i class="fa-solid fa-lock"></i> Login to Download
            </a>
            <a href="${pageContext.request.contextPath}/auth/login?error=login_required&next=/resource/${res.id}"
               class="btn-icon-sm" title="Login to Like">
                <i class="fa-regular fa-heart"></i>
            </a>
            <a href="${pageContext.request.contextPath}/auth/login?error=login_required&next=/resource/${res.id}"
               class="btn-icon-sm" title="Login to Share">
                <i class="fa-solid fa-share-nodes"></i>
            </a>
        </c:otherwise>
    </c:choose>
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

    function filterRes(type, btn) {
        document.querySelectorAll('.filter-pill').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        document.querySelectorAll('.resource-card').forEach(card => {
            card.style.display = (type === 'all' || card.dataset.type === type) ? '' : 'none';
        });
    }

    function handleLike(btn) {
        fetch(CTX + '/interact/like', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'contentId=' + btn.dataset.id + '&contentType=' + btn.dataset.type
        })
        .then(r => r.text())
        .then(res => {
            const [state] = res.split(':');
            const icon = btn.querySelector('i');
            if (state === 'liked') {
                btn.classList.add('liked');
                icon.className = 'fa-solid fa-heart'; icon.style.color='#ef4444';
                showToast('❤️ Added to favourites');
            } else {
                btn.classList.remove('liked');
                icon.className = 'fa-regular fa-heart'; icon.style.color='';
            }
        });
    }

    function shareResource(title, url) {
        const fullUrl = window.location.origin + url;
        if (navigator.share) {
            navigator.share({ title: title, url: fullUrl });
        } else {
            navigator.clipboard.writeText(fullUrl).then(() => showToast('🔗 Link copied to clipboard!'));
        }
    }

    function showToast(msg) {
        const t = document.getElementById('toast');
        t.textContent = msg; t.classList.add('show');
        setTimeout(() => t.classList.remove('show'), 3000);
    }
</script>
</body>
</html>
