<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%
    response.setHeader("Cache-Control","no-cache,no-store,must-revalidate");
    if (session.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/auth/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Podcasts — The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,300;0,9..40,400;0,9..40,500;0,9..40,600;0,9..40,700&family=Playfair+Display:wght@700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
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
        body { font-family:'DM Sans',sans-serif; background:var(--bg); color:var(--ink); overflow-x:hidden; }

        /* ── HERO (light) ── */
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
        .hero-inner { position:relative; z-index:1; display:flex; align-items:center; justify-content:space-between; gap:40px; flex-wrap:wrap; }
        .hero-eyebrow { font-size:11px; font-weight:600; letter-spacing:2.5px; text-transform:uppercase; color:var(--accent); margin-bottom:16px; }
        .hero h1 { font-family:'Playfair Display',serif; font-size:clamp(32px,4.5vw,52px); font-weight:800; color:var(--ink); line-height:1.1; margin-bottom:14px; }
        .hero h1 em { font-style:italic; color:var(--accent); }
        .hero-sub { color:var(--ink2); font-size:15px; line-height:1.7; max-width:400px; }
        .hero-stats { display:flex; gap:36px; flex-wrap:wrap; }
        .hstat { text-align:center; }
        .hstat-num { font-family:'Playfair Display',serif; font-size:32px; font-weight:700; color:var(--ink); line-height:1; }
        .hstat-lbl { font-size:11px; color:var(--ink3); margin-top:4px; letter-spacing:1px; text-transform:uppercase; }

        /* ── FILTER ── */
        .filter-wrap {
            background:var(--surface); border-bottom:1px solid var(--rule);
            padding:14px 7%; position:sticky; top:0; z-index:90;
            display:flex; align-items:center; gap:8px; flex-wrap:wrap;
            justify-content:space-between;
        }
        .filter-left { display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
        .filter-right { display:flex; align-items:center; gap:8px; flex-shrink:0; }
        .filter-label { font-size:12px; font-weight:600; color:var(--ink3); text-transform:uppercase; letter-spacing:1px; margin-right:4px; }
        .fpill {
            padding:7px 18px; border-radius:30px;
            border:1.5px solid var(--rule); background:transparent;
            font-family:'DM Sans',sans-serif; font-size:13px; font-weight:500; color:var(--ink2);
            cursor:pointer; transition:all 0.2s; display:inline-flex; align-items:center; gap:6px;
        }
        .fpill:hover { border-color:var(--accent); color:var(--accent); }
        .fpill.active { background:var(--accent); border-color:var(--accent); color:#fff; }

        /* ── TYPE DROPDOWN ── */
        .type-dropdown-wrap { position:relative; }
        .type-dropdown-btn {
            padding:8px 16px; border-radius:10px;
            border:1.5px solid var(--rule); background:var(--surface);
            font-family:'DM Sans',sans-serif; font-size:13px; font-weight:500; color:var(--ink2);
            cursor:pointer; transition:all 0.2s; display:inline-flex; align-items:center; gap:8px;
            min-width:130px; justify-content:space-between;
        }
        .type-dropdown-btn:hover { border-color:var(--accent); color:var(--accent); }
        .type-dropdown-btn.open { border-color:var(--accent); color:var(--accent); background:#f5f3ff; }
        .type-dropdown-btn i.chevron { font-size:11px; transition:transform 0.2s; }
        .type-dropdown-btn.open i.chevron { transform:rotate(180deg); }
        .type-dropdown-menu {
            position:absolute; top:calc(100% + 6px); right:0;
            background:var(--surface); border:1.5px solid var(--rule);
            border-radius:12px; box-shadow:var(--shadow-h);
            overflow:hidden; min-width:150px;
            display:none; z-index:200;
        }
        .type-dropdown-menu.open { display:block; }
        .type-option {
            padding:10px 16px; font-size:13px; font-weight:500;
            color:var(--ink2); cursor:pointer; display:flex; align-items:center; gap:10px;
            transition:background 0.15s;
        }
        .type-option:hover { background:#f5f3ff; color:var(--accent); }
        .type-option.active { background:#eef2ff; color:var(--accent); font-weight:600; }
        .type-option i { width:14px; text-align:center; font-size:13px; }
        @media(max-width:760px) { .filter-wrap { gap:10px; } }

        /* ── GRID ── */
        .podcasts-section { padding:40px 7% 80px; }
        .section-head { display:flex; align-items:baseline; justify-content:space-between; margin-bottom:24px; flex-wrap:wrap; gap:8px; }
        .section-title { font-family:'Playfair Display',serif; font-size:22px; font-weight:700; }
        .section-count { font-size:13px; color:var(--ink3); }
        .podcast-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:22px; align-items:start; }

        /* ── CARD ── */
        .podcast-card {
            background:var(--surface); border:1px solid var(--rule);
            border-radius:var(--radius); overflow:hidden;
            box-shadow:var(--shadow);
            transition:transform 0.25s,box-shadow 0.25s,border-color 0.25s;
            display:flex; flex-direction:column; height:100%;
        }
        .podcast-card:hover { transform:translateY(-4px); box-shadow:var(--shadow-h); border-color:#c7d2fe; }
        .podcast-card.hidden { display:none; }

        /* Cover */
        .card-cover { position:relative; height:195px; overflow:hidden; cursor:pointer; flex-shrink:0; background:linear-gradient(135deg,#eef2ff,#e0e7ff); }
        .card-cover img { width:100%; height:100%; object-fit:cover; transition:transform 0.4s; display:block; }
        .podcast-card:hover .card-cover img { transform:scale(1.04); }
        .cover-placeholder { width:100%; height:100%; display:flex; align-items:center; justify-content:center; }
        .cover-placeholder i { font-size:52px; color:#a5b4fc; }
        .cover-overlay { position:absolute; inset:0; background:linear-gradient(to top,rgba(0,0,0,0.08) 0%,transparent 55%); }
        .cover-category {
            position:absolute; top:12px; left:12px;
            background:var(--accent); color:#fff;
            padding:4px 12px; border-radius:20px; font-size:10px; font-weight:700; letter-spacing:0.5px;
        }
        .play-overlay {
            position:absolute; inset:0;
            background:rgba(0,0,0,0.25); display:flex; align-items:center; justify-content:center;
            opacity:0; transition:opacity 0.2s;
        }
        .card-cover:hover .play-overlay { opacity:1; }
        .play-circle {
            width:54px; height:54px; border-radius:50%; background:#fff;
            display:flex; align-items:center; justify-content:center;
            font-size:18px; color:var(--accent); box-shadow:0 4px 20px rgba(0,0,0,0.2);
        }
        .views-badge {
            position:absolute; bottom:10px; right:10px;
            background:rgba(0,0,0,0.5); color:#fff;
            padding:3px 9px; border-radius:10px; font-size:11px;
            display:flex; align-items:center; gap:4px;
        }

        /* Body — flex:1 so it grows but desc is clamped, actions stay pinned */
        .card-body { padding:18px 18px 12px; flex:1; display:flex; flex-direction:column; min-height:0; }
        .card-title { font-family:'Playfair Display',serif; font-size:16px; font-weight:700; color:var(--ink); line-height:1.35; margin-bottom:7px; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; flex-shrink:0; }
        .card-desc { font-size:13px; color:var(--ink2); line-height:1.65; display:-webkit-box; -webkit-line-clamp:3; -webkit-box-orient:vertical; overflow:hidden; flex-shrink:0; margin-bottom:12px; max-height:64px; }
        .card-desc * { font-size:inherit !important; font-weight:inherit !important; color:inherit !important; margin:0 !important; padding:0 !important; }
        .card-meta { display:flex; align-items:center; gap:10px; font-size:12px; color:var(--ink3); padding-top:12px; border-top:1px solid var(--rule); flex-wrap:wrap; margin-top:auto; }
        .card-author { display:flex; align-items:center; gap:8px; margin-right:auto; }
        .author-avatar {
            width:26px; height:26px; border-radius:50%;
            background:linear-gradient(135deg,var(--accent),var(--accent2));
            display:flex; align-items:center; justify-content:center;
            font-size:11px; font-weight:700; color:#fff;
        }
        .author-name { font-size:12px; font-weight:500; color:var(--ink); }

        /* Actions — always pinned at bottom */
        .card-actions { padding:12px 18px 16px; display:flex; align-items:center; gap:6px; border-top:1px solid var(--rule); flex-shrink:0; }
        .btn-listen {
            flex:1; padding:10px 14px;
            background:var(--accent); color:#fff;
            border:none; border-radius:10px;
            font-size:13px; font-weight:600; cursor:pointer; transition:0.2s;
            font-family:'DM Sans',sans-serif; display:inline-flex; align-items:center; justify-content:center; gap:6px;
        }
        .btn-listen:hover { background:var(--accent-h); }
        .btn-action {
            height:38px; padding:0 12px; border-radius:9px;
            border:1.5px solid var(--rule); background:transparent;
            color:var(--ink3); cursor:pointer; transition:0.2s;
            display:flex; align-items:center; gap:5px; font-size:12px; font-weight:600;
            font-family:'DM Sans',sans-serif; white-space:nowrap;
        }
        .btn-action:hover { background:#f1f5f9; color:var(--ink); border-color:#d1d5db; }
        .btn-action.liked { background:#fff5f5; border-color:#fecaca; color:var(--red); }
        .btn-action i { font-size:13px; }

        /* ── PLAYER MODAL ── */
        .modal-overlay {
            display:none; position:fixed; inset:0;
            background:rgba(0,0,0,0.5); backdrop-filter:blur(6px);
            z-index:9999; align-items:center; justify-content:center;
        }
        .modal-overlay.open { display:flex; }
        .player-modal {
            background:var(--surface); border:1px solid var(--rule);
            border-radius:24px; padding:32px; width:92%; max-width:480px;
            position:relative; box-shadow:0 24px 60px rgba(0,0,0,0.18);
        }
        .modal-close {
            position:absolute; top:14px; right:14px;
            background:#f1f0ec; border:none; color:var(--ink2);
            width:32px; height:32px; border-radius:50%; cursor:pointer;
            font-size:14px; display:flex; align-items:center; justify-content:center;
        }
        .modal-close:hover { background:var(--rule); }
        .player-cover-wrap { width:100px; height:100px; border-radius:14px; overflow:hidden; margin:0 auto 18px; background:linear-gradient(135deg,#eef2ff,#e0e7ff); display:flex; align-items:center; justify-content:center; }
        .player-cover-wrap img { width:100%; height:100%; object-fit:cover; }
        .player-icon-fallback { font-size:38px; color:var(--accent); }
        .player-title { font-family:'Playfair Display',serif; font-size:18px; font-weight:700; text-align:center; margin-bottom:4px; color:var(--ink); display:-webkit-box; -webkit-line-clamp:3; -webkit-box-orient:vertical; overflow:hidden; word-break:break-word; }
        .player-author { text-align:center; color:var(--ink3); font-size:13px; margin-bottom:20px; }
        audio { width:100%; }
        /* wider modal when playing video */
        .player-modal.is-video { max-width: 780px; }
        .player-modal.is-video .player-cover-wrap { display: none; }
        #videoPlayer { background: #000; }

        /* ── COMMENT MODAL ── */
        .comment-modal { background:var(--surface); border:1px solid var(--rule); border-radius:22px; padding:28px; width:92%; max-width:500px; max-height:80vh; overflow-y:auto; position:relative; box-shadow:0 24px 60px rgba(0,0,0,0.18); }
        .comment-modal h3 { font-family:'Playfair Display',serif; font-size:18px; margin-bottom:16px; color:var(--ink); }
        .comment-input-row { display:flex; gap:8px; margin-bottom:18px; }
        .comment-input { flex:1; padding:10px 13px; border-radius:9px; border:1.5px solid var(--rule); background:#fafaf9; color:var(--ink); font-size:13px; font-family:'DM Sans',sans-serif; outline:none; }
        .comment-input:focus { border-color:var(--accent); }
        .comment-submit { padding:10px 16px; background:var(--accent); color:#fff; border:none; border-radius:9px; font-size:13px; font-weight:600; cursor:pointer; font-family:'DM Sans',sans-serif; }
        .comment-submit:hover { background:var(--accent-h); }
        .comment-item { padding:12px 0; border-bottom:1px solid var(--rule); }
        .comment-item:last-child { border-bottom:none; }
        .comment-author { font-size:12px; font-weight:600; color:var(--accent); margin-bottom:4px; }
        .comment-text { font-size:13px; color:var(--ink2); line-height:1.6; }
        .no-comments { text-align:center; color:var(--ink3); padding:28px 0; font-size:14px; }

        /* ── EMPTY STATE ── */
        .empty-state { grid-column:1/-1; text-align:center; padding:80px 20px; }
        .empty-icon { width:72px; height:72px; border-radius:50%; background:#eef2ff; display:flex; align-items:center; justify-content:center; margin:0 auto 18px; font-size:28px; color:var(--accent); }
        .empty-state h3 { font-size:20px; margin-bottom:8px; color:var(--ink); }
        .empty-state p { color:var(--ink3); font-size:14px; }

        /* ── TOAST ── */
        .toast { position:fixed; bottom:24px; left:50%; transform:translateX(-50%) translateY(10px); background:var(--ink); color:#fff; padding:11px 22px; border-radius:30px; font-size:13px; font-weight:500; z-index:9997; opacity:0; transition:0.3s; pointer-events:none; white-space:nowrap; }
        .toast.show { opacity:1; transform:translateX(-50%) translateY(0); }

        @media(max-width:900px) { .podcast-grid { grid-template-columns:repeat(2,1fr); } }
@media(max-width:600px) { .podcast-grid { grid-template-columns:1fr; } }
@media(max-width:700px) { .hero { padding:60px 5% 44px; } }
    </style>
</head>
<body>
<jsp:include page="navbar.jsp" />

<!-- HERO (light) -->
<section class="hero">
    <div class="hero-inner">
        <div class="hero-text">
            <div class="hero-eyebrow"><i class="fa-solid fa-podcast" style="margin-right:6px;font-size:10px;"></i>Audio Insights</div>
            <h1>Conversations That<br><em>Shape the Future</em></h1>
            <p class="hero-sub">Expert discussions on AI, startups, technology and innovation — curated by our editorial team.</p>
        </div>
        <div class="hero-stats">
            <div class="hstat"><div class="hstat-num">${fn:length(podcasts)}</div><div class="hstat-lbl">Episodes</div></div>
            <div class="hstat"><div class="hstat-num">Free</div><div class="hstat-lbl">Always</div></div>
            <div class="hstat"><div class="hstat-num">HD</div><div class="hstat-lbl">Audio</div></div>
        </div>
    </div>
</section>

<!-- FILTER -->
<div class="filter-wrap">
    <div class="filter-left">
        <span class="filter-label">Filter:</span>
        <button class="fpill cat-pill active" onclick="filterByCategory('all',this)">All Episodes</button>
        <button class="fpill cat-pill" onclick="filterByCategory('AI',this)">AI</button>
        <button class="fpill cat-pill" onclick="filterByCategory('Technology',this)">Tech</button>
        <button class="fpill cat-pill" onclick="filterByCategory('Startup',this)">Startup</button>
        <button class="fpill cat-pill" onclick="filterByCategory('Business',this)">Business</button>
        <button class="fpill cat-pill" onclick="filterByCategory('Science',this)">Science</button>
        <button class="fpill cat-pill" onclick="filterByCategory('Education',this)">Education</button>
    </div>
    <div class="filter-right">
        <div class="type-dropdown-wrap">
            <button class="type-dropdown-btn" id="typeDropdownBtn" onclick="toggleTypeDropdown(event)">
                <span id="typeDropdownLabel"><i class="fa-solid fa-layer-group"></i>&nbsp;All</span>
                <i class="fa-solid fa-chevron-down chevron"></i>
            </button>
            <div class="type-dropdown-menu" id="typeDropdownMenu">
                <div class="type-option active" data-media="all" onclick="selectType('all',this)">
                    <i class="fa-solid fa-layer-group"></i> All
                </div>
                <div class="type-option" data-media="audio" onclick="selectType('audio',this)">
                    <i class="fa-solid fa-headphones"></i> Audio
                </div>
                <div class="type-option" data-media="video" onclick="selectType('video',this)">
                    <i class="fa-solid fa-film"></i> Video
                </div>
            </div>
        </div>
    </div>
</div>

<!-- GRID -->
<section class="podcasts-section">
    <div class="section-head">
        <h2 class="section-title">Latest Episodes</h2>
        <span class="section-count">${fn:length(podcasts)} available</span>
    </div>
    <div class="podcast-grid" id="podcastGrid">
        <c:choose>
            <c:when test="${empty podcasts}">
                <div class="empty-state">
                    <div class="empty-icon"><i class="fa-solid fa-podcast"></i></div>
                    <h3>No episodes yet</h3>
                    <p>Our hosts are recording — check back soon!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="pod" items="${podcasts}">
                <div class="podcast-card" data-category="${fn:escapeXml(pod.category)}"
                     data-id="${pod.id}"
                     data-title="${fn:escapeXml(pod.title)}"
                     data-author="${fn:escapeXml(pod.authorName)}"
                     data-src="${pageContext.request.contextPath}/${fn:replace(pod.filePath, '//', '/')}"
                     data-cover="${not empty pod.coverImage ? pageContext.request.contextPath.concat('/').concat(pod.coverImage) : ''}"
                     data-mediatype="${not empty pod.mediaType ? pod.mediaType : 'audio'}">

                    <%-- Cover --%>
                    <div class="card-cover" onclick="playFromCard(this.closest('.podcast-card'))">
                        <c:choose>
                            <c:when test="${not empty pod.coverImage}">
                                <img src="${pageContext.request.contextPath}/${pod.coverImage}"
                                     alt="${fn:escapeXml(pod.title)}"
                                     onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
                                <div class="cover-placeholder" style="display:none;position:absolute;inset:0;">
                                    <i class="fa-solid fa-podcast"></i>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="cover-placeholder"><i class="fa-solid fa-podcast"></i></div>
                            </c:otherwise>
                        </c:choose>
                        <div class="cover-overlay"></div>
                        <c:if test="${not empty pod.category}">
                            <span class="cover-category">${fn:escapeXml(pod.category)}</span>
                        </c:if>
                        <div class="play-overlay">
                            <div class="play-circle">
                                <c:choose>
                                    <c:when test="${pod.mediaType == 'video'}">
                                        <i class="fa-solid fa-film" style="margin-left:0;"></i>
                                    </c:when>
                                    <c:otherwise>
                                        <i class="fa-solid fa-play" style="margin-left:2px;"></i>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        <span class="views-badge">
                            <c:choose>
                                <c:when test="${pod.mediaType == 'video'}"><i class="fa-solid fa-eye"></i></c:when>
                                <c:otherwise><i class="fa-solid fa-headphones"></i></c:otherwise>
                            </c:choose>
                            ${pod.views}
                        </span>
                    </div>

                    <div class="card-body">
                        <div class="card-title">${fn:escapeXml(pod.title)}</div>
                        <div class="card-desc"><c:out value="${pod.description}" escapeXml="false"/></div>
                        <div class="card-meta">
                            <div class="card-author">
                                <div class="author-avatar">
                                    <c:choose>
                                        <c:when test="${not empty pod.authorName}">${fn:substring(pod.authorName,0,1)}</c:when>
                                        <c:otherwise>A</c:otherwise>
                                    </c:choose>
                                </div>
                                <span class="author-name">
                                    <c:choose>
                                        <c:when test="${not empty pod.authorName}">${fn:escapeXml(pod.authorName)}</c:when>
                                        <c:otherwise>Author</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            <div style="display:flex;align-items:center;gap:4px;font-size:12px;color:var(--ink3);">
                                <i class="fa-regular fa-calendar" style="font-size:11px;"></i>
                                <fmt:formatDate value="${pod.createdAt}" pattern="MMM dd, yyyy"/>
                            </div>
                        </div>
                    </div>

                    <div class="card-actions">
                        <button class="btn-listen" onclick="playFromCard(this.closest('.podcast-card'))">
                            <c:choose>
                                <c:when test="${pod.mediaType == 'video'}">
                                    <i class="fa-solid fa-film"></i> Watch
                                </c:when>
                                <c:otherwise>
                                    <i class="fa-solid fa-headphones"></i> Listen
                                </c:otherwise>
                            </c:choose>
                        </button>
                        <button class="btn-action like-btn ${pod.likedByCurrentUser ? 'liked' : ''}"
                                data-id="${pod.id}" data-type="podcast"
                                onclick="toggleLike(this)">
                            <i class="${pod.likedByCurrentUser ? 'fa-solid' : 'fa-regular'} fa-heart"></i>
                            <span class="like-cnt">${pod.likes}</span>
                        </button>
                        <a class="btn-action"
   href="${pageContext.request.contextPath}/${pod.filePath}"
   download="${fn:escapeXml(pod.title)}"
   title="Download Episode"
   onclick="trackDownload(${pod.id})">
    <i class="fa-solid fa-download"></i>
</a>
                        <button class="btn-action" onclick="shareEpisode('${fn:escapeXml(pod.title)}')" title="Share">
                            <i class="fa-solid fa-share-nodes"></i>
                        </button>
                    </div>
                </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<!-- MEDIA PLAYER MODAL (audio + video) -->
<div class="modal-overlay" id="playerOverlay">
    <div class="player-modal" id="playerModal">
        <button class="modal-close" onclick="closePlayer()"><i class="fa-solid fa-xmark"></i></button>

        <!-- Cover (only shown for audio) -->
        <div class="player-cover-wrap" id="playerCoverWrap">
            <img id="playerCoverImg" src="" alt="" style="display:none;"
                 onerror="this.style.display='none';document.getElementById('playerCoverIcon').style.display='block'">
            <i class="fa-solid fa-podcast player-icon-fallback" id="playerCoverIcon"></i>
        </div>

        <div class="player-title" id="playerTitle">Episode Title</div>
        <div class="player-author" id="playerAuthor">by Author</div>

        <!-- Audio player — src set directly via JS -->
        <audio id="audioPlayer" controls style="margin-top:4px;width:100%;display:none;">
            Your browser does not support audio.
        </audio>

        <!-- Video player — src set directly via JS -->
        <video id="videoPlayer" controls style="margin-top:12px;width:100%;border-radius:10px;display:none;" playsinline disablePictureInPicture>
            Your browser does not support video.
        </video>
    </div>
</div>

<!-- COMMENT MODAL -->
<div class="modal-overlay" id="commentOverlay">
    <div class="comment-modal">
        <button class="modal-close" onclick="closeComments()"><i class="fa-solid fa-xmark"></i></button>
        <h3 id="commentTitle">Comments</h3>
        <div class="comment-input-row">
            <input type="text" class="comment-input" id="commentInput" placeholder="Write a comment…" maxlength="300">
            <button class="comment-submit" onclick="postComment()">Post</button>
        </div>
        <div id="commentsList"></div>
    </div>
</div>

<div class="toast" id="toast"></div>

<jsp:include page="footer.jsp" />

<script>
    const CTX = '${pageContext.request.contextPath}';
    let currentCommentPodId = null;

    /* ── Filters — category + media type applied together ── */
    let activeCat   = 'all';
    let activeMedia = 'all';

    function applyFilters() {
        document.querySelectorAll('.podcast-card').forEach(card => {
            const cat   = (card.dataset.category  || '').toLowerCase();
            const media = (card.dataset.mediatype || 'audio').toLowerCase();

            const catOk   = activeCat   === 'all' || cat   === activeCat.toLowerCase();
            const mediaOk = activeMedia === 'all' || media === activeMedia;

            card.classList.toggle('hidden', !(catOk && mediaOk));
        });
        const visible = document.querySelectorAll('.podcast-card:not(.hidden)').length;
        const countEl = document.querySelector('.section-count');
        if (countEl) countEl.textContent = visible + ' available';
    }

    function filterByCategory(cat, btn) {
        activeCat = cat;
        document.querySelectorAll('.cat-pill').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        applyFilters();
    }

    /* ── Type Dropdown ── */
    function toggleTypeDropdown(e) {
        e.stopPropagation();
        const btn  = document.getElementById('typeDropdownBtn');
        const menu = document.getElementById('typeDropdownMenu');
        btn.classList.toggle('open');
        menu.classList.toggle('open');
    }

    function selectType(media, optionEl) {
        activeMedia = media;
        // Update button label from the clicked option's text content
        const icon  = optionEl.querySelector('i').outerHTML;
        const label = optionEl.textContent.trim();
        document.getElementById('typeDropdownLabel').innerHTML = icon + '&nbsp;' + label;
        // Mark active option
        document.querySelectorAll('.type-option').forEach(o => o.classList.remove('active'));
        optionEl.classList.add('active');
        // Close dropdown
        document.getElementById('typeDropdownBtn').classList.remove('open');
        document.getElementById('typeDropdownMenu').classList.remove('open');
        applyFilters();
    }

    /* Close dropdown when clicking outside */
    document.addEventListener('click', function() {
        document.getElementById('typeDropdownBtn').classList.remove('open');
        document.getElementById('typeDropdownMenu').classList.remove('open');
    });

    /* ── Play from card data attributes (avoids inline onclick quoting bugs) ── */
    function playFromCard(card) {
        const id        = card.dataset.id;
        const title     = card.dataset.title;
        const author    = card.dataset.author;
        const src       = card.dataset.src;
        const cover     = card.dataset.cover;
        const mediaType = card.dataset.mediatype || 'audio';
        console.log('[Player] id=' + id + ' type=' + mediaType + ' src=' + src);
        openPlayer(id, title, author, src, cover, mediaType);
    }

    /* ── Player ── */
    function openPlayer(id, title, author, src, cover, mediaType) {
        mediaType = (mediaType || 'audio').toLowerCase();

        document.getElementById('playerTitle').textContent  = title;
        document.getElementById('playerAuthor').textContent = 'by ' + (author || 'Author');

        const modal     = document.getElementById('playerModal');
        const coverWrap = document.getElementById('playerCoverWrap');
        const img       = document.getElementById('playerCoverImg');
        const icon      = document.getElementById('playerCoverIcon');
        const audio     = document.getElementById('audioPlayer');
        const video     = document.getElementById('videoPlayer');

        // Fully stop & reset both players before switching
        audio.pause();
        audio.removeAttribute('src');
        audio.load();
        video.pause();
        video.removeAttribute('src');
        video.load();

        if (mediaType === 'video') {
            modal.classList.add('is-video');
            coverWrap.style.display = 'none';
            audio.style.display     = 'none';
            video.style.display     = 'block';
            video.src = src;           // set src DIRECTLY on element
            video.load();
        } else {
            modal.classList.remove('is-video');
            coverWrap.style.display = 'flex';
            video.style.display     = 'none';
            audio.style.display     = 'block';

            // Cover image
            if (cover && cover.length > 5 && !cover.endsWith('/')) {
                img.src = cover;
                img.style.display  = 'block';
                icon.style.display = 'none';
            } else {
                img.style.display  = 'none';
                icon.style.display = 'block';
            }

            audio.src = src;           // set src DIRECTLY on element
            audio.load();
        }

        document.getElementById('playerOverlay').classList.add('open');
        document.body.style.overflow = 'hidden';

        /* increment view */
        fetch(CTX + '/interact/increment-view?contentId=' + id + '&contentType=podcast', { method:'POST' }).catch(() => {});
    }

    function closePlayer() {
        document.getElementById('audioPlayer').pause();
        document.getElementById('videoPlayer').pause();
        document.getElementById('playerOverlay').classList.remove('open');
        document.body.style.overflow = '';
    }

    /* ── Like ── */
    function toggleLike(btn) {
        const id      = btn.dataset.id;
        const type    = btn.dataset.type || 'podcast';
        const countEl = btn.querySelector('.like-cnt');

        /* use the correct /interact/like endpoint */
        fetch(CTX + '/interact/like', {
            method:  'POST',
            headers: {'Content-Type':'application/x-www-form-urlencoded'},
            body:    'contentId=' + id + '&contentType=' + type
        })
        .then(r => r.text())
        .then(res => {
            const icon = btn.querySelector('i');
            const cur  = parseInt(countEl.textContent) || 0;
            const liked = res === 'liked' || res.startsWith('liked');
            if (liked) {
                btn.classList.add('liked');
                icon.className = 'fa-solid fa-heart';
                countEl.textContent = cur + 1;
                showToast('Added to favourites');
            } else {
                btn.classList.remove('liked');
                icon.className = 'fa-regular fa-heart';
                countEl.textContent = Math.max(0, cur - 1);
            }
        })
        .catch(() => showToast('Could not update like. Please try again.'));
    }

    function trackDownload(podId) {
        fetch(CTX + '/interact/increment-view?contentId=' + podId + '&contentType=podcast', 
              { method: 'POST' }).catch(() => {});
    }

    /* ── Share ── */
    function shareEpisode(title) {
        const url = window.location.href;
        if (navigator.share) {
            navigator.share({ title: title, url: url }).catch(() => {});
        } else {
            navigator.clipboard.writeText(url).then(() => showToast('Link copied to clipboard!'));
        }
    }

    /* ── Toast ── */
    function showToast(msg) {
        const t = document.getElementById('toast');
        t.textContent = msg;
        t.classList.add('show');
        setTimeout(() => t.classList.remove('show'), 2800);
    }

    /* ── XSS helper ── */
    function escHtml(str) {
        const d = document.createElement('div');
        d.appendChild(document.createTextNode(String(str)));
        return d.innerHTML;
    }

    /* Backdrop click closes modals */
    document.getElementById('playerOverlay').addEventListener('click', function(e) { if (e.target === this) closePlayer(); });
    document.addEventListener('keydown', e => { if (e.key === 'Escape') { closePlayer(); closeComments(); } });
</script>
</body>
</html>
