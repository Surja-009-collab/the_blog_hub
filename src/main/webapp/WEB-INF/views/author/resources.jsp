<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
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
<title>Resources — The Blog Hub</title>
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,300;0,9..40,400;0,9..40,500;0,9..40,600;0,9..40,700&family=Playfair+Display:wght@700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
<style>
*, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
:root {
    --bg:       #f5f4f0;
    --surface:  #ffffff;
    --ink:      #111110;
    --ink2:     #4a4a46;
    --ink3:     #8a8a84;
    --rule:     #e8e6e0;
    --accent:   #2563eb;
    --accent-h: #1d4ed8;
    --tag-bg:   #eff6ff;
    --tag-txt:  #1e40af;
    --red:      #ef4444;
    --radius:   14px;
    --shadow:   0 2px 16px rgba(0,0,0,0.07);
    --shadow-h: 0 8px 32px rgba(0,0,0,0.12);
}
body { font-family:'DM Sans',sans-serif; background:var(--bg); color:var(--ink); min-height:100vh; }

/* ── HERO (light) ── */
.hero {
    background: var(--surface);
    border-bottom: 1px solid var(--rule);
    padding: 72px 7% 60px;
    position: relative; overflow: hidden;
}
.hero::before {
    content: '';
    position: absolute; inset: 0;
    background: radial-gradient(ellipse 60% 80% at 80% 50%, rgba(37,99,235,0.05) 0%, transparent 70%);
    pointer-events: none;
}
.hero-inner { position: relative; z-index: 1; display: flex; align-items: center; justify-content: space-between; gap: 40px; flex-wrap: wrap; }
.hero-eyebrow { font-size: 11px; font-weight: 600; letter-spacing: 2.5px; text-transform: uppercase; color: var(--accent); margin-bottom: 16px; }
.hero h1 { font-family: 'Playfair Display', serif; font-size: clamp(32px, 4.5vw, 52px); font-weight: 800; color: var(--ink); line-height: 1.1; margin-bottom: 14px; }
.hero h1 em { font-style: italic; color: var(--accent); }
.hero-sub { color: var(--ink2); font-size: 15px; line-height: 1.7; max-width: 400px; }
.hero-stats { display: flex; gap: 36px; flex-wrap: wrap; }
.hstat { text-align: center; }
.hstat-num { font-family: 'Playfair Display', serif; font-size: 32px; font-weight: 700; color: var(--ink); line-height: 1; }
.hstat-lbl { font-size: 11px; color: var(--ink3); margin-top: 4px; letter-spacing: 1px; text-transform: uppercase; }

/* ── FILTER ── */
.filter-wrap {
    background: var(--surface); border-bottom: 1px solid var(--rule);
    padding: 16px 7%; position: sticky; top: 0; z-index: 90;
    display: flex; align-items: center; gap: 8px; flex-wrap: wrap;
}
.filter-label { font-size: 12px; font-weight: 600; color: var(--ink3); text-transform: uppercase; letter-spacing: 1px; margin-right: 4px; }
.fpill {
    padding: 7px 18px; border-radius: 30px;
    border: 1.5px solid var(--rule); background: transparent;
    font-family: 'DM Sans', sans-serif; font-size: 13px; font-weight: 500; color: var(--ink2);
    cursor: pointer; transition: all 0.2s;
}
.fpill:hover { border-color: var(--accent); color: var(--accent); }
.fpill.active { background: var(--accent); border-color: var(--accent); color: #fff; }

/* ── MAIN ── */
.page-body { padding: 40px 7% 80px; }
.section-head { display: flex; align-items: baseline; justify-content: space-between; margin-bottom: 24px; flex-wrap: wrap; gap: 8px; }
.section-title { font-family: 'Playfair Display', serif; font-size: 22px; font-weight: 700; }
.section-count { font-size: 13px; color: var(--ink3); }

/* ── RESOURCE GRID ── */
.res-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 22px; }

/* ── CARD ── */
.res-card {
    background: var(--surface); border-radius: var(--radius); border: 1px solid var(--rule);
    box-shadow: var(--shadow); overflow: hidden; display: flex; flex-direction: column;
    transition: transform 0.25s, box-shadow 0.25s, border-color 0.25s; cursor: pointer;
}
.res-card:hover { transform: translateY(-4px); box-shadow: var(--shadow-h); border-color: #bfdbfe; }
.res-card.hidden { display: none; }

/* Cover */
.card-thumb { height: 190px; overflow: hidden; position: relative; background: linear-gradient(135deg,#eff6ff,#dbeafe); flex-shrink: 0; }
.card-thumb img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.4s; display: block; }
.res-card:hover .card-thumb img { transform: scale(1.04); }
.card-thumb-placeholder { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; font-size: 52px; }
.card-type-badge {
    position: absolute; top: 12px; left: 12px;
    color: #fff; font-size: 10px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase;
    padding: 4px 11px; border-radius: 20px; background: rgba(0,0,0,0.55);
}
.card-type-badge.PDF    { background: rgba(220,38,38,0.85); }
.card-type-badge.DOC    { background: rgba(29,78,216,0.85); }
.card-type-badge.Ebook  { background: rgba(180,83,9,0.85); }
.card-type-badge.Course { background: rgba(109,40,217,0.85); }
.card-type-badge.Tool   { background: rgba(22,101,52,0.85); }
.card-type-badge.Link   { background: rgba(15,118,110,0.85); }

/* Body */
.card-body { padding: 18px 18px 0; flex: 1; display: flex; flex-direction: column; }
.card-title { font-family: 'Playfair Display', serif; font-size: 16px; font-weight: 700; color: var(--ink); line-height: 1.35; margin-bottom: 7px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
.card-desc { font-size: 13px; color: var(--ink2); line-height: 1.65; margin-bottom: 12px; flex: 1; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }

/* Author row */
.card-author { display: flex; align-items: center; gap: 9px; padding: 12px 0; border-top: 1px solid var(--rule); }
.author-ava { width: 30px; height: 30px; border-radius: 50%; background: linear-gradient(135deg,#2563eb,#7c3aed); display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700; color: #fff; flex-shrink: 0; overflow: hidden; }
.author-ava img { width: 100%; height: 100%; object-fit: cover; border-radius: 50%; }
.author-name { font-size: 13px; font-weight: 600; color: var(--ink); }
.author-date { font-size: 11px; color: var(--ink3); }

/* Engage row */
.card-engage { display: flex; align-items: center; gap: 4px; padding: 10px 18px; border-top: 1px solid var(--rule); }
.eng-btn { display: inline-flex; align-items: center; gap: 5px; padding: 6px 10px; border-radius: 8px; border: none; background: transparent; font-family: 'DM Sans',sans-serif; font-size: 12px; font-weight: 500; color: var(--ink3); cursor: pointer; transition: all 0.18s; }
.eng-btn:hover { background: #f1f5f9; color: var(--ink); }
.eng-btn.liked { color: var(--red); background: #fff5f5; }
.eng-btn.liked i { color: var(--red); }
.eng-btn i { font-size: 13px; }
.eng-spacer { flex: 1; }

/* Action buttons */
.card-actions { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; padding: 0 18px 16px; }
.act-btn { display: flex; align-items: center; justify-content: center; gap: 6px; padding: 10px 0; border-radius: 10px; font-family: 'DM Sans',sans-serif; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; transition: all 0.2s; border: none; }
.act-view { background: #f0f4ff; color: var(--accent); border: 1.5px solid #bfdbfe; }
.act-view:hover { background: var(--accent); color: #fff; border-color: var(--accent); }
.act-download { background: var(--accent); color: #fff; }
.act-download:hover { background: var(--accent-h); }
.act-login { background: var(--ink); color: #fff; grid-column: 1/-1; }
.act-login:hover { background: #374151; }

/* ── EMPTY ── */
.empty { grid-column: 1/-1; text-align: center; padding: 80px 20px; color: var(--ink3); }
.empty i { font-size: 48px; display: block; margin-bottom: 16px; color: #d1d5db; }
.empty h3 { font-size: 18px; font-weight: 600; margin-bottom: 8px; color: var(--ink2); }

/* ── DRAWER ── */
.drawer-overlay { display: none; position: fixed; inset: 0; background: rgba(0,0,0,0.4); z-index: 9000; backdrop-filter: blur(4px); }
.drawer-overlay.open { display: flex; justify-content: flex-end; }
.drawer { width: min(560px,100vw); height: 100vh; overflow-y: auto; background: var(--surface); transform: translateX(100%); transition: transform 0.35s cubic-bezier(0.22,1,0.36,1); display: flex; flex-direction: column; }
.drawer-overlay.open .drawer { transform: translateX(0); }
.drawer-hero { position: relative; flex-shrink: 0; }
.drawer-cover { width: 100%; height: 240px; object-fit: cover; display: block; }
.drawer-cover-ph { width: 100%; height: 240px; background: linear-gradient(135deg,#eff6ff,#dbeafe); display: flex; align-items: center; justify-content: center; font-size: 72px; }
.drawer-close { position: absolute; top: 14px; right: 14px; width: 34px; height: 34px; border-radius: 50%; background: rgba(255,255,255,0.9); border: 1px solid var(--rule); color: var(--ink2); font-size: 14px; cursor: pointer; display: flex; align-items: center; justify-content: center; transition: 0.2s; }
.drawer-close:hover { background: #fff; }
.drawer-badge { position: absolute; bottom: 14px; left: 14px; background: rgba(0,0,0,0.6); color: #fff; font-size: 10px; font-weight: 700; letter-spacing: 1.5px; text-transform: uppercase; padding: 5px 14px; border-radius: 20px; }
.drawer-content { padding: 26px 26px 40px; flex: 1; }
.drawer-title { font-family: 'Playfair Display',serif; font-size: 22px; font-weight: 800; line-height: 1.25; margin-bottom: 16px; color: var(--ink); }
.drawer-author { display: flex; align-items: center; gap: 10px; padding: 14px 0; border-top: 1px solid var(--rule); border-bottom: 1px solid var(--rule); margin-bottom: 18px; }
.drawer-desc { font-size: 14px; color: var(--ink2); line-height: 1.75; margin-bottom: 20px; }
.drawer-meta { display: flex; gap: 18px; flex-wrap: wrap; margin-bottom: 20px; }
.dmeta-item { display: flex; align-items: center; gap: 6px; font-size: 13px; color: var(--ink3); }
.dmeta-item i { color: var(--accent); font-size: 12px; }

/* Drawer engage */
.drawer-engage { display: flex; gap: 6px; align-items: center; padding: 14px 0; border-top: 1px solid var(--rule); border-bottom: 1px solid var(--rule); margin-bottom: 20px; }
.d-eng-btn { display: inline-flex; align-items: center; gap: 7px; padding: 9px 16px; border-radius: 10px; border: 1.5px solid var(--rule); background: transparent; font-family: 'DM Sans',sans-serif; font-size: 13px; font-weight: 500; color: var(--ink2); cursor: pointer; transition: all 0.2s; }
.d-eng-btn:hover { background: #f1f5f9; }
.d-eng-btn.liked { color: var(--red); border-color: #fecaca; background: #fff5f5; }
.d-eng-spacer { flex: 1; }

/* Drawer comments */
.drawer-comments h4 { font-size: 15px; font-weight: 700; margin-bottom: 14px; color: var(--ink); }
.comment-input-wrap { display: flex; gap: 10px; margin-bottom: 18px; }
.comment-ava { width: 32px; height: 32px; border-radius: 50%; background: linear-gradient(135deg,#2563eb,#7c3aed); display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700; color: #fff; flex-shrink: 0; overflow: hidden; }
.comment-ava img { width: 100%; height: 100%; object-fit: cover; border-radius: 50%; }
.comment-input { flex: 1; border: 1.5px solid var(--rule); border-radius: 9px; padding: 10px 13px; font-family: 'DM Sans',sans-serif; font-size: 13px; resize: none; outline: none; background: #fafaf9; color: var(--ink); }
.comment-input:focus { border-color: var(--accent); }
.comment-submit { padding: 10px 16px; border-radius: 9px; background: var(--accent); border: none; color: #fff; font-family: 'DM Sans',sans-serif; font-size: 13px; font-weight: 600; cursor: pointer; align-self: flex-end; }
.comment-submit:hover { background: var(--accent-h); }
.comment-list { display: flex; flex-direction: column; gap: 12px; }
.comment-item { display: flex; gap: 10px; }
.c-body { background: #f8f9fa; border-radius: 10px; padding: 11px 13px; flex: 1; }
.c-name { font-size: 13px; font-weight: 600; color: var(--ink); }
.c-time { font-size: 11px; color: var(--ink3); margin-left: 8px; }
.c-text { font-size: 13px; color: var(--ink2); line-height: 1.55; margin-top: 4px; }
.no-comments { font-size: 13px; color: var(--ink3); font-style: italic; padding: 16px 0; }

/* Drawer CTA */
.drawer-cta { display: flex; gap: 10px; flex-wrap: wrap; margin-top: 20px; }
.dcta-download { flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 13px 20px; background: var(--accent); color: #fff; border-radius: 11px; font-weight: 600; font-size: 14px; text-decoration: none; border: none; cursor: pointer; font-family: 'DM Sans',sans-serif; transition: 0.2s; }
.dcta-download:hover { background: var(--accent-h); }
.dcta-login { flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 13px 20px; background: var(--ink); color: #fff; border-radius: 11px; font-weight: 600; font-size: 14px; text-decoration: none; transition: 0.2s; }
.dcta-login:hover { background: #374151; }

/* ── TOAST ── */
.toast { position: fixed; bottom: 28px; left: 50%; transform: translateX(-50%) translateY(12px); background: var(--ink); color: #fff; padding: 11px 22px; border-radius: 30px; font-size: 13px; font-weight: 500; z-index: 9999; opacity: 0; transition: all 0.3s; pointer-events: none; white-space: nowrap; }
.toast.show { opacity: 1; transform: translateX(-50%) translateY(0); }

@media (max-width: 680px) { .hero, .filter-wrap, .page-body { padding-left: 5%; padding-right: 5%; } .res-grid { grid-template-columns: 1fr; } .drawer { width: 100vw; } }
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
            <div class="hero-eyebrow"><i class="fa-solid fa-book-open" style="margin-right:6px;font-size:10px;"></i>Learning Hub</div>
            <h1>Discover <em>Resources</em><br>That Move You</h1>
            <p class="hero-sub">Curated PDFs, guides, courses and tools — handpicked by our author community for curious minds.</p>
        </div>
        <div class="hero-stats">
            <div class="hstat"><div class="hstat-num">${fn:length(resources)}</div><div class="hstat-lbl">Resources</div></div>
            <div class="hstat"><div class="hstat-num">Free</div><div class="hstat-lbl">To Access</div></div>
        </div>
    </div>
</section>

<!-- FILTER -->
<div class="filter-wrap">
    <span class="filter-label">Filter:</span>
    <button class="fpill active" onclick="filterType('all',this)">All</button>
    <button class="fpill" onclick="filterType('PDF',this)">PDF</button>
    <button class="fpill" onclick="filterType('DOC',this)">DOC</button>
    <button class="fpill" onclick="filterType('Ebook',this)">Ebook</button>
    <button class="fpill" onclick="filterType('Course',this)">Course</button>
    <button class="fpill" onclick="filterType('Link',this)">Link</button>
    <button class="fpill" onclick="filterType('Tool',this)">Tool</button>
</div>

<!-- GRID -->
<div class="page-body">
    <div class="section-head">
        <span class="section-title">All Resources</span>
        <span class="section-count">${fn:length(resources)} available</span>
    </div>

    <div class="res-grid" id="resGrid">
        <c:choose>
            <c:when test="${empty resources}">
                <div class="empty">
                    <i class="fa-solid fa-folder-open"></i>
                    <h3>No Resources Yet</h3>
                    <p>Authors are working on it — check back soon!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="r" items="${resources}">
                <div class="res-card"
                     data-type="${fn:escapeXml(r.type)}"
                     data-id="${r.id}"
                     data-title="${fn:escapeXml(r.title)}"
                     data-desc="${fn:escapeXml(r.description)}"
                     data-author="${fn:escapeXml(r.authorName)}"
                     data-cover="${not empty r.coverImage ? r.coverImage : ''}"
                     data-fileurl="${not empty r.filePath ? r.filePath : r.externalUrl}"
                     data-likes="${r.likes}"
                     data-liked="${r.likedByCurrentUser}"
                     data-downloads="${r.downloads}"
                     data-createdat="${r.createdAt}"
                     onclick="openDrawerFromCard(this)">

                    <%-- Thumbnail --%>
                    <div class="card-thumb">
                        <c:choose>
                            <c:when test="${not empty r.coverImage}">
                                <img src="${pageContext.request.contextPath}/${r.coverImage}" alt="${fn:escapeXml(r.title)}"
                                     onerror="this.style.display='none';this.nextElementSibling.style.display='flex'">
                                <div class="card-thumb-placeholder" style="display:none;position:absolute;inset:0;">
                                    <c:choose>
                                        <c:when test="${r.type eq 'PDF'}">📄</c:when>
                                        <c:when test="${r.type eq 'DOC'}">📝</c:when>
                                        <c:when test="${r.type eq 'Ebook'}">📖</c:when>
                                        <c:when test="${r.type eq 'Course'}">🎓</c:when>
                                        <c:when test="${r.type eq 'Tool'}">🛠️</c:when>
                                        <c:otherwise>🔗</c:otherwise>
                                    </c:choose>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="card-thumb-placeholder">
                                    <c:choose>
                                        <c:when test="${r.type eq 'PDF'}">📄</c:when>
                                        <c:when test="${r.type eq 'DOC'}">📝</c:when>
                                        <c:when test="${r.type eq 'Ebook'}">📖</c:when>
                                        <c:when test="${r.type eq 'Course'}">🎓</c:when>
                                        <c:when test="${r.type eq 'Tool'}">🛠️</c:when>
                                        <c:otherwise>🔗</c:otherwise>
                                    </c:choose>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        <span class="card-type-badge ${r.type}">${r.type}</span>
                    </div>

                    <%-- Body --%>
                    <div class="card-body">
                        <div class="card-title">${fn:escapeXml(r.title)}</div>
                        <div class="card-desc">${fn:escapeXml(r.description)}</div>
                        <div class="card-author" onclick="event.stopPropagation()">
                            <div class="author-ava">
                                <c:choose>
                                    <c:when test="${not empty r.authorPhoto}">
                                        <img src="${pageContext.request.contextPath}/${r.authorPhoto}" alt="${fn:escapeXml(r.authorName)}">
                                    </c:when>
                                    <c:otherwise>${fn:substring(not empty r.authorName ? r.authorName : 'T',0,1)}</c:otherwise>
                                </c:choose>
                            </div>
                            <div>
                                <div class="author-name">${not empty r.authorName ? fn:escapeXml(r.authorName) : 'The Blog Hub'}</div>
                                <div class="author-date"><fmt:formatDate value="${r.createdAt}" pattern="MMM dd, yyyy"/></div>
                            </div>
                        </div>
                    </div>

                    <%-- Engage row --%>
                    <div class="card-engage" onclick="event.stopPropagation()">
                        <button class="eng-btn like-btn ${r.likedByCurrentUser ? 'liked' : ''}"
                                data-id="${r.id}" data-type="resource"
                                onclick="handleLike(this,event)">
                            <i class="${r.likedByCurrentUser ? 'fa-solid' : 'fa-regular'} fa-heart"></i>
                            <span class="like-cnt">${r.likes}</span>
                        </button>
                        <button class="eng-btn" style="cursor:default;" onclick="event.stopPropagation()">
                            <i class="fa-solid fa-download" style="font-size:12px;"></i> ${r.downloads}
                        </button>
                        <span class="eng-spacer"></span>
                        <button class="eng-btn" title="Share" onclick="shareRes('${fn:escapeXml(r.title)}','${r.id}',event)">
                            <i class="fa-solid fa-share-nodes"></i>
                        </button>
                    </div>

                    <%-- Action buttons --%>
                    <div class="card-actions" onclick="event.stopPropagation()">
                        <button class="act-btn act-view" onclick="openDrawerFromCard(this.closest('.res-card'))">
                            <i class="fa-regular fa-eye"></i> View
                        </button>
                        <a href="${pageContext.request.contextPath}/author/resource/download/${r.id}"
                           class="act-btn act-download" onclick="event.stopPropagation()">
                            <i class="fa-solid fa-download"></i> Download
                        </a>
                    </div>
                </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<!-- DETAIL DRAWER -->
<!-- RESOURCE MODAL -->
<div id="modalBackdrop" style="display:none;position:fixed;inset:0;z-index:9000;background:rgba(0,0,0,0.55);backdrop-filter:blur(6px);overflow-y:auto;padding:40px 16px;">
  <div id="modalBox" style="max-width:780px;margin:0 auto;background:var(--surface);border-radius:20px;overflow:hidden;position:relative;">

    <!-- Cover image area -->
    <div id="mCoverWrap" style="width:100%;height:260px;overflow:hidden;position:relative;background:linear-gradient(135deg,#eff6ff,#dbeafe);display:flex;align-items:center;justify-content:center;font-size:80px;" id="mCoverWrap">
      <img id="mCoverImg" src="" alt="" style="width:100%;height:100%;object-fit:cover;display:none;"
           onerror="this.style.display='none';document.getElementById('mCoverEmoji').style.display='block'">
      <span id="mCoverEmoji">📚</span>
      <span id="mTypeBadge" style="position:absolute;top:16px;left:16px;background:rgba(0,0,0,0.6);color:#fff;font-size:11px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;padding:5px 14px;border-radius:20px;"></span>
      <button onclick="closeModal()" style="position:absolute;top:14px;right:14px;width:36px;height:36px;border-radius:50%;background:rgba(255,255,255,0.92);border:1px solid rgba(0,0,0,0.1);font-size:16px;cursor:pointer;display:flex;align-items:center;justify-content:center;color:#333;">✕</button>
    </div>

    <!-- Content -->
    <div style="display:grid;grid-template-columns:1fr 300px;gap:0;">

      <!-- Left: main info -->
      <div style="padding:28px 28px 32px;border-right:1px solid var(--rule);">
        <h2 id="mTitle" style="font-family:'Playfair Display',serif;font-size:26px;font-weight:800;color:var(--ink);line-height:1.2;margin-bottom:14px;"></h2>

        <!-- Author -->
        <div style="display:flex;align-items:center;gap:10px;padding:14px 0;border-top:1px solid var(--rule);border-bottom:1px solid var(--rule);margin-bottom:18px;">
          <div id="mAva" style="width:40px;height:40px;border-radius:50%;background:linear-gradient(135deg,#2563eb,#7c3aed);display:flex;align-items:center;justify-content:center;font-size:15px;font-weight:700;color:#fff;flex-shrink:0;"></div>
          <div>
            <div id="mAuthor" style="font-size:14px;font-weight:600;color:var(--ink);"></div>
            <div id="mDate" style="font-size:12px;color:var(--ink3);margin-top:2px;"></div>
          </div>
        </div>

        <p id="mDesc" style="font-size:14px;color:var(--ink2);line-height:1.8;margin-bottom:20px;"></p>

        <!-- Meta pills -->
        <div id="mMeta" style="display:flex;flex-wrap:wrap;gap:8px;margin-bottom:24px;"></div>

        <!-- Engage row -->
        <div style="display:flex;align-items:center;gap:8px;padding:14px 0;border-top:1px solid var(--rule);border-bottom:1px solid var(--rule);margin-bottom:24px;">
          <button id="mLikeBtn" onclick="modalLike()" style="display:inline-flex;align-items:center;gap:7px;padding:9px 18px;border-radius:10px;border:1.5px solid var(--rule);background:transparent;font-family:'DM Sans',sans-serif;font-size:13px;font-weight:500;color:var(--ink2);cursor:pointer;">
            <span id="mLikeIcon" style="font-size:15px;">🤍</span>
            <span id="mLikeCnt">0</span> Likes
          </button>
          <div style="flex:1;"></div>
          <button onclick="modalShare()" style="display:inline-flex;align-items:center;gap:7px;padding:9px 18px;border-radius:10px;border:1.5px solid var(--rule);background:transparent;font-family:'DM Sans',sans-serif;font-size:13px;font-weight:500;color:var(--ink2);cursor:pointer;">
            <i class="fa-solid fa-share-nodes"></i> Share
          </button>
        </div>

        <!-- Download CTA -->
        <a id="mDownloadBtn" href="#" style="display:flex;align-items:center;justify-content:center;gap:10px;width:100%;padding:14px;border-radius:12px;background:var(--accent);color:#fff;font-family:'DM Sans',sans-serif;font-size:15px;font-weight:700;text-decoration:none;margin-bottom:24px;">
          <i class="fa-solid fa-download"></i> Download Resource
        </a>

        <!-- Comments -->
        <div>
          <h4 style="font-size:15px;font-weight:700;color:var(--ink);margin-bottom:14px;">Comments</h4>
          <div style="display:flex;gap:10px;margin-bottom:14px;">
            <div style="width:34px;height:34px;border-radius:50%;background:linear-gradient(135deg,#2563eb,#7c3aed);display:flex;align-items:center;justify-content:center;font-size:13px;font-weight:700;color:#fff;flex-shrink:0;">
              <c:choose>
                <c:when test="${not empty sessionScope.user.profilePhoto}">
                  <img src="${pageContext.request.contextPath}/${sessionScope.user.profilePhoto}" alt="" style="width:100%;height:100%;border-radius:50%;object-fit:cover;">
                </c:when>
                <c:otherwise>${fn:substring(not empty sessionScope.user.fullName ? sessionScope.user.fullName : 'U',0,1)}</c:otherwise>
              </c:choose>
            </div>
            <textarea id="mCommentText" rows="2" placeholder="Write a comment…" style="flex:1;border:1.5px solid var(--rule);border-radius:9px;padding:10px 13px;font-family:'DM Sans',sans-serif;font-size:13px;resize:none;outline:none;background:#fafaf9;color:var(--ink);"></textarea>
          </div>
          <button onclick="submitModalComment()" style="padding:10px 20px;border-radius:9px;background:var(--accent);border:none;color:#fff;font-family:'DM Sans',sans-serif;font-size:13px;font-weight:600;cursor:pointer;margin-bottom:18px;">Post Comment</button>
          <div id="mCommentList"></div>
        </div>
      </div>

      <!-- Right: sidebar stats -->
      <div style="padding:28px 22px;display:flex;flex-direction:column;gap:16px;">
        <div style="font-size:12px;font-weight:600;letter-spacing:1.5px;text-transform:uppercase;color:var(--ink3);margin-bottom:4px;">Resource Info</div>

        <div style="background:#f5f7ff;border-radius:12px;padding:16px;">
          <div style="font-size:11px;color:var(--ink3);text-transform:uppercase;letter-spacing:1px;margin-bottom:6px;">Type</div>
          <div id="mSideType" style="font-size:15px;font-weight:600;color:var(--ink);"></div>
        </div>

        <div style="background:#f0fdf4;border-radius:12px;padding:16px;">
          <div style="font-size:11px;color:var(--ink3);text-transform:uppercase;letter-spacing:1px;margin-bottom:6px;">Downloads</div>
          <div id="mSideDownloads" style="font-size:24px;font-weight:700;color:#16a34a;font-family:'Playfair Display',serif;"></div>
        </div>

        <div style="background:#fff7ed;border-radius:12px;padding:16px;">
          <div style="font-size:11px;color:var(--ink3);text-transform:uppercase;letter-spacing:1px;margin-bottom:6px;">Published</div>
          <div id="mSideDate" style="font-size:14px;font-weight:600;color:#c2410c;"></div>
        </div>

        <div style="background:#fdf4ff;border-radius:12px;padding:16px;">
          <div style="font-size:11px;color:var(--ink3);text-transform:uppercase;letter-spacing:1px;margin-bottom:6px;">Likes</div>
          <div id="mSideLikes" style="font-size:24px;font-weight:700;color:#9333ea;font-family:'Playfair Display',serif;"></div>
        </div>

        <!-- Tips box -->
        <div style="background:#eff6ff;border-radius:12px;padding:16px;margin-top:auto;">
          <div style="font-size:12px;font-weight:600;color:#2563eb;margin-bottom:6px;"><i class="fa-solid fa-lightbulb" style="margin-right:4px;"></i> Tip</div>
          <div style="font-size:12px;color:#3b82f6;line-height:1.6;">Download the resource to view it on your device. All resources are free to access.</div>
        </div>
      </div>
    </div>

    <!-- Mobile layout patch -->
    <style>
      @media(max-width:640px){
        #modalBox > div[style*="grid-template-columns"]{display:block!important;}
        #modalBox > div[style*="grid-template-columns"] > div:last-child{display:none!important;}
        #mCoverWrap{height:180px!important;}
        #modalBackdrop{padding:0!important;}
        #modalBox{border-radius:0!important;}
      }
    </style>
  </div>
</div>

<div class="toast" id="toast"></div>
<jsp:include page="footer.jsp" />

<script>
const CTX = '${pageContext.request.contextPath}';
let _mid = null;

function filterType(type, btn) {
  document.querySelectorAll('.fpill').forEach(p => p.classList.remove('active'));
  btn.classList.add('active');
  document.querySelectorAll('.res-card').forEach(c => {
    c.classList.toggle('hidden', type !== 'all' && c.dataset.type !== type);
  });
}

function handleLike(btn, e) {
  if (e) e.stopPropagation();
  if (btn.dataset.pending === 'true') return;
  btn.dataset.pending = 'true';
  const id = btn.dataset.id, type = btn.dataset.type || 'resource';
  const icon = btn.querySelector('i'), cnt = btn.querySelector('.like-cnt');
  const cur = parseInt(cnt.textContent) || 0;
  fetch(CTX + '/interact/like', {
    method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
    body:'contentId='+id+'&contentType='+type
  }).then(r=>r.text()).then(res=>{
    const liked = res==='liked'||res.startsWith('liked');
    btn.classList.toggle('liked', liked);
    icon.className = liked ? 'fa-solid fa-heart' : 'fa-regular fa-heart';
    cnt.textContent = liked ? cur+1 : Math.max(0,cur-1);
    syncModalLike(id, liked, liked?cur+1:Math.max(0,cur-1));
    showToast(liked?'Added to favourites':'Removed from favourites');
  }).catch(()=>showToast('Could not update like.')).finally(()=>{btn.dataset.pending='false';});
}

function syncModalLike(id, liked, count) {
  if (_mid != id) return;
  document.getElementById('mLikeIcon').textContent = liked ? '❤️' : '🤍';
  document.getElementById('mLikeCnt').textContent = count;
  document.getElementById('mSideLikes').textContent = count;
  const btn = document.getElementById('mLikeBtn');
  if (liked) { btn.style.background='#fff5f5'; btn.style.borderColor='#fecaca'; btn.style.color='#ef4444'; }
  else { btn.style.background='transparent'; btn.style.borderColor='var(--rule)'; btn.style.color='var(--ink2)'; }
}

function shareRes(title, id, e) {
  if (e) e.stopPropagation();
  const url = window.location.origin + CTX + '/author/resource/' + id;
  if (navigator.share) navigator.share({title, url});
  else navigator.clipboard.writeText(url).then(()=>showToast('Link copied!'));
}

function openDrawerFromCard(card) {
  const d = card.dataset;
  openModal(d.id, d.title||'', d.desc||'', d.author||'The Blog Hub', d.type||'Link',
    d.cover||'', parseInt(d.likes)||0, d.liked==='true',
    parseInt(d.downloads)||0, d.createdat||'');
}

function openModal(id, title, desc, author, type, cover, likes, isLiked, downloads, createdAt) {
  _mid = id;
  const emojiMap = {PDF:'📄',DOC:'📝',Ebook:'📖',Course:'🎓',Tool:'🛠️',Link:'🔗'};

  const img = document.getElementById('mCoverImg');
  const emoji = document.getElementById('mCoverEmoji');
  if (cover && cover !== '') {
    img.src = CTX + '/' + cover; img.style.display='block'; emoji.style.display='none';
  } else {
    img.style.display='none'; emoji.style.display='block'; emoji.textContent = emojiMap[type]||'🔗';
  }

  document.getElementById('mTypeBadge').textContent = type;
  document.getElementById('mTitle').textContent = title;
  document.getElementById('mDesc').textContent = desc || 'No description available.';
  document.getElementById('mAva').textContent = author.charAt(0).toUpperCase();
  document.getElementById('mAuthor').textContent = author;

  const dt = createdAt ? new Date(createdAt).toLocaleDateString('en-US',{year:'numeric',month:'long',day:'numeric'}) : '';
  document.getElementById('mDate').textContent = dt;
  document.getElementById('mSideDate').textContent = dt;
  document.getElementById('mSideType').textContent = type;
  document.getElementById('mSideDownloads').textContent = downloads;
  document.getElementById('mSideLikes').textContent = likes;

  document.getElementById('mMeta').innerHTML =
    '<span style="display:inline-flex;align-items:center;gap:5px;padding:5px 12px;background:#eff6ff;border-radius:20px;font-size:12px;color:#1e40af;font-weight:600;">' +
    '<i class="fa-solid fa-download" style="font-size:11px;"></i> '+downloads+' downloads</span>' +
    '<span style="display:inline-flex;align-items:center;gap:5px;padding:5px 12px;background:#f0fdf4;border-radius:20px;font-size:12px;color:#166534;font-weight:600;">' +
    '<i class="fa-solid fa-tag" style="font-size:11px;"></i> '+type+'</span>';

  document.getElementById('mDownloadBtn').href = CTX + '/author/resource/download/' + id;

  const likeBtn = document.getElementById('mLikeBtn');
  const cardLikeBtn = document.querySelector('.like-btn[data-id="'+id+'"]');
  const liveIsLiked = cardLikeBtn ? cardLikeBtn.classList.contains('liked') : isLiked;
  const liveLikes = cardLikeBtn ? (parseInt(cardLikeBtn.querySelector('.like-cnt').textContent)||likes) : likes;
  document.getElementById('mLikeIcon').textContent = liveIsLiked ? '❤️' : '🤍';
  document.getElementById('mLikeCnt').textContent = liveLikes;
  document.getElementById('mSideLikes').textContent = liveLikes;
  if (liveIsLiked) { likeBtn.style.background='#fff5f5'; likeBtn.style.borderColor='#fecaca'; likeBtn.style.color='#ef4444'; }
  else { likeBtn.style.background='transparent'; likeBtn.style.borderColor='var(--rule)'; likeBtn.style.color='var(--ink2)'; }
  likeBtn.dataset.pending = 'false';

  loadModalComments(id);
  document.getElementById('modalBackdrop').style.display = 'block';
  document.body.style.overflow = 'hidden';
}

function closeModal() {
  document.getElementById('modalBackdrop').style.display = 'none';
  document.body.style.overflow = '';
}

document.getElementById('modalBackdrop').addEventListener('click', function(e){
  if (e.target === this) closeModal();
});

function modalLike() {
  if (!_mid) return;
  const btn = document.getElementById('mLikeBtn');
  if (btn.dataset.pending === 'true') return;
  btn.dataset.pending = 'true';
  const cnt = parseInt(document.getElementById('mLikeCnt').textContent)||0;
  fetch(CTX + '/interact/like', {
    method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
    body:'contentId='+_mid+'&contentType=resource'
  }).then(r=>r.text()).then(res=>{
    const liked = res==='liked'||res.startsWith('liked');
    const newCnt = liked ? cnt+1 : Math.max(0,cnt-1);
    document.getElementById('mLikeIcon').textContent = liked?'❤️':'🤍';
    document.getElementById('mLikeCnt').textContent = newCnt;
    document.getElementById('mSideLikes').textContent = newCnt;
    if (liked){btn.style.background='#fff5f5';btn.style.borderColor='#fecaca';btn.style.color='#ef4444';}
    else{btn.style.background='transparent';btn.style.borderColor='var(--rule)';btn.style.color='var(--ink2)';}
    const cardBtn = document.querySelector('.like-btn[data-id="'+_mid+'"]');
    if (cardBtn) {
      cardBtn.classList.toggle('liked',liked);
      const ci = cardBtn.querySelector('i'), cc = cardBtn.querySelector('.like-cnt');
      if(ci) ci.className = liked?'fa-solid fa-heart':'fa-regular fa-heart';
      if(cc) cc.textContent = newCnt;
    }
    showToast(liked?'Added to favourites':'Removed from favourites');
  }).catch(()=>showToast('Could not update like.')).finally(()=>{btn.dataset.pending='false';});
}

function modalShare() {
  const url = window.location.origin + CTX + '/author/resource/' + _mid;
  if (navigator.share) navigator.share({url});
  else navigator.clipboard.writeText(url).then(()=>showToast('Link copied!'));
}

function loadModalComments(id) {
  document.getElementById('mCommentList').innerHTML = '<p style="font-size:13px;color:var(--ink3);font-style:italic;">Loading comments…</p>';
  fetch(CTX + '/interact/comment?contentId=' + id + '&contentType=resource')
    .then(r => { if (!r.ok) throw new Error(); return r.json(); })
    .then(renderModalComments)
    .catch(() => {
      document.getElementById('mCommentList').innerHTML =
        '<p style="font-size:13px;color:var(--ink3);font-style:italic;">No comments yet. Be the first!</p>';
    });
}

function renderModalComments(comments) {
	  const list = document.getElementById('mCommentList');
	  if (!comments || comments.length === 0) {
	    list.innerHTML = '<p style="font-size:13px;color:var(--ink3);font-style:italic;padding:12px 0;">No comments yet. Be the first!</p>';
	    return;
	  }
	  list.innerHTML = comments.map(c => {
	    const name    = escHtml(c.authorName || c.userName || 'User');
	    const initial = (c.authorName || c.userName || '?').charAt(0).toUpperCase();
	    const dateStr = c.createdAt ? new Date(c.createdAt).toLocaleDateString() : '';
	    const text    = escHtml(c.comment || c.content || '');
	    const photo   = c.userPhoto || c.authorPhoto || '';

	    // Build avatar: photo if available, else coloured initial
	    const avatarHtml = photo
	      ? '<img src="' + CTX + '/' + escHtml(photo) + '" alt="" ' +
	        'style="width:32px;height:32px;border-radius:50%;object-fit:cover;display:block;" ' +
	        'onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'">' +
	        '<span style="display:none;width:32px;height:32px;border-radius:50%;background:linear-gradient(135deg,#2563eb,#7c3aed);align-items:center;justify-content:center;font-size:12px;font-weight:700;color:#fff;">' + initial + '</span>'
	      : '<span style="display:flex;width:32px;height:32px;border-radius:50%;background:linear-gradient(135deg,#2563eb,#7c3aed);align-items:center;justify-content:center;font-size:12px;font-weight:700;color:#fff;">' + initial + '</span>';

	    const repliesHtml = (c.replies && c.replies.length > 0)
	      ? c.replies.map(r => {
	          const rName    = escHtml(r.authorName || r.userName || 'User');
	          const rInitial = (r.authorName || r.userName || '?').charAt(0).toUpperCase();
	          const rDate    = r.createdAt ? new Date(r.createdAt).toLocaleDateString() : '';
	          const rText    = escHtml(r.comment || r.content || '');
	          const rPhoto   = r.userPhoto || r.authorPhoto || '';
	          const rAvatar  = rPhoto
	            ? '<img src="' + CTX + '/' + escHtml(rPhoto) + '" alt="" ' +
	              'style="width:26px;height:26px;border-radius:50%;object-fit:cover;display:block;" ' +
	              'onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'">' +
	              '<span style="display:none;width:26px;height:26px;border-radius:50%;background:linear-gradient(135deg,#7c3aed,#2563eb);align-items:center;justify-content:center;font-size:11px;font-weight:700;color:#fff;">' + rInitial + '</span>'
	            : '<span style="display:flex;width:26px;height:26px;border-radius:50%;background:linear-gradient(135deg,#7c3aed,#2563eb);align-items:center;justify-content:center;font-size:11px;font-weight:700;color:#fff;">' + rInitial + '</span>';
	          return '<div style="display:flex;gap:8px;margin-top:10px;padding-left:4px;">' +
	            '<div style="width:26px;height:26px;border-radius:50%;overflow:hidden;flex-shrink:0;display:flex;">' + rAvatar + '</div>' +
	            '<div style="background:#f0f2f5;border-radius:9px;padding:9px 12px;flex:1;">' +
	              '<span style="font-size:12px;font-weight:600;color:var(--ink);">' + rName + '</span>' +
	              '<span style="font-size:11px;color:var(--ink3);margin-left:7px;">' + rDate + '</span>' +
	              '<div style="font-size:13px;color:var(--ink2);line-height:1.55;margin-top:4px;">' + rText + '</div>' +
	            '</div></div>';
	        }).join('')
	      : '';

	    return '<div style="display:flex;gap:10px;margin-bottom:14px;">' +
	      '<div style="width:32px;height:32px;border-radius:50%;overflow:hidden;flex-shrink:0;display:flex;">' + avatarHtml + '</div>' +
	      '<div style="flex:1;">' +
	        '<div style="background:#f8f9fa;border-radius:10px;padding:11px 13px;">' +
	          '<span style="font-size:13px;font-weight:600;color:var(--ink);">' + name + '</span>' +
	          '<span style="font-size:11px;color:var(--ink3);margin-left:8px;">' + dateStr + '</span>' +
	          '<div style="font-size:13px;color:var(--ink2);line-height:1.55;margin-top:5px;">' + text + '</div>' +
	        '</div>' +
	        repliesHtml +
	      '</div></div>';
	  }).join('');
	}

function submitModalComment() {
  const text = document.getElementById('mCommentText').value.trim();
  if (!text || !_mid) return;
  fetch(CTX + '/interact/comment', {
    method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
    body:'contentId='+_mid+'&contentType=resource&comment='+encodeURIComponent(text)
  }).then(r=>r.text()).then(res=>{
    if (res==='success'||res.includes('success')) {
      document.getElementById('mCommentText').value = '';
      loadModalComments(_mid);
      showToast('Comment posted!');
    } else showToast('Could not post comment.');
  }).catch(()=>showToast('Could not post comment.'));
}

function showToast(msg) {
  const t = document.getElementById('toast');
  t.textContent = msg; t.classList.add('show');
  setTimeout(()=>t.classList.remove('show'), 3000);
}

function escHtml(str) {
  const d = document.createElement('div');
  d.appendChild(document.createTextNode(String(str)));
  return d.innerHTML;
}

document.addEventListener('keydown', e => { if (e.key==='Escape') closeModal(); });
</script>