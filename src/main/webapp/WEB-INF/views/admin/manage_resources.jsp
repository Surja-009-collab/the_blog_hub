<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Resources - Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box;  }
        body { display:flex; min-height:100vh; background:#f1f5f9; font-family:'Sora',sans-serif;6}
        .main { flex:1; padding:36px 40px 60px; overflow-y:auto; }

        .header { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:24px; flex-wrap:wrap; gap:14px; }
        .header h1 { font-size:28px; font-weight:700; color:#0f172a; }
        .header p  { color:#64748b; font-size:14px; margin-top:4px; }
        .header-btns { display:flex; gap:10px; flex-wrap:wrap; }

        .btn-add {
            display:inline-flex; align-items:center; gap:7px;
            background:#334155; color:white; padding:11px 20px;
            border-radius:11px; text-decoration:none; font-weight:600; font-size:14px;
            transition:0.2s; border:none; cursor:pointer; font-family:'Poppins',sans-serif; white-space:nowrap;
        }
        .btn-add:hover { background:#1e293b; }
        .btn-approve-all {
            display:inline-flex; align-items:center; gap:7px;
            background:#16a34a; color:white; padding:11px 20px;
            border-radius:11px; font-weight:600; font-size:14px;
            border:none; cursor:pointer; font-family:'Poppins',sans-serif; transition:0.2s; white-space:nowrap;
        }
        .btn-approve-all:hover { background:#15803d; }
        .btn-approve-all:disabled { background:#86efac; cursor:not-allowed; }

        /* Stats */
        .stats-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:16px; margin-bottom:22px; }
        .stat-box { background:white; padding:18px 20px; border-radius:14px; border:1px solid #e2e8f0; }
        .stat-box h4 { font-size:12px; color:#64748b; font-weight:600; }
        .stat-box h2 { font-size:22px; font-weight:700; margin-top:6px; }

        /* Filter area */
        .filter-area { display:flex; align-items:center; gap:10px; margin-bottom:18px; flex-wrap:wrap; }
        .tab-bar { display:flex; gap:8px; flex-wrap:wrap; }
        .tab { padding:8px 18px; border-radius:30px; border:1.5px solid #e2e8f0; background:white; cursor:pointer; font-size:12px; font-weight:600; color:#64748b; transition:0.2s; font-family:'Poppins',sans-serif; }
        .tab.active { background:#334155; color:white; border-color:#334155; }
        .admin-filter-wrap { margin-left:auto; display:flex; align-items:center; gap:8px; }
        .admin-toggle { display:flex; align-items:center; gap:7px; padding:8px 14px; border-radius:10px; border:1.5px solid #e2e8f0; background:white; cursor:pointer; font-size:12px; font-weight:600; color:#64748b; font-family:'Poppins',sans-serif; transition:0.2s; }
        .admin-toggle.active { background:#eff6ff; border-color:#3b82f6; color:#2563eb; }

        /* Resource card — same design as manage_blogs */
        .res-card {
            background:white; padding:20px 24px; border-radius:16px;
            border:1px solid #e2e8f0; margin-bottom:12px;
            display:flex; align-items:flex-start; gap:16px;
            box-shadow:0 2px 8px rgba(0,0,0,0.03); transition:0.2s;
        }
        .res-card:hover { border-color:#93c5fd; }
        .res-card.hidden { display:none !important; }

        .res-thumb {
            width:70px; height:56px; border-radius:10px; object-fit:cover;
            flex-shrink:0; border:1px solid #e2e8f0;
        }
        .res-thumb-ph {
            width:70px; height:56px; border-radius:10px; flex-shrink:0;
            background:linear-gradient(135deg,#dbeafe,#ede9fe);
            display:flex; align-items:center; justify-content:center; font-size:22px;
        }
        .res-info { flex:1; min-width:0; }
        .res-info h3 { font-size:15px; color:#0f172a; margin-bottom:6px; display:flex; align-items:flex-start; gap:8px; flex-wrap:wrap; overflow-wrap:break-word; word-break:break-word; }
        .meta { display:flex; gap:14px; font-size:12px; color:#64748b; flex-wrap:wrap; }

        /* Badges */
        .status-badge { padding:3px 10px; border-radius:20px; font-size:10px; font-weight:800; text-transform:uppercase; }
        .badge-approved { background:#dcfce7; color:#15803d; }
        .badge-pending  { background:#fef9c3; color:#854d0e; }
        .badge-draft    { background:#f1f5f9; color:#64748b; }
        .badge-rejected { background:#fee2e2; color:#b91c1c; }
        .type-badge { padding:3px 9px; border-radius:8px; font-size:10px; font-weight:800; text-transform:uppercase; }
        .tbadge-pdf    { background:#fee2e2; color:#b91c1c; }
        .tbadge-doc    { background:#eff6ff; color:#1d4ed8; }
        .tbadge-link   { background:#dcfce7; color:#15803d; }
        .tbadge-ebook  { background:#fef3c7; color:#b45309; }
        .tbadge-course { background:#ede9fe; color:#7c3aed; }
        .tbadge-tool   { background:#f1f5f9; color:#475569; }
        .admin-badge { padding:2px 8px; border-radius:8px; font-size:10px; font-weight:700; background:#eff6ff; color:#1d4ed8; border:1px solid #bfdbfe; }

        /* Actions */
        .actions { display:flex; gap:7px; flex-shrink:0; align-items:center; flex-wrap:wrap; }
        .btn-act { padding:7px 13px; border-radius:9px; border:none; cursor:pointer; font-size:12px; font-weight:600; transition:0.2s; white-space:nowrap; font-family:'Poppins',sans-serif; }
        .btn-view    { background:#e0f2fe; color:#0369a1; }
        .btn-view:hover    { background:#0369a1; color:white; }
        .btn-edit    { background:#fef3c7; color:#b45309; }
        .btn-edit:hover    { background:#d97706; color:white; }
        .btn-approve { background:#dcfce7; color:#15803d; }
        .btn-approve:hover { background:#16a34a; color:white; }
        .btn-reject  { background:#fee2e2; color:#b91c1c; }
        .btn-reject:hover  { background:#dc2626; color:white; }
        .btn-del { background:#f1f5f9; color:#64748b; border:1px solid #e2e8f0; }
        .btn-del:hover { background:#fee2e2; border-color:#ef4444; color:#b91c1c; }

        /* Checkbox for bulk select */
        .res-select { width:18px; height:18px; cursor:pointer; flex-shrink:0; margin-top:4px; accent-color:#3b82f6; }

        .empty { text-align:center; padding:60px; color:#94a3b8; }

        /* View modal */
        .modal-overlay { display:none; position:fixed; inset:0; background:rgba(15,23,42,0.6); z-index:9000; align-items:center; justify-content:center; backdrop-filter:blur(4px); }
        .modal-overlay.open { display:flex; }
        .modal-box { background:white; border-radius:22px; padding:36px; width:94%; max-width:820px; max-height:88vh; overflow-y:auto; position:relative; }
        .modal-close { position:absolute; top:16px; right:18px; background:#f1f5f9; border:none; border-radius:8px; width:32px; height:32px; font-size:16px; cursor:pointer; color:#475569; }
        .modal-close:hover { background:#fee2e2; color:#b91c1c; }
        .modal-thumb { width:100%; max-height:280px; object-fit:cover; border-radius:14px; margin-bottom:20px; display:block; }
        .modal-title { font-size:20px; font-weight:700; margin-bottom:10px; color:#0f172a; }
        .modal-meta  { font-size:13px; color:#64748b; margin-bottom:14px; display:flex; gap:16px; flex-wrap:wrap; }
        .modal-desc  { font-size:14px; line-height:1.8; color:#374151; border-top:1px solid #f1f5f9; padding-top:16px; }

        /* Viewer */
        .viewer-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.7); z-index:9999; align-items:center; justify-content:center; }
        .viewer-overlay.open { display:flex; }
        .viewer-box { background:#1e293b; border-radius:16px; padding:18px; width:95%; max-width:920px; height:86vh; display:flex; flex-direction:column; }
        .viewer-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:12px; color:white; }
        .viewer-close { background:rgba(255,255,255,0.15); border:none; color:white; width:32px; height:32px; border-radius:8px; cursor:pointer; font-size:18px; }
        .viewer-frame { flex:1; border:none; border-radius:10px; background:white; }

        @media(max-width:900px) { .stats-grid { grid-template-columns:repeat(2,1fr); } .main { padding:20px 16px; } }
        @media(max-width:600px) { .res-card { flex-direction:column; } .actions { flex-wrap:wrap; } }
        /* Category dropdown */
.cat-select {
    padding:8px 14px; border-radius:30px; border:1.5px solid #e2e8f0;
    background:white; font-size:13px; font-weight:600; color:#0f172a;
    font-family:'Sora',sans-serif; cursor:pointer; outline:none; transition:0.2s;
    appearance:none; background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%230f172a' stroke-width='2.5'%3E%3Cpolyline points='6 9 12 15 18 9'/%3E%3C/svg%3E");
    background-repeat:no-repeat; background-position:right 12px center; padding-right:32px;
}
.cat-select:focus { border-color:#334155; }
    </style>
</head>
<body>
<jsp:include page="sidebar.jsp" />

<div class="main">

    <div class="header">
        <div>
            <h1>Manage Resources</h1>
            <p>Review, approve, reject, edit and publish resources.</p>
        </div>
        <div class="header-btns">
            <button class="btn-approve-all" id="approveAllBtn" onclick="approveAllPending()">
                <i class="fa-solid fa-check-double"></i> Approve All Pending
            </button>
            <a href="${pageContext.request.contextPath}/admin/upload-resource" class="btn-add">
                <i class="fa-solid fa-upload"></i> Upload Resource
            </a>
        </div>
    </div>

    <!-- Stats -->
    <div class="stats-grid">
        <div class="stat-box">
            <h4>Total Resources</h4>
            <h2>${fn:length(resourceList)}</h2>
        </div>
        <div class="stat-box">
            <h4>⏳ Pending</h4>
            <h2 style="color:#d97706;" id="statPending">
                <c:set var="pc" value="0"/>
                <c:forEach items="${resourceList}" var="r"><c:if test="${r.status eq 'pending'}"><c:set var="pc" value="${pc+1}"/></c:if></c:forEach>
                ${pc}
            </h2>
        </div>
        <div class="stat-box">
            <h4>✅ Approved</h4>
            <h2 style="color:#16a34a;" id="statApproved">
                <c:set var="ac" value="0"/>
                <c:forEach items="${resourceList}" var="r"><c:if test="${r.status eq 'approved'}"><c:set var="ac" value="${ac+1}"/></c:if></c:forEach>
                ${ac}
            </h2>
        </div>
        <div class="stat-box">
            <h4>Total Downloads</h4>
            <h2 id="statDownloads">
                <c:set var="dl" value="0"/>
                <c:forEach items="${resourceList}" var="r"><c:set var="dl" value="${dl + r.downloads}"/></c:forEach>
                ${dl}
            </h2>
        </div>
    </div>

    <!-- Filter area -->
<!-- manage_resources.jsp — replace the entire filter-area div -->
<div class="filter-area">
    <div class="tab-bar">
        <button class="tab active" onclick="filterCards('all',this)">All</button>
        <button class="tab" onclick="filterCards('pending',this)">⏳ Pending</button>
        <button class="tab" onclick="filterCards('approved',this)">✅ Approved</button>
        <button class="tab" onclick="filterCards('draft',this)">📝 Draft</button>
        <button class="tab" onclick="filterCards('rejected',this)">❌ Rejected</button>
    </div>
    <div class="admin-filter-wrap">
        <select class="cat-select" id="typeFilter" onchange="filterCards(null,null)">
            <option value="">All Types</option>
            <option>PDF</option>
            <option>DOC</option>
            <option>Ebook</option>
            <option>Course</option>
            <option>Link</option>
            <option>Tool</option>
        </select>
        <button class="admin-toggle" id="myToggleBtn" onclick="toggleMyFilter()">
            <i class="fa-regular fa-user"></i> My Resources Only
        </button>
    </div>
</div>

    <!-- Resource list -->
    <c:choose>
        <c:when test="${empty resourceList}">
            <div class="empty">📂 No resources yet.</div>
        </c:when>
        <c:otherwise>
            <c:forEach items="${resourceList}" var="res">
            <div class="res-card"
                 id="res-${res.id}"
                 data-status="${res.status}"
                 data-author="${res.authorName}"
                 data-type="${res.type}">
                <!-- Thumbnail -->
                <c:choose>
                    <c:when test="${not empty res.coverImage and res.coverImage ne ''}">
                        <img class="res-thumb"
                             src="${pageContext.request.contextPath}/${res.coverImage}"
                             alt="${res.title}"
                             onerror="this.outerHTML='<div class=\'res-thumb-ph\'>📄</div>'">
                    </c:when>
                    <c:otherwise>
                        <div class="res-thumb-ph">
                            <c:choose>
                                <c:when test="${res.type eq 'PDF'}">📄</c:when>
                                <c:when test="${res.type eq 'DOC'}">📝</c:when>
                                <c:when test="${res.type eq 'Link'}">🔗</c:when>
                                <c:when test="${res.type eq 'Ebook'}">📚</c:when>
                                <c:when test="${res.type eq 'Course'}">🎓</c:when>
                                <c:when test="${res.type eq 'Tool'}">🛠️</c:when>
                                <c:otherwise>📁</c:otherwise>
                            </c:choose>
                        </div>
                    </c:otherwise>
                </c:choose>

                <div class="res-info">
                    <h3>
                        ${res.title}
                        <span class="type-badge tbadge-${fn:toLowerCase(res.type)}">${res.type}</span>
                        <span class="status-badge badge-${res.status}" id="badge-${res.id}">${res.status}</span>
                        <c:if test="${res.authorName eq sessionScope.fullName or res.userId eq sessionScope.userId}">
                            <span class="admin-badge">My Resource</span>
                        </c:if>
                    </h3>
                    <div class="meta">
                        <span><i class="fa-regular fa-user"></i> ${not empty res.authorName ? res.authorName : 'Unknown'}</span>
                        <span><i class="fa-regular fa-calendar"></i> <fmt:formatDate value="${res.createdAt}" pattern="MMM dd, yyyy"/></span>
                        <span>👁️ ${res.visibility}</span>
                        <c:if test="${res.downloads > 0}">
                            <span>⬇️ ${res.downloads}</span>
                        </c:if>
                    </div>
                </div>

                <div class="actions" id="actions-${res.id}">
                    <!-- View description -->
                    <button class="btn-act btn-view"
                            onclick="viewResource(${res.id},'${fn:escapeXml(res.title)}','${fn:escapeXml(res.description)}','${res.authorName}','${res.status}','${res.type}','${not empty res.coverImage ? res.coverImage : ""}','${not empty res.filePath ? res.filePath : res.externalUrl}')">
                        <i class="fa-regular fa-eye"></i> View
                    </button>
                    <!-- Edit -->
                    <a href="${pageContext.request.contextPath}/admin/edit-resource?id=${res.id}"
                       class="btn-act btn-edit">
                        <i class="fa-regular fa-pen-to-square"></i> Edit
                    </a>
                    <!-- Approve -->
                    <c:if test="${res.status eq 'pending' or res.status eq 'draft'}">
                        <button class="btn-act btn-approve"
                                id="approve-${res.id}"
                                onclick="updateStatus(${res.id},'approved',this)">
                            <i class="fa-solid fa-check"></i> Approve
                        </button>
                    </c:if>
                    <!-- Reject -->
                    <c:if test="${res.status eq 'pending' or res.status eq 'approved'}">
                        <button class="btn-act btn-reject"
                                id="reject-${res.id}"
                                onclick="updateStatus(${res.id},'rejected',this)">
                            <i class="fa-solid fa-xmark"></i> Reject
                        </button>
                    </c:if>
                    <!-- Delete -->
                    <button class="btn-act btn-del" onclick="deleteResource(${res.id})">
                        <i class="fa-regular fa-trash-can"></i>
                    </button>
                </div>
            </div>
            </c:forEach>
        </c:otherwise>
    </c:choose>
</div>

<!-- View Modal -->
<div id="viewModal" class="modal-overlay">
    <div class="modal-box">
        <button class="modal-close" onclick="closeViewModal()">✕</button>
        <img id="modalThumb" class="modal-thumb" src="" alt="" style="display:none;" onerror="this.style.display='none'">
        <div class="modal-title" id="modalTitle"></div>
        <div class="modal-meta"  id="modalMeta"></div>
        <div class="modal-desc"  id="modalDesc"></div>
        <div style="margin-top:16px;" id="modalActions"></div>
    </div>
</div>

<!-- File Viewer -->
<div id="viewerOverlay" class="viewer-overlay">
    <div class="viewer-box">
        <div class="viewer-header">
            <h3 id="viewerTitle">Resource</h3>
            <button class="viewer-close" onclick="closeViewer()">✕</button>
        </div>
        <iframe id="viewerFrame" class="viewer-frame" src="" allowfullscreen></iframe>
    </div>
</div>

<script>
    const CTX      = '${pageContext.request.contextPath}';
    const MY_EMAIL = '${sessionScope.userEmail}';
 // manage_resources.jsp — replace filterCards
   // ✅ CORRECT VERSION
let _activeStatus = 'all';
let _myOnly       = false;
const _myName     = '${sessionScope.user.fullName}'; // Fixed: reads from user object

function filterCards(status, btn) {
    if (status !== null) {
        _activeStatus = status;
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        if (btn) btn.classList.add('active');
    }
    const type = document.getElementById('typeFilter').value.trim();
    document.querySelectorAll('.res-card').forEach(card => {
        const statusMatch = _activeStatus === 'all' || card.dataset.status === _activeStatus;
        const typeMatch   = !type || (card.dataset.type || '').toLowerCase() === type.toLowerCase(); // case-insensitive fix
        const myMatch     = !_myOnly || card.dataset.author === _myName;
        card.classList.toggle('hidden', !(statusMatch && typeMatch && myMatch));
    });
}
function toggleMyFilter() {
    _myOnly = !_myOnly;
    document.getElementById('myToggleBtn').classList.toggle('active', _myOnly);
    filterCards(null, null);
}
// DELETE the old applyFilters() function entirely

    // ── Update status ─────────────────────────────────────────────────
    function updateStatus(id, status, btn) {
        Swal.fire({
            title: (status==='approved'?'Approve':'Reject') + ' this resource?',
            icon:'question', showCancelButton:true,
            confirmButtonColor: status==='approved' ? '#16a34a' : '#dc2626',
            confirmButtonText: 'Yes, ' + (status==='approved'?'Approve':'Reject')
        }).then(r => {
            if (!r.isConfirmed) return;
            doStatusUpdate(id, status);
        });
    }
    function doStatusUpdate(id, status) {
        fetch(CTX + '/admin/update-resource-status', {
            method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'id=' + id + '&status=' + status
        }).then(r => r.text()).then(data => {
            if (data === 'success') {
                const card  = document.getElementById('res-' + id);
                const badge = document.getElementById('badge-' + id);
                badge.textContent   = status;
                badge.className     = 'status-badge badge-' + status;
                card.dataset.status = status;
                rebuildActions(id, status);
                updateStats();
                Swal.fire({ icon:'success', title: status==='approved' ? '✅ Approved!' : '❌ Rejected', timer:1800, showConfirmButton:false });
            } else { Swal.fire('Error','Update failed.','error'); }
        });
    }
    function rebuildActions(id, status) {
        const actDiv = document.getElementById('actions-' + id);
        let html = `<button class="btn-act btn-view" onclick="viewResourceById(${id})"><i class="fa-regular fa-eye"></i> View</button>
                    <a href="${CTX}/admin/edit-resource?id=${id}" class="btn-act btn-edit"><i class="fa-regular fa-pen-to-square"></i> Edit</a>`;
        if (status === 'pending' || status === 'draft')
            html += `<button class="btn-act btn-approve" onclick="updateStatus(${id},'approved',this)"><i class="fa-solid fa-check"></i> Approve</button>`;
        if (status === 'pending' || status === 'approved')
            html += `<button class="btn-act btn-reject" onclick="updateStatus(${id},'rejected',this)"><i class="fa-solid fa-xmark"></i> Reject</button>`;
        html += `<button class="btn-act btn-del" onclick="deleteResource(${id})"><i class="fa-regular fa-trash-can"></i></button>`;
        actDiv.innerHTML = html;
    }

    // ── Approve ALL pending ───────────────────────────────────────────
    function approveAllPending() {
        const pending = document.querySelectorAll('.res-card[data-status="pending"]');
        if (pending.length === 0) { Swal.fire('No Pending','No pending resources.','info'); return; }
        Swal.fire({
            title: 'Approve all ' + pending.length + ' pending?',
            text: 'All pending resources will be published immediately.',
            icon:'question', showCancelButton:true,
            confirmButtonColor:'#16a34a', confirmButtonText:'Yes, Approve All!'
        }).then(r => {
            if (!r.isConfirmed) return;
            const btn = document.getElementById('approveAllBtn');
            btn.disabled = true; btn.textContent = '⏳ Approving...';
            const ids = Array.from(pending).map(c => c.id.replace('res-',''));
            let done = 0;
            ids.forEach(id => {
                fetch(CTX + '/admin/update-resource-status', {
                    method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
                    body:'id=' + id + '&status=approved'
                }).then(r => r.text()).then(data => {
                    if (data === 'success') {
                        const card = document.getElementById('res-' + id);
                        const badge = document.getElementById('badge-' + id);
                        badge.textContent = 'approved'; badge.className = 'status-badge badge-approved';
                        card.dataset.status = 'approved';
                        rebuildActions(id, 'approved');
                    }
                    done++;
                    if (done === ids.length) {
                        btn.disabled = false;
                        btn.innerHTML = '<i class="fa-solid fa-check-double"></i> Approve All Pending';
                        updateStats();
                        Swal.fire({icon:'success', title:'✅ All Approved!', text: done + ' resources are now live.', timer:2200, showConfirmButton:false});
                    }
                });
            });
        });
    }

    // ── Stats update ──────────────────────────────────────────────────
    function updateStats() {
        let pending = 0, approved = 0;
        document.querySelectorAll('.res-card').forEach(c => {
            if (c.dataset.status === 'pending')  pending++;
            if (c.dataset.status === 'approved') approved++;
        });
        document.getElementById('statPending').textContent  = pending;
        document.getElementById('statApproved').textContent = approved;
    }

    // ── View Modal ────────────────────────────────────────────────────
    function viewResource(id, title, desc, author, status, type, thumb, fileUrl) {
        document.getElementById('modalTitle').textContent = title;
        document.getElementById('modalDesc').innerHTML  = desc || '(No description)';
        document.getElementById('modalMeta').innerHTML =
            '<span>✍️ ' + author + '</span>' +
            '<span>🗂️ ' + type + '</span>' +
            '<span><span class="status-badge badge-' + status + '">' + status + '</span></span>';
        const img = document.getElementById('modalThumb');
        if (thumb && thumb !== '') { img.src = CTX + '/' + thumb; img.style.display='block'; }
        else { img.style.display='none'; }

        const actDiv = document.getElementById('modalActions');
        if (fileUrl && fileUrl !== '') {
            const ext = fileUrl.split('.').pop().toLowerCase();
            if (['pdf','doc','docx'].includes(ext)) {
                actDiv.innerHTML = '<button class="btn-act btn-view" style="padding:10px 20px;" onclick="openViewer(\'' + CTX + '/' + fileUrl + '\',\'' + title + '\')">' +
                    '<i class="fa-regular fa-eye"></i> View File</button>' +
                    '<a href="' + CTX + '/' + fileUrl + '" target="_blank" class="btn-act btn-approve" style="padding:10px 20px;margin-left:8px;text-decoration:none;">⬇️ Download</a>';
            } else if (fileUrl.startsWith('http')) {
                actDiv.innerHTML = '<a href="' + fileUrl + '" target="_blank" class="btn-act btn-view" style="padding:10px 20px;text-decoration:none;">↗ Open Link</a>';
            } else { actDiv.innerHTML = ''; }
        } else { actDiv.innerHTML = ''; }

        document.getElementById('viewModal').classList.add('open');
    }
    function closeViewModal() { document.getElementById('viewModal').classList.remove('open'); }
    document.getElementById('viewModal').addEventListener('click', function(e) { if(e.target===this) closeViewModal(); });

    // ── File Viewer ───────────────────────────────────────────────────
    function openViewer(url, title) {
        document.getElementById('viewerTitle').textContent = title;
        const ext = url.split('.').pop().toLowerCase();
        const frame = document.getElementById('viewerFrame');
        frame.src = (ext==='pdf') ? url :
                    (ext==='doc'||ext==='docx') ? 'https://docs.google.com/gview?url=' + encodeURIComponent(window.location.origin + url) + '&embedded=true' : url;
        document.getElementById('viewerOverlay').classList.add('open');
        closeViewModal();
    }
    function closeViewer() { document.getElementById('viewerFrame').src=''; document.getElementById('viewerOverlay').classList.remove('open'); }
    document.getElementById('viewerOverlay').addEventListener('click', function(e) { if(e.target===this) closeViewer(); });

    // ── Delete ────────────────────────────────────────────────────────
    function deleteResource(id) {
        Swal.fire({ title:'Delete this resource?', text:'Cannot be undone!', icon:'warning',
                    showCancelButton:true, confirmButtonColor:'#ef4444', confirmButtonText:'Delete!'
        }).then(r => {
            if (!r.isConfirmed) return;
            fetch(CTX + '/admin/delete-resource', {
                method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'id='+id
            }).then(r => r.text()).then(d => {
                if (d === 'success') { document.getElementById('res-' + id).remove(); Swal.fire('Deleted!','','success'); }
                else Swal.fire('Error','Delete failed.','error');
            });
        });
    }
</script>
</body>
</html>
