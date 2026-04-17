<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    if (session.getAttribute("user") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/auth/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Podcasts — Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700&family=Lora:wght@600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@fortawesome/fontawesome-free@6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body { display:flex; height:100vh; background:#f1f5f9; color:#1e293b; font-family:'Sora',sans-serif; }
        .main { flex:1; padding:40px 44px; overflow-y:auto; }

        .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:28px; }
        .header h1 { font-family:'Lora',serif; font-size:28px; color:#0f172a; }
        .header p { color:#64748b; margin-top:5px; font-size:14px; }
        .header-actions { display:flex; gap:12px; flex-wrap:wrap; }

        .btn-upload {
            background:linear-gradient(135deg,#6366f1,#8b5cf6); color:white;
            padding:10px 20px; border-radius:12px; font-size:13px; font-weight:700;
            cursor:pointer; border:none; font-family:'Sora',sans-serif;
            display:inline-flex; align-items:center; gap:7px; text-decoration:none; transition:0.2s;
        }
        .btn-upload:hover { opacity:0.9; transform:translateY(-1px); }
        .btn-approve-all {
            background:#dcfce7; color:#15803d; border:1px solid #bbf7d0;
            padding:10px 20px; border-radius:12px; font-size:13px; font-weight:700;
            cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif;
            display:inline-flex; align-items:center; gap:7px;
        }
        .btn-approve-all:hover { background:#16a34a; color:white; border-color:#16a34a; }

        .stats-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:18px; margin-bottom:28px; }
        .stat-card { background:#fff; padding:20px; border-radius:16px; border:1px solid #e2e8f0; }
        .stat-card .label { font-size:11px; color:#64748b; text-transform:uppercase; letter-spacing:0.8px; font-weight:600; }
        .stat-card .value { font-size:28px; font-weight:700; margin-top:8px; }
        .v-blue{color:#6366f1;} .v-amber{color:#f59e0b;} .v-green{color:#22c55e;} .v-sky{color:#0ea5e9;}

        .tab-bar { display:flex; gap:10px; margin-bottom:22px; flex-wrap:wrap; }
        .tab { padding:8px 20px; border-radius:30px; border:1px solid #e2e8f0; background:white; cursor:pointer; font-size:13px; font-weight:600; color:#64748b; transition:0.2s; font-family:'Sora',sans-serif; }
        .tab.active { background:#6366f1; color:white; border-color:#6366f1; }

        .table-card { background:white; border-radius:20px; border:1px solid #e2e8f0; overflow:hidden; }

        .pod-row { display:flex; align-items:center; gap:16px; padding:18px 24px; border-bottom:1px solid #f1f5f9; transition:background 0.15s; }
        .pod-row:last-child { border-bottom:none; }
        .pod-row:hover { background:#f8fafc; }
        .pod-row.hidden { display:none; }

        .row-thumb {
            width:60px; height:60px; border-radius:12px;
            background:linear-gradient(135deg,#6366f1,#8b5cf6);
            display:flex; align-items:center; justify-content:center;
            color:white; font-size:20px; overflow:hidden; flex-shrink:0;
        }
        .row-thumb img { width:100%; height:100%; object-fit:cover; border-radius:12px; }

        .row-info { flex:1; min-width:0; }
        .row-title { font-size:15px; font-weight:700; color:#0f172a; margin-bottom:6px; display:flex; align-items:flex-start; gap:10px; flex-wrap:wrap; overflow-wrap: break-word; word-break: break-word; }
        .row-meta { display:flex; gap:16px; font-size:12px; color:#94a3b8; flex-wrap:wrap; }
        .row-meta-item { display:flex; align-items:center; gap:5px; }

        .badge { padding:3px 10px; border-radius:20px; font-size:11px; font-weight:700; text-transform:uppercase; flex-shrink:0; }
        .badge-approved{background:#dcfce7;color:#15803d;}
        .badge-pending {background:#fef9c3;color:#854d0e;}
        .badge-rejected{background:#fee2e2;color:#b91c1c;}
        /* media type badge */
        .badge-audio{background:#eef2ff;color:#4f46e5;}
        .badge-video{background:#f5f3ff;color:#7c3aed;}

        .row-actions { display:flex; gap:8px; flex-shrink:0; flex-wrap:wrap; }
        .btn-act {
            padding:7px 14px; border-radius:9px; font-size:12px; font-weight:700;
            border:none; cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif;
            display:inline-flex; align-items:center; gap:5px; text-decoration:none;
        }
        .btn-preview { background:#eef2ff; color:#4f46e5; }
        .btn-preview:hover { background:#4f46e5; color:white; }
        .btn-view    { background:#f0fdf4; color:#15803d; }
        .btn-view:hover { background:#22c55e; color:white; }
        .btn-edit-a  { background:#fef9c3; color:#854d0e; }
        .btn-edit-a:hover { background:#f59e0b; color:white; }
        .btn-approve { background:#dcfce7; color:#15803d; }
        .btn-approve:hover { background:#16a34a; color:white; }
        .btn-reject  { background:#fee2e2; color:#b91c1c; }
        .btn-reject:hover  { background:#dc2626; color:white; }
        .btn-delete  { background:#f1f5f9; color:#64748b; }
        .btn-delete:hover  { background:#ef4444; color:white; }

        .empty { text-align:center; padding:70px 20px; color:#94a3b8; }
        .empty i { font-size:48px; margin-bottom:16px; display:block; color:#e2e8f0; }

        /* Modals */
        .modal-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.65); backdrop-filter:blur(10px); z-index:9999; align-items:center; justify-content:center; }
        .modal-overlay.open { display:flex; }
        .modal-box { background:white; border-radius:24px; padding:36px; width:90%; max-width:560px; position:relative; overflow: hidden;}
        .modal-close { position:absolute; top:14px; right:16px; background:none; border:none; font-size:20px; cursor:pointer; color:#94a3b8; }

        /* View detail modal */
        .view-cover { width:100%; max-height:220px; object-fit:cover; border-radius:14px; margin-bottom:16px; }
        .view-title { font-family:'Lora',serif; font-size:22px; font-weight:700; color:#0f172a; margin-bottom:6px; overflow-wrap: break-word; word-break: break-word; }
        .view-meta  { display:flex; gap:12px; flex-wrap:wrap; font-size:13px; color:#64748b; margin-bottom:14px; }
        .view-meta span { display:flex; align-items:center; gap:5px; }
        .view-desc  { font-size:14px; color:#475569; line-height:1.7; margin-bottom:20px; overflow-x: hidden; overflow-wrap: break-word; word-break: break-word;}
        .download-btn { display:inline-flex; align-items:center; gap:8px; background:linear-gradient(135deg,#6366f1,#8b5cf6); color:white; padding:12px 22px; border-radius:12px; font-weight:700; font-size:14px; text-decoration:none; transition:0.2s; }
        .download-btn:hover { opacity:0.9; }

        /* Preview modal */
        .player-cover-wrap { width:90px; height:90px; border-radius:18px; background:linear-gradient(135deg,#6366f1,#8b5cf6); margin:0 auto 18px; display:flex; align-items:center; justify-content:center; overflow:hidden; }
        .player-cover-wrap img { width:100%; height:100%; object-fit:cover; }
        .player-cover-wrap i { font-size:36px; color:white; }
        .player-title  { font-size:18px; font-weight:700; color:#0f172a; margin-bottom:4px; text-align:center; }
        .player-author { font-size:13px; color:#94a3b8; margin-bottom:20px; text-align:center; }
        /* video player inside modal */
        #previewVideo { width:100%; border-radius:10px; margin-top:4px; display:none; }

        /* filter area */
        .filter-area { display:flex; align-items:center; gap:10px; margin-bottom:22px; flex-wrap:wrap; }
        .admin-filter-wrap { margin-left:auto; display:flex; align-items:center; gap:8px; }
        .admin-toggle { display:flex; align-items:center; gap:7px; padding:8px 14px; border-radius:10px; border:1.5px solid #e2e8f0; background:white; cursor:pointer; font-size:12px; font-weight:600; color:#0f172a; font-family:'Sora',sans-serif; transition:0.2s; }
        .admin-toggle.active { background:#eff6ff; border-color:#6366f1; color:#4f46e5; }
        .cat-select {
            padding:8px 14px; border-radius:30px; border:1.5px solid #e2e8f0;
            background:white; font-size:13px; font-weight:600; color:#0f172a;
            font-family:'Sora',sans-serif; cursor:pointer; outline:none; transition:0.2s;
            appearance:none;
            background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%230f172a' stroke-width='2.5'%3E%3Cpolyline points='6 9 12 15 18 9'/%3E%3C/svg%3E");
            background-repeat:no-repeat; background-position:right 12px center; padding-right:32px;
        }
        .cat-select:focus { border-color:#6366f1; }
        i { font-family:"Font Awesome 6 Free" !important; font-weight:900; }
        @media(max-width:768px) { .stats-grid{grid-template-columns:repeat(2,1fr);} .main{padding:20px 16px;} }
    </style>
</head>
<body>
<jsp:include page="sidebar.jsp" />

<div class="main">
    <div class="header">
        <div>
            <h1>Manage Podcasts</h1>
            <p>Review, approve, and manage all podcast submissions.</p>
        </div>
        <div class="header-actions">
            <a href="${pageContext.request.contextPath}/admin/upload-podcast" class="btn-upload">
                <i class="fa-solid fa-plus"></i> Upload Podcast
            </a>
            <button class="btn-approve-all" onclick="approveAllPending()">
                <i class="fa-solid fa-circle-check"></i> Approve All Pending
            </button>
        </div>
    </div>

    <!-- Stats -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="label">Total Podcasts</div>
            <div class="value v-blue">${fn:length(podcastList)}</div>
        </div>
        <div class="stat-card">
            <div class="label">Pending Review</div>
            <div class="value v-amber">
                <c:set var="pend" value="0"/>
                <c:forEach var="p" items="${podcastList}"><c:if test="${p.status eq 'pending'}"><c:set var="pend" value="${pend+1}"/></c:if></c:forEach>
                ${pend}
            </div>
        </div>
        <div class="stat-card">
            <div class="label">Approved</div>
            <div class="value v-green">
                <c:set var="appr" value="0"/>
                <c:forEach var="p" items="${podcastList}"><c:if test="${p.status eq 'approved'}"><c:set var="appr" value="${appr+1}"/></c:if></c:forEach>
                ${appr}
            </div>
        </div>
        <div class="stat-card">
            <div class="label">Total Plays</div>
            <div class="value v-sky">
                <c:set var="tv" value="0"/>
                <c:forEach var="p" items="${podcastList}"><c:set var="tv" value="${tv+p.views}"/></c:forEach>
                ${tv}
            </div>
        </div>
    </div>

    <!-- Filter bar -->
    <div class="filter-area">
        <div class="tab-bar">
            <button class="tab active" onclick="filterCards('all', this)">All</button>
            <button class="tab" onclick="filterCards('pending',  this)">⏳ Pending</button>
            <button class="tab" onclick="filterCards('approved', this)">✅ Approved</button>
            <button class="tab" onclick="filterCards('draft',    this)">📝 Draft</button>
            <button class="tab" onclick="filterCards('rejected', this)">❌ Rejected</button>
        </div>
        <div class="admin-filter-wrap">
            <select class="cat-select" id="catFilter" onchange="filterCards(null,null)">
                <option value="">All Categories</option>
                <option>AI</option><option>Technology</option><option>Business</option>
                <option>Health</option><option>Education</option><option>Entertainment</option>
                <option>Science</option><option>Sports</option><option>Startup</option>
            </select>
            <button class="admin-toggle" id="adminToggleBtn" onclick="toggleAdminFilter()">
                <i class="fa-regular fa-user"></i> My Posts Only
            </button>
        </div>
    </div>

    <!-- Table -->
    <div class="table-card">
        <c:choose>
            <c:when test="${empty podcastList}">
                <div class="empty">
                    <i class="fa-solid fa-podcast"></i>
                    <p>No podcasts submitted yet.</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="pod" items="${podcastList}">
                    <div class="pod-row"
                         id="row-${pod.id}"
                         data-status="${pod.status}"
                         data-category="${pod.category}"
                         data-author="${pod.authorName}"
                         data-mediatype="${pod.mediaType}">

                        <div class="row-thumb">
                            <c:choose>
                                <c:when test="${not empty pod.coverImage}">
                                    <c:set var="fallbackIcon" value="${pod.mediaType eq 'video' ? '🎬' : '🎙️'}"/>
                                    <img src="${pageContext.request.contextPath}/${pod.coverImage}"
                                         onerror="this.parentElement.innerHTML='<c:out value="${fallbackIcon}"/>'">
                                </c:when>
                                <c:otherwise>${pod.mediaType eq 'video' ? '🎬' : '🎙️'}</c:otherwise>
                            </c:choose>
                        </div>

                        <div class="row-info">
                            <div class="row-title">
                                ${pod.mediaType eq 'video' ? '🎬' : '🎙️'}
                                <span id="pod-title-${pod.id}" style="overflow-wrap:break-word;word-break:break-word;max-width:260px;">${pod.title}</span>
                                <span class="badge badge-${pod.status}" id="badge-${pod.id}">${pod.status}</span>
                                <span class="badge badge-${pod.mediaType}">${pod.mediaType eq 'video' ? 'Video' : 'Audio'}</span>
                            </div>
                            <div class="row-meta">
                                <div class="row-meta-item"><i class="fa-solid fa-user"></i>
                                    <c:choose>
                                        <c:when test="${not empty pod.authorName}">${pod.authorName}</c:when>
                                        <c:otherwise>Unknown</c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="row-meta-item"><i class="fa-regular fa-calendar"></i>
                                    <fmt:formatDate value="${pod.createdAt}" pattern="MMM dd, yyyy"/>
                                </div>
                                <div class="row-meta-item">
                                    <i class="${pod.mediaType eq 'video' ? 'fa-solid fa-play' : 'fa-solid fa-headphones'}"></i>
                                    ${pod.views} plays
                                </div>
                                <c:if test="${not empty pod.category}">
                                    <div class="row-meta-item"><i class="fa-solid fa-tag"></i> ${pod.category}</div>
                                </c:if>
                            </div>
                        </div>

                        <div class="row-actions">
                            <%-- View detail --%>
                            <button class="btn-act btn-view"
                                    onclick="viewDetail('${fn:escapeXml(pod.title)}','${fn:escapeXml(pod.description)}','${pageContext.request.contextPath}/${pod.coverImage}','${pageContext.request.contextPath}/${pod.filePath}','${pod.authorName}','${pod.views}','${pod.category}','${pod.mediaType}')">
                                <i class="fa-solid fa-eye"></i> View
                            </button>

                            <%-- Preview player (audio or video) --%>
                            <button class="btn-act btn-preview"
                                    onclick="previewPod('${pod.id}','${fn:escapeXml(pod.title)}','${pod.authorName}','${pageContext.request.contextPath}/${pod.filePath}','${pageContext.request.contextPath}/${pod.coverImage}','${pod.mediaType}')">
                                <i class="fa-solid fa-play"></i> Preview
                            </button>

                            <%-- Edit --%>
                            <a href="${pageContext.request.contextPath}/admin/edit-podcast?id=${pod.id}" class="btn-act btn-edit-a">
                                <i class="fa-solid fa-pen"></i> Edit
                            </a>

                            <%-- Approve --%>
                            <c:if test="${pod.status eq 'pending'}">
                                <button class="btn-act btn-approve" id="approve-${pod.id}" onclick="updateStatus(${pod.id},'approved')">
                                    <i class="fa-solid fa-check"></i> Approve
                                </button>
                            </c:if>

                            <%-- Reject --%>
                            <c:if test="${pod.status eq 'pending' || pod.status eq 'approved'}">
                                <button class="btn-act btn-reject" id="reject-${pod.id}" onclick="updateStatus(${pod.id},'rejected')">
                                    <i class="fa-solid fa-xmark"></i> Reject
                                </button>
                            </c:if>

                            <button class="btn-act btn-delete" onclick="confirmDelete(${pod.id})">
                                <i class="fa-solid fa-trash"></i>
                            </button>
                        </div>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<!-- View Detail Modal -->
<div class="modal-overlay" id="viewOverlay">
    <div class="modal-box">
        <button class="modal-close" onclick="closeView()"><i class="fa-solid fa-xmark"></i></button>
        <img id="viewCoverImg" class="view-cover" src="" alt="" style="display:none;">
        <div class="view-title" id="viewTitle">—</div>
        <div class="view-meta">
            <span><i class="fa-solid fa-user"></i> <span id="viewAuthor">—</span></span>
            <span><i id="viewPlaysIcon" class="fa-solid fa-headphones"></i> <span id="viewViews">0</span> plays</span>
            <span><i class="fa-solid fa-tag"></i> <span id="viewCategory">—</span></span>
            <span id="viewMediaBadge"></span>
        </div>
        <div class="view-desc" id="viewDesc">—</div>
        <a id="viewDownloadBtn" href="#" class="download-btn" download>
            <i class="fa-solid fa-download"></i> <span id="viewDownloadLabel">Download</span>
        </a>
    </div>
</div>

<!-- Preview Player Modal (Audio + Video) -->
<div class="modal-overlay" id="previewOverlay">
    <div class="modal-box" style="text-align:center;">
        <button class="modal-close" onclick="closePreview()"><i class="fa-solid fa-xmark"></i></button>
        <div class="player-cover-wrap">
            <img id="previewCover" src="" alt="" onerror="this.style.display='none';document.getElementById('previewIcon').style.display='block'">
            <i class="fa-solid fa-podcast" id="previewIcon" style="display:none;"></i>
        </div>
        <div class="player-title"  id="previewTitle">—</div>
        <div class="player-author" id="previewAuthor">by —</div>

        <%-- Audio player --%>
        <audio style="width:100%;" id="previewAudio" controls>
            <source id="previewAudioSrc" src="" type="audio/mpeg">
        </audio>

        <%-- Video player (hidden until a video podcast is opened) --%>
        <video id="previewVideo" controls>
            <source id="previewVideoSrc" src="" type="video/mp4">
        </video>
    </div>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';
    let _activeStatus = 'all';
    let _adminOnly    = false;
    const _myName     = '${sessionScope.user.fullName}';

    function filterCards(status, btn) {
        if (status !== null) {
            _activeStatus = status;
            document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
            if (btn) btn.classList.add('active');
        }
        const cat = document.getElementById('catFilter').value.trim();
        document.querySelectorAll('.pod-row').forEach(row => {
            const statusMatch = _activeStatus === 'all' || row.dataset.status === _activeStatus;
            const catMatch    = !cat || (row.dataset.category || '').toLowerCase() === cat.toLowerCase();
            const adminMatch  = !_adminOnly || row.dataset.author === _myName;
            row.classList.toggle('hidden', !(statusMatch && catMatch && adminMatch));
        });
    }
    function toggleAdminFilter() {
        _adminOnly = !_adminOnly;
        document.getElementById('adminToggleBtn').classList.toggle('active', _adminOnly);
        filterCards(null, null);
    }

    function viewDetail(title, desc, cover, file, author, views, category, mediaType) {
        document.getElementById('viewTitle').textContent    = title;
        document.getElementById('viewDesc').innerHTML        = desc || 'No description provided.';
        document.getElementById('viewAuthor').textContent   = author || 'Unknown';
        document.getElementById('viewViews').textContent    = views || 0;
        document.getElementById('viewCategory').textContent = category || '—';
        document.getElementById('viewDownloadBtn').href     = file;
        document.getElementById('viewDownloadLabel').textContent =
            mediaType === 'video' ? 'Download Video' : 'Download Audio';

        const playsIcon = document.getElementById('viewPlaysIcon');
        playsIcon.className = mediaType === 'video' ? 'fa-solid fa-play' : 'fa-solid fa-headphones';

        const badge = document.getElementById('viewMediaBadge');
        badge.innerHTML = '<span class="badge badge-' + mediaType + '">' +
            (mediaType === 'video' ? '🎬 Video' : '🎵 Audio') + '</span>';

        const img = document.getElementById('viewCoverImg');
        if (cover && cover.length > 10 && !cover.endsWith('/')) {
            img.src = cover; img.style.display = 'block';
        } else { img.style.display = 'none'; }
        document.getElementById('viewOverlay').classList.add('open');
    }
    function closeView() { document.getElementById('viewOverlay').classList.remove('open'); }

    function previewPod(id, title, author, src, cover, mediaType) {
        document.getElementById('previewTitle').textContent  = title;
        document.getElementById('previewAuthor').textContent = 'by ' + (author || 'Unknown');

        const img  = document.getElementById('previewCover');
        const icon = document.getElementById('previewIcon');
        if (cover && cover.length > 10 && !cover.endsWith('/')) {
            img.src = cover; img.style.display = 'block'; icon.style.display = 'none';
        } else { img.style.display = 'none'; icon.style.display = 'block'; }

        const audio = document.getElementById('previewAudio');
        const video = document.getElementById('previewVideo');

        if (mediaType === 'video') {
            audio.style.display = 'none';
            audio.pause();
            video.style.display = 'block';
            document.getElementById('previewVideoSrc').src = src;
            video.load();
        } else {
            video.style.display = 'none';
            video.pause();
            audio.style.display = 'block';
            document.getElementById('previewAudioSrc').src = src;
            audio.load();
        }
        document.getElementById('previewOverlay').classList.add('open');
    }
    function closePreview() {
        document.getElementById('previewAudio').pause();
        document.getElementById('previewVideo').pause();
        document.getElementById('previewOverlay').classList.remove('open');
    }

    function updateStatus(id, status) {
        fetch(CTX + '/admin/update-podcast-status', {
            method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'id=' + id + '&status=' + status
        }).then(r => r.text()).then(res => {
            if (res === 'success') {
                const row   = document.getElementById('row-' + id);
                const badge = document.getElementById('badge-' + id);
                badge.textContent = status;
                badge.className   = 'badge badge-' + status;
                row.dataset.status = status;

                const actions = row.querySelector('.row-actions');
                ['approve-'+id,'reject-'+id].forEach(bid => { const el = document.getElementById(bid); if(el) el.remove(); });
                const editBtn = actions.querySelector('.btn-edit-a');

                if (status === 'approved') {
                    const rBtn = document.createElement('button');
                    rBtn.className = 'btn-act btn-reject'; rBtn.id = 'reject-' + id;
                    rBtn.innerHTML = '<i class="fa-solid fa-xmark"></i> Reject';
                    rBtn.onclick = () => updateStatus(id, 'rejected');
                    editBtn.insertAdjacentElement('afterend', rBtn);
                } else if (status === 'pending') {
                    const aBtn = document.createElement('button');
                    aBtn.className = 'btn-act btn-approve'; aBtn.id = 'approve-' + id;
                    aBtn.innerHTML = '<i class="fa-solid fa-check"></i> Approve';
                    aBtn.onclick = () => updateStatus(id, 'approved');
                    editBtn.insertAdjacentElement('afterend', aBtn);
                }
                Swal.fire({ icon:'success', title: status==='approved' ? '✅ Approved!' : '❌ Rejected!', timer:1800, showConfirmButton:false });
            }
        });
    }

    function approveAllPending() {
        Swal.fire({
            title:'Approve All Pending?', text:'This will approve all pending podcasts.',
            icon:'question', showCancelButton:true, confirmButtonColor:'#22c55e', confirmButtonText:'Yes, Approve All'
        }).then(r => {
            if (!r.isConfirmed) return;
            document.querySelectorAll('.pod-row[data-status="pending"]').forEach(row => {
                updateStatus(row.id.replace('row-',''), 'approved');
            });
        });
    }

    function confirmDelete(id) {
        Swal.fire({
            title:'Delete Podcast?', text:'This cannot be undone.',
            icon:'warning', showCancelButton:true, confirmButtonColor:'#ef4444', confirmButtonText:'Delete'
        }).then(r => {
            if (r.isConfirmed) {
                fetch(CTX + '/author/delete-podcast', {
                    method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'id='+id
                }).then(r => r.text()).then(data => {
                    if (data === 'success') { document.getElementById('row-'+id).remove(); Swal.fire('Deleted!','','success'); }
                });
            }
        });
    }

    [document.getElementById('viewOverlay'), document.getElementById('previewOverlay')].forEach(overlay => {
        overlay.addEventListener('click', function(e) { if (e.target === this) { closeView(); closePreview(); } });
    });
</script>
</body>
</html>
