<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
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
    <title>My Podcasts — The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700&family=Lora:wght@600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box;  }
        body { display: flex; height: 100vh; background: #f1f5f9; color: #1e293b;font-family: 'Sora', sans-serif;  }
        .main { flex: 1; padding: 40px 44px; overflow-y: auto; }

        /* ── HEADER ── */
        .page-header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 30px; }
        .page-header h1 { font-family: 'Lora', serif; font-size: 30px; color: #0f172a; }
        .page-header p { color: #64748b; font-size: 14px; margin-top: 5px; }
        .btn-upload {
            display: inline-flex; align-items: center; gap: 8px;
            background: #3b82f6; color: white;
            padding: 11px 22px; border-radius: 12px;
            font-size: 13px; font-weight: 700; text-decoration: none;
            box-shadow: 0 4px 14px rgba(59,130,246,0.3); transition: 0.2s;
            white-space: nowrap;
        }
        .btn-upload:hover { background: #2563eb; transform: translateY(-1px); }

        /* ── STATS ── */
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 18px; margin-bottom: 28px; }
        .stat-card { background: #fff; padding: 20px 22px; border-radius: 16px; border: 1px solid #e2e8f0; box-shadow: 0 2px 8px rgba(0,0,0,0.04); }
        .stat-card .s-label { font-size: 11px; color: #64748b; text-transform: uppercase; letter-spacing: 0.8px; font-weight: 600; }
        .stat-card .s-value { font-size: 26px; font-weight: 700; margin-top: 8px; }
        .v-blue { color: #3b82f6; } .v-green { color: #22c55e; } .v-amber { color: #f59e0b; } .v-red { color: #ef4444; }

        /* ── FILTER TABS ── */
        .tab-bar { display: flex; gap: 8px; margin-bottom: 22px; flex-wrap: wrap; }
        .tab {
            padding: 8px 18px; border-radius: 30px; border: 1px solid #e2e8f0;
            background: white; cursor: pointer; font-size: 13px; font-weight: 600;
            color: #64748b; transition: 0.2s; font-family: 'Sora', sans-serif;
        }
        .tab.active { background: #3b82f6; color: white; border-color: #3b82f6; }

        /* ── TABLE CARD ── */
        .table-card { background: white; border-radius: 20px; border: 1px solid #e2e8f0; overflow: hidden; }

        /* ── PODCAST ROW ── */
        .podcast-row {
            display: flex; align-items: center; gap: 16px;
            padding: 18px 24px; border-bottom: 1px solid #f1f5f9; transition: background 0.15s;
        }
        .podcast-row:last-child { border-bottom: none; }
        .podcast-row:hover { background: #f8fafc; }
        .podcast-row.hidden { display: none; }

        /* Cover thumbnail */
        .row-cover {
            width: 62px; height: 62px; border-radius: 12px; flex-shrink: 0;
            background: linear-gradient(135deg, #3b82f6, #6366f1);
            display: flex; align-items: center; justify-content: center;
            color: white; font-size: 22px; overflow: hidden;
        }
        .row-cover img { width: 100%; height: 100%; object-fit: cover; border-radius: 12px; }

        /* Row info */
        .row-info { flex: 1; min-width: 0; }
        .row-title-line { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; margin-bottom: 5px; }
        .row-title { font-size: 15px; font-weight: 700; color: #0f172a; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 320px; }
        .row-meta { display: flex; gap: 16px; font-size: 12px; color: #94a3b8; flex-wrap: wrap; }
        .row-meta-item { display: flex; align-items: center; gap: 5px; }

        /* Status badges */
        .badge { padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: 700; text-transform: uppercase; flex-shrink: 0; }
        .badge-approved  { background: #dcfce7; color: #15803d; }
        .badge-pending   { background: #fef9c3; color: #854d0e; }
        .badge-rejected  { background: #fee2e2; color: #b91c1c; }
        .badge-draft     { background: #f1f5f9; color: #475569; }

        /* Type badge */
        .type-badge { background: #eff6ff; color: #3b82f6; padding: 2px 9px; border-radius: 6px; font-size: 11px; font-weight: 700; }

        /* Row actions */
        .row-actions { display: flex; gap: 8px; flex-shrink: 0; flex-wrap: wrap; align-items: center; }
        .btn-act {
            padding: 7px 14px; border-radius: 9px; font-size: 12px; font-weight: 700;
            border: none; cursor: pointer; transition: 0.2s; font-family: 'Sora', sans-serif;
            display: inline-flex; align-items: center; gap: 5px; text-decoration: none;
        }
        .btn-view   { background: #f0fdf4; color: #15803d; }
        .btn-view:hover   { background: #22c55e; color: white; }
        .btn-preview { background: #eff6ff; color: #3b82f6; }
        .btn-preview:hover { background: #3b82f6; color: white; }
        .btn-edit   { background: #fef9c3; color: #854d0e; }
        .btn-edit:hover   { background: #f59e0b; color: white; }
        .btn-delete { background: #f1f5f9; color: #64748b; }
        .btn-delete:hover { background: #ef4444; color: white; }

        /* Empty state */
        .empty { text-align: center; padding: 70px 20px; color: #94a3b8; }
        .empty i { font-size: 48px; margin-bottom: 16px; display: block; color: #e2e8f0; }
        .empty p { font-size: 15px; font-weight: 600; }
        .empty small { font-size: 13px; margin-top: 6px; display: block; }

        /* ── MODAL SHARED ── */
        .modal-overlay {
            display: none; position: fixed; inset: 0;
            background: rgba(15,23,42,0.65); backdrop-filter: blur(10px);
            z-index: 9999; align-items: center; justify-content: center;
        }
        .modal-overlay.open { display: flex; }
        .modal-box {
            background: white; border-radius: 24px; padding: 32px;
            width: 90%; max-width: 500px; position: relative; overflow: hidden;
        }
        .modal-close {
            position: absolute; top: 14px; right: 16px;
            background: none; border: none; font-size: 20px; cursor: pointer; color: #94a3b8;
            transition: color 0.2s;
        }
        .modal-close:hover { color: #1e293b; }

        /* ── VIEW DETAIL MODAL ── */
        .view-cover-img {
            width: 100%; max-height: 200px; object-fit: cover;
            border-radius: 14px; margin-bottom: 16px; display: none;
        }
        .view-cover-img.show { display: block; }
        .view-cover-placeholder {
            width: 100%; height: 120px; border-radius: 14px; margin-bottom: 16px;
            background: linear-gradient(135deg, #3b82f6, #6366f1);
            display: flex; align-items: center; justify-content: center;
            font-size: 48px; color: white;
        }
        .view-title { font-family: 'Lora', serif; font-size: 20px; font-weight: 700; color: #0f172a; margin-bottom: 8px; overflow-wrap: break-word; word-break: break-word; }
        .view-meta { display: flex; gap: 14px; flex-wrap: wrap; font-size: 13px; color: #64748b; margin-bottom: 14px; }
        .view-meta span { display: flex; align-items: center; gap: 5px; }
        .view-desc { font-size: 14px; color: #475569; line-height: 1.7; margin-bottom: 20px; max-height: 120px; overflow-y: auto; overflow-x: hidden; overflow-wrap: break-word; word-break: break-word; }
        .download-btn {
            display: inline-flex; align-items: center; gap: 8px;
            background: linear-gradient(135deg, #3b82f6, #6366f1); color: white;
            padding: 11px 22px; border-radius: 12px; font-weight: 700; font-size: 14px;
            text-decoration: none; transition: 0.2s; border: none; cursor: pointer; font-family: 'Sora', sans-serif;
        }
        .download-btn:hover { opacity: 0.9; transform: translateY(-1px); }

        /* ── AUDIO PLAYER MODAL ── */
        .player-cover {
            width: 100px; height: 100px; border-radius: 20px; margin: 0 auto 18px;
            background: linear-gradient(135deg, #3b82f6, #6366f1);
            display: flex; align-items: center; justify-content: center; overflow: hidden;
        }
        .player-cover img { width: 100%; height: 100%; object-fit: cover; border-radius: 20px; }
        .player-cover i { font-size: 38px; color: white; }
        .player-title { font-family: 'Lora', serif; font-size: 18px; font-weight: 700; color: #0f172a; margin-bottom: 4px; text-align: center; }
        .player-meta  { font-size: 13px; color: #94a3b8; margin-bottom: 22px; text-align: center; }
        #playerAudio  { width: 100%; border-radius: 10px; }

        /* ── NOTICES ── */
        .notice {
            display: none; align-items: center; gap: 12px;
            padding: 14px 20px; border-radius: 14px; margin-bottom: 22px;
            font-size: 14px; font-weight: 600;
        }
        .notice.show { display: flex; }
        .notice-success { background: #dcfce7; border: 1px solid #bbf7d0; color: #15803d; }
        .notice-error   { background: #fee2e2; border: 1px solid #fecaca; color: #b91c1c; }

        /* Loading spinner inside modal */
        .modal-loading {
            text-align: center; padding: 40px 20px; color: #94a3b8; font-size: 14px;
        }
        .modal-loading i { font-size: 32px; animation: spin 1s linear infinite; display: block; margin-bottom: 12px; color: #3b82f6; }
        @keyframes spin { to { transform: rotate(360deg); } }

        @media (max-width: 900px) {
            .stats-grid { grid-template-columns: repeat(2, 1fr); }
            .main { padding: 20px 16px 60px; }
            .row-title { max-width: 180px; }
        }
        
        /* Category dropdown */
.cat-select {
    padding:8px 14px; border-radius:30px; border:1.5px solid #e2e8f0;
    background:white; font-size:13px; font-weight:600; color:#64748b;
    font-family:'Sora',sans-serif; cursor:pointer; outline:none; transition:0.2s;
    appearance:none; background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2.5'%3E%3Cpolyline points='6 9 12 15 18 9'/%3E%3C/svg%3E");
    background-repeat:no-repeat; background-position:right 12px center; padding-right:32px;
}
.cat-select:focus { border-color:#6366f1; color:#6366f1; }
    </style>
</head>
<body>
<jsp:include page="slidebar.jsp" />

<div class="main">

    <!-- Header -->
    <div class="page-header">
        <div>
            <h1>My Podcasts</h1>
            <p>Manage your shared audio episodes.</p>
        </div>
        <a href="${pageContext.request.contextPath}/author/upload_podcast" class="btn-upload">
            <i class="fa-solid fa-plus"></i> Upload Podcast
        </a>
    </div>

    <!-- Notices -->
    <c:if test="${param.status eq 'success'}">
        <div class="notice notice-success show">
            <i class="fa-solid fa-circle-check"></i>
            Podcast submitted successfully! Admin will review it shortly.
        </div>
    </c:if>
    <c:if test="${param.error eq 'db_fail'}">
        <div class="notice notice-error show">
            <i class="fa-solid fa-circle-xmark"></i>
            Failed to save podcast. Please try again.
        </div>
    </c:if>
    <c:if test="${param.error eq 'upload_failed'}">
        <div class="notice notice-error show">
            <i class="fa-solid fa-circle-xmark"></i>
            Upload error. Please check your file and try again.
        </div>
    </c:if>

    <!-- Stats -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="s-label">Total</div>
            <div class="s-value v-blue">${fn:length(podcasts)}</div>
        </div>
        <div class="stat-card">
            <div class="s-label">Approved</div>
            <div class="s-value v-green">
                <c:set var="approvedCount" value="0"/>
                <c:forEach var="p" items="${podcasts}">
                    <c:if test="${p.status eq 'approved'}"><c:set var="approvedCount" value="${approvedCount+1}"/></c:if>
                </c:forEach>
                ${approvedCount}
            </div>
        </div>
        <div class="stat-card">
            <div class="s-label">Pending</div>
            <div class="s-value v-amber">
                <c:set var="pendingCount" value="0"/>
                <c:forEach var="p" items="${podcasts}">
                    <c:if test="${p.status eq 'pending'}"><c:set var="pendingCount" value="${pendingCount+1}"/></c:if>
                </c:forEach>
                ${pendingCount}
            </div>
        </div>
        <div class="stat-card">
            <div class="s-label">Drafts</div>
            <div class="s-value v-red">
                <c:set var="draftCount" value="0"/>
                <c:forEach var="p" items="${podcasts}">
                    <c:if test="${p.status eq 'draft'}"><c:set var="draftCount" value="${draftCount+1}"/></c:if>
                </c:forEach>
                ${draftCount}
            </div>
        </div>
    </div>

    <!-- Filter Tabs -->
    <!-- author_podcasts.jsp — replace the tab-bar div -->
<div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;margin-bottom:22px;">
    <div class="tab-bar" style="margin-bottom:0;">
        <button class="tab active" onclick="filterPods('all',this)">All</button>
        <button class="tab" onclick="filterPods('approved',this)">✅ Approved</button>
        <button class="tab" onclick="filterPods('pending',this)">⏳ Pending</button>
        <button class="tab" onclick="filterPods('draft',this)">📝 Draft</button>
        <button class="tab" onclick="filterPods('rejected',this)">❌ Rejected</button>
    </div>
    <select class="cat-select" id="catFilter" onchange="filterPods(null,null)">
        <option value="">All Categories</option>
        <option>AI</option>
        <option>Technology</option>
        <option>Business</option>
        <option>Health</option>
        <option>Education</option>
        <option>Entertainment</option>
        <option>Science</option>
        <option>Sports</option>
    </select>
</div>

    <!-- Podcast List -->
    <div class="table-card">
        <c:choose>
            <c:when test="${empty podcasts}">
                <div class="empty">
                    <i class="fa-solid fa-podcast"></i>
                    <p>No podcasts yet.</p>
                    <small>Click "Upload Podcast" to publish your first episode.</small>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="pod" items="${podcasts}">
                    <div class="podcast-row" id="pod-row-${pod.id}" data-status="${pod.status}" data-category="${ pod.category }">

                        <!-- Cover -->
                        <div class="row-cover">
                            <c:choose>
                                <c:when test="${not empty pod.coverImage}">
                                    <img src="${pageContext.request.contextPath}/${pod.coverImage}"
                                         alt="${pod.title}"
                                         onerror="this.parentElement.innerHTML='<i class=\'fa-solid fa-podcast\'></i>'">
                                </c:when>
                                <c:otherwise>
                                    <i class="fa-solid fa-podcast"></i>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- Info -->
                        <div class="row-info">
                            <div class="row-title-line">
                                <span class="row-title" title="${pod.title}">${pod.title}</span>
                                <c:if test="${not empty pod.category}">
                                    <span class="type-badge">${pod.category}</span>
                                </c:if>
                                <c:choose>
                                    <c:when test="${pod.mediaType eq 'video'}">
                                        <span class="badge" style="background:#f5f3ff;color:#7c3aed;">🎬 Video</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge" style="background:#eef2ff;color:#4f46e5;">🎵 Audio</span>
                                    </c:otherwise>
                                </c:choose>
                                <span class="badge badge-${pod.status}">${pod.status}</span>
                            </div>
                            <div class="row-meta">
                                <div class="row-meta-item">
                                    <i class="fa-regular fa-calendar"></i>
                                    <fmt:formatDate value="${pod.createdAt}" pattern="MMM dd, yyyy"/>
                                </div>
                                <div class="row-meta-item">
                                    <i class="${pod.mediaType eq 'video' ? 'fa-solid fa-play' : 'fa-solid fa-headphones'}"></i>
                                    ${pod.views} plays
                                </div>
                                <c:if test="${not empty pod.description}">
                                    <div class="row-meta-item" style="max-width:340px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
                                        <i class="fa-solid fa-align-left"></i>
                                        ${fn:substring(pod.description,0,80)}<c:if test="${fn:length(pod.description) gt 80}">…</c:if>
                                    </div>
                                </c:if>
                            </div>
                        </div>

                        <!-- Actions — all 4 buttons with proper FA icons -->
                        <div class="row-actions">

                            <%-- VIEW — opens detail modal fetching full data --%>
                            <button class="btn-act btn-view"
                                    onclick="viewDetail(
                                        '${fn:escapeXml(pod.title)}',
                                        '${fn:escapeXml(pod.description)}',
                                        '${pageContext.request.contextPath}/${pod.coverImage}',
                                        '${pageContext.request.contextPath}/${pod.filePath}',
                                        '${pod.views}',
                                        '${pod.category}',
                                        '${pod.status}',
                                        '${pod.mediaType}'
                                    )">
                                <i class="fa-solid fa-eye"></i> View
                            </button>

                            <%-- PREVIEW — opens audio/video player modal --%>
                            <button class="btn-act btn-preview"
                                    onclick="previewPodcast(
                                        '${fn:escapeXml(pod.title)}',
                                        '${pod.status}',
                                        '${pageContext.request.contextPath}/${pod.filePath}',
                                        '${pageContext.request.contextPath}/${pod.coverImage}',
                                        '${pod.mediaType}'
                                    )">
                                <i class="fa-solid fa-play"></i> Preview
                            </button>

                            <%-- EDIT --%>
                            <button class="btn-act btn-edit"
                                    onclick="editPodcast(${pod.id})">
                                <i class="fa-solid fa-pen"></i> Edit
                            </button>

                            <%-- DELETE --%>
                            <button class="btn-act btn-delete"
                                    onclick="confirmDelete(${pod.id})">
                                <i class="fa-solid fa-trash"></i>
                            </button>
                        </div>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<!-- ══════════════════════════════════════════════════════════════ -->
<!-- VIEW DETAIL MODAL                                             -->
<!-- ══════════════════════════════════════════════════════════════ -->
<div class="modal-overlay" id="viewModal">
    <div class="modal-box">
        <button class="modal-close" onclick="closeView()">
            <i class="fa-solid fa-xmark"></i>
        </button>
        <!-- Cover image (shown if available) -->
        <img id="viewCoverImg" class="view-cover-img" src="" alt="">
        <!-- Fallback placeholder when no cover -->
        <div id="viewCoverPlaceholder" class="view-cover-placeholder" style="display:none;">
            <i class="fa-solid fa-podcast"></i>
        </div>
        <div class="view-title" id="viewTitle">—</div>
        <div class="view-meta">
            <span><i class="fa-solid fa-headphones"></i> <span id="viewViews">0</span> listens</span>
            <span><i class="fa-solid fa-tag"></i> <span id="viewCategory">—</span></span>
            <span><i class="fa-solid fa-circle-dot"></i> <span id="viewStatus">—</span></span>
        </div>
        <div class="view-desc" id="viewDesc">—</div>
        <a id="viewDownloadBtn" href="#" class="download-btn" download>
            <i class="fa-solid fa-download"></i> Download Audio
        </a>
    </div>
</div>

<!-- ══════════════════════════════════════════════════════════════ -->
<!-- PREVIEW (AUDIO / VIDEO) MODAL                                 -->
<!-- ══════════════════════════════════════════════════════════════ -->
<div class="modal-overlay" id="previewModal">
    <div class="modal-box" style="text-align:center;">
        <button class="modal-close" onclick="closePreview()">
            <i class="fa-solid fa-xmark"></i>
        </button>
        <%-- Cover shown only for audio; hidden for video (video itself is the visual) --%>
        <div class="player-cover" id="previewCoverWrap">
            <img id="previewCoverImg" src="" alt=""
                 style="display:none;"
                 onerror="this.style.display='none';document.getElementById('previewCoverIcon').style.display='block'">
            <i class="fa-solid fa-podcast" id="previewCoverIcon"></i>
        </div>
        <div class="player-title" id="previewTitle">—</div>
        <div class="player-meta"  id="previewMeta">—</div>
        <%-- Audio player --%>
        <audio id="playerAudio" controls style="width:100%;border-radius:10px;">
            <source id="playerSrc" src="" type="audio/mpeg">
            Your browser does not support the audio element.
        </audio>
        <%-- Video player (hidden by default) --%>
        <video id="playerVideo" controls style="display:none;width:100%;border-radius:10px;margin-top:4px;">
            <source id="playerVideoSrc" src="" type="video/mp4">
            Your browser does not support the video element.
        </video>
    </div>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';

    /* ── FILTER TABS ── */
    let _activeStatus = 'all';
function filterPods(status, btn) {
    if (status !== null) {
        _activeStatus = status;
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        if (btn) btn.classList.add('active');
    }
    const cat = document.getElementById('catFilter').value;
    document.querySelectorAll('.podcast-row').forEach(row => {
        const statusMatch = _activeStatus === 'all' || row.dataset.status === _activeStatus;
        const catMatch    = !cat || row.dataset.category === cat;
        row.classList.toggle('hidden', !(statusMatch && catMatch));
    });
}

    /* ── VIEW DETAIL MODAL ──
       Opens the view modal with all podcast data (fetched from JSP model attributes).
       Data is already in the page from the server — no extra AJAX needed.
    */
    function viewDetail(title, desc, coverSrc, fileSrc, views, category, status, mediaType) {
        // Title
        document.getElementById('viewTitle').textContent = title;

        // Description — handle both HTML (e.g. <p>...</p>) and plain text
        const descEl = document.getElementById('viewDesc');
        const cleanDesc = desc && desc.trim() !== '' ? desc : 'No description provided.';
        if (/<[a-z][\s\S]*>/i.test(cleanDesc)) {
            descEl.innerHTML = cleanDesc;
        } else {
            descEl.textContent = cleanDesc;
        }

        // Meta fields
        document.getElementById('viewViews').textContent    = views  || '0';
        document.getElementById('viewCategory').textContent = category || '—';
        document.getElementById('viewStatus').textContent   = status  || '—';

        // Cover image: show if valid path, else show placeholder
        const img         = document.getElementById('viewCoverImg');
        const placeholder = document.getElementById('viewCoverPlaceholder');
        const hascover    = coverSrc && coverSrc.length > 10 && !coverSrc.endsWith('/');
        if (hascover) {
            img.src = coverSrc;
            img.classList.add('show');
            placeholder.style.display = 'none';
        } else {
            img.classList.remove('show');
            img.src = '';
            placeholder.style.display = 'flex';
        }

        // Download button label
        const dlBtn = document.getElementById('viewDownloadBtn');
        dlBtn.href = fileSrc || '#';
        dlBtn.innerHTML = mediaType === 'video'
            ? '<i class="fa-solid fa-download"></i> Download Video'
            : '<i class="fa-solid fa-download"></i> Download Audio';

        // Open modal
        document.getElementById('viewModal').classList.add('open');
    }

    function closeView() {
        document.getElementById('viewModal').classList.remove('open');
    }

    /* ── PREVIEW (AUDIO / VIDEO) MODAL ──
       Opens the correct player based on mediaType.
    */
    function previewPodcast(title, status, fileSrc, coverSrc, mediaType) {
        document.getElementById('previewTitle').textContent = title;
        document.getElementById('previewMeta').textContent  = 'Status: ' + status;

        const audio      = document.getElementById('playerAudio');
        const video      = document.getElementById('playerVideo');
        const coverWrap  = document.getElementById('previewCoverWrap');
        const img        = document.getElementById('previewCoverImg');
        const icon       = document.getElementById('previewCoverIcon');

        if (mediaType === 'video') {
            // Hide cover art (the video itself is visual), show video player
            coverWrap.style.display = 'none';
            audio.style.display     = 'none';
            audio.pause();
            video.style.display     = 'block';
            document.getElementById('playerVideoSrc').src = fileSrc;
            video.load();
        } else {
            // Show cover art + audio player
            coverWrap.style.display = '';
            video.style.display     = 'none';
            video.pause();
            audio.style.display     = '';

            const hascover = coverSrc && coverSrc.length > 10 && !coverSrc.endsWith('/');
            if (hascover) {
                img.src = coverSrc; img.style.display = 'block'; icon.style.display = 'none';
            } else {
                img.style.display = 'none'; img.src = ''; icon.style.display = 'block';
            }

            document.getElementById('playerSrc').src = fileSrc;
            audio.load();
        }

        document.getElementById('previewModal').classList.add('open');
    }

    function closePreview() {
        document.getElementById('playerAudio').pause();
        document.getElementById('playerVideo').pause();
        document.getElementById('previewModal').classList.remove('open');
    }

    /* ── EDIT — redirect to edit page with podcast id ── */
    function editPodcast(id) {
        window.location.href = CTX + '/author/edit-podcast?id=' + id;
    }

    /* ── DELETE ── */
    function confirmDelete(id) {
        Swal.fire({
            title: 'Delete Podcast?',
            text: 'This action cannot be undone.',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#ef4444',
            cancelButtonColor:  '#94a3b8',
            confirmButtonText: 'Yes, Delete'
        }).then(result => {
            if (!result.isConfirmed) return;
            fetch(CTX + '/author/delete-podcast', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: 'id=' + id
            })
            .then(r => r.text())
            .then(data => {
                if (data === 'success') {
                    document.getElementById('pod-row-' + id).remove();
                    Swal.fire({ icon: 'success', title: 'Deleted!', timer: 1600, showConfirmButton: false });
                } else {
                    Swal.fire('Error', 'Could not delete podcast.', 'error');
                }
            });
        });
    }

    /* ── Close modals on backdrop click ── */
    document.getElementById('viewModal').addEventListener('click', function(e) {
        if (e.target === this) closeView();
    });
    document.getElementById('previewModal').addEventListener('click', function(e) {
        if (e.target === this) closePreview();
    });
</script>
</body>
</html>
