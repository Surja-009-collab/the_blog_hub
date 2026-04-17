<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Blogs - Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box;  }
        body { display:flex; min-height:100vh; background:#f1f5f9; color:#1e293b; font-family:'Sora',sans-serif;}
        .main { flex:1; padding:36px 40px 60px; overflow-y:auto; }

        /* ── Header ── */
        .header { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:24px; flex-wrap:wrap; gap:14px; }
        .header h1 { font-size:clamp(22px,2.5vw,28px); color:#0f172a; font-weight:700; }
        .header p  { color:#64748b; margin-top:4px; font-size:14px; }
        .header-btns { display:flex; gap:10px; flex-wrap:wrap; }
        .btn-new {
            display:inline-flex; align-items:center; gap:7px;
            background:#334155; color:white; padding:11px 20px;
            border-radius:11px; text-decoration:none; font-weight:600; font-size:14px;
            transition:0.2s; white-space:nowrap;
        }
        .btn-new:hover { background:#1e293b; }
        .btn-approve-all {
            display:inline-flex; align-items:center; gap:7px;
            background:#16a34a; color:white; padding:11px 20px;
            border-radius:11px; font-weight:600; font-size:14px;
            border:none; cursor:pointer; font-family:'Poppins',sans-serif;
            transition:0.2s; white-space:nowrap;
        }
        .btn-approve-all:hover { background:#15803d; }
        .btn-approve-all:disabled { background:#86efac; cursor:not-allowed; }

        /* ── Stats ── */
        .stats-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:16px; margin-bottom:22px; }
        .stat-box { background:white; padding:18px 20px; border-radius:14px; border:1px solid #e2e8f0; }
        .stat-box h4 { font-size:12px; color:#64748b; font-weight:600; margin-bottom:6px; }
        .stat-box h2 { font-size:22px; font-weight:700; color:#0f172a; }

        /* ── Filter area ── */
        .filter-area {
            display:flex; align-items:center; gap:10px; margin-bottom:18px; flex-wrap:wrap;
        }
        .tab-bar { display:flex; gap:8px; flex-wrap:wrap; }
        .tab {
            padding:8px 18px; border-radius:30px; border:1.5px solid #e2e8f0;
            background:white; cursor:pointer; font-size:12px; font-weight:600;
            color:#64748b; transition:0.2s;
        }
        .tab.active { background:#334155; color:white; border-color:#334155; }
        .tab:hover:not(.active) { border-color:#94a3b8; }

        /* Admin-only filter toggle */
        .admin-filter-wrap {
            margin-left:auto; display:flex; align-items:center; gap:8px;
        }
        .admin-toggle {
            display:flex; align-items:center; gap:7px; padding:8px 14px;
            border-radius:10px; border:1.5px solid #e2e8f0; background:white;
            cursor:pointer; font-size:12px; font-weight:600; color:#64748b;
            font-family:'Poppins',sans-serif; transition:0.2s;
        }
        .admin-toggle.active { background:#eff6ff; border-color:#3b82f6; color:#2563eb; }

        /* ── Blog card ── */
        .blog-card {
            background:white; padding:20px 24px; border-radius:16px;
            border:1px solid #e2e8f0; margin-bottom:12px;
            display:flex; align-items:flex-start; gap:16px;
            box-shadow:0 2px 8px rgba(0,0,0,0.03); transition:0.2s;
        }
        .blog-card:hover { border-color:#93c5fd; }
        .blog-card.hidden { display:none !important; }

        /* Thumbnail */
        .blog-thumb {
            width:70px; height:56px; border-radius:10px; object-fit:cover;
            flex-shrink:0; border:1px solid #e2e8f0;
        }
        .blog-thumb-ph {
            width:70px; height:56px; border-radius:10px; flex-shrink:0;
            background:linear-gradient(135deg,#dbeafe,#ede9fe);
            display:flex; align-items:center; justify-content:center; font-size:18px;
        }

        .blog-info { flex:1; min-width:0; }
        .blog-info h3 {
            font-size:15px; color:#0f172a; margin-bottom:7px;
            display:flex; align-items:center; gap:8px; flex-wrap:wrap;
        }
        .meta { display:flex; gap:14px; font-size:12px; color:#64748b; flex-wrap:wrap; }
        .meta span { display:flex; align-items:center; gap:4px; }

        /* Dynamic view count — refreshes via JS */
        .view-count { font-weight:600; }

        /* Status badges */
        .status-badge {
            padding:3px 10px; border-radius:20px; font-size:10px;
            font-weight:800; text-transform:uppercase;
        }
        .badge-published { background:#dcfce7; color:#15803d; }
        .badge-pending   { background:#fef9c3; color:#854d0e; }
        .badge-draft     { background:#f1f5f9; color:#64748b; }
        .badge-rejected  { background:#fee2e2; color:#b91c1c; }

        /* Admin badge */
        .admin-badge {
            padding:2px 8px; border-radius:8px; font-size:10px; font-weight:700;
            background:#eff6ff; color:#1d4ed8; border:1px solid #bfdbfe;
        }

        /* Actions */
        .actions { display:flex; gap:7px; flex-shrink:0; align-items:center; flex-wrap:wrap; }
        .btn-act {
            padding:7px 13px; border-radius:9px; border:none;
            cursor:pointer; font-size:12px; font-weight:600;
            transition:0.2s; white-space:nowrap; font-family:'Poppins',sans-serif;
        }
        .btn-view    { background:#eff6ff; color:#2563eb; }
        .btn-view:hover    { background:#2563eb; color:white; }
        .btn-approve { background:#dcfce7; color:#15803d; }
        .btn-approve:hover { background:#16a34a; color:white; }
        .btn-reject  { background:#fee2e2; color:#b91c1c; }
        .btn-reject:hover  { background:#dc2626; color:white; }
        .btn-edit    { background:#fef3c7; color:#b45309; }
        .btn-edit:hover    { background:#d97706; color:white; }
        .btn-delete  { background:#f1f5f9; color:#475569; border:1px solid #e2e8f0; }
        .btn-delete:hover  { background:#ef4444; color:white; border-color:#ef4444; }

        .empty { text-align:center; padding:60px; color:#94a3b8; }

        /* ── VIEW BLOG MODAL ── */
        .modal-overlay {
            display:none; position:fixed; inset:0;
            background:rgba(15,23,42,0.6); z-index:9000;
            align-items:center; justify-content:center; backdrop-filter:blur(4px);
        }
        .modal-overlay.open { display:flex; }
        .modal-box {
            background:white; border-radius:22px; padding:36px;
            width:94%; max-width:820px; max-height:88vh; overflow-y:auto;
            position:relative;
        }
        .modal-close {
            position:absolute; top:16px; right:18px; background:#f1f5f9;
            border:none; border-radius:8px; width:32px; height:32px;
            font-size:16px; cursor:pointer; color:#475569; transition:0.2s;
        }
        .modal-close:hover { background:#fee2e2; color:#b91c1c; }
        .modal-thumb { width:100%; max-height:300px; object-fit:cover; border-radius:14px; margin-bottom:20px; display:block; }
        .modal-title { font-size:22px; font-weight:700; margin-bottom:10px; color:#0f172a; line-height:1.3; }
        .modal-meta  { font-size:13px; color:#64748b; margin-bottom:16px; display:flex; gap:16px; flex-wrap:wrap; }
        .modal-content {
            font-size:14px; line-height:1.8; color:#374151;
            white-space:pre-wrap; border-top:1px solid #f1f5f9; padding-top:16px;
        }

        /* ── Responsive ── */
        @media(max-width:900px) {
            .stats-grid { grid-template-columns:repeat(2,1fr); }
            .main { padding:20px 16px; }
        }
        @media(max-width:600px) {
            .stats-grid { grid-template-columns:1fr 1fr; }
            .blog-card { flex-direction:column; }
            .actions { justify-content:flex-start; }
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
<jsp:include page="sidebar.jsp" />

<div class="main">

    <div class="header">
        <div>
            <h1>Manage Blogs</h1>
            <p>Review, approve, reject, and edit blog posts.</p>
        </div>
        <div class="header-btns">
            <%-- Approve All Pending button --%>
            <button class="btn-approve-all" id="approveAllBtn" onclick="approveAllPending()">
                <i class="fa-solid fa-check-double"></i> Approve All Pending
            </button>
            <a href="${pageContext.request.contextPath}/admin/write-blog" class="btn-new">
                <i class="fa-solid fa-pen"></i> + New Blog Post
            </a>
        </div>
    </div>

    <%-- Dynamic stats — computed from blogList --%>
    <div class="stats-grid">
        <div class="stat-box">
            <h4>Total Blogs</h4>
            <h2>${blogList.size()}</h2>
        </div>
        <div class="stat-box">
            <h4>⏳ Pending</h4>
            <h2 style="color:#d97706;" id="statPending">
                <c:set var="pc" value="0"/>
                <c:forEach items="${blogList}" var="b">
                    <c:if test="${b.status=='pending'}"><c:set var="pc" value="${pc+1}"/></c:if>
                </c:forEach>
                ${pc}
            </h2>
        </div>
        <div class="stat-box">
            <h4>✅ Published</h4>
            <h2 style="color:#16a34a;" id="statPublished">
                <c:set var="pub" value="0"/>
                <c:forEach items="${blogList}" var="b">
                    <c:if test="${b.status=='published'}"><c:set var="pub" value="${pub+1}"/></c:if>
                </c:forEach>
                ${pub}
            </h2>
        </div>
        <div class="stat-box">
            <h4>Total Views</h4>
            <%-- 🔥 Dynamic: real sum of all blog views from DB --%>
            <h2 id="statViews">
                <c:set var="tv" value="0"/>
                <c:forEach items="${blogList}" var="b">
                    <c:set var="tv" value="${tv + b.views}"/>
                </c:forEach>
                ${tv}
            </h2>
        </div>
    </div>

    <%-- ── Filter tabs + Admin filter ── --%>
    <!-- manage_blogs.jsp — replace the entire filter-area div -->
<div class="filter-area">
    <div class="tab-bar">
        <button class="tab active" onclick="filterCards('all', this)">All</button>
        <button class="tab" onclick="filterCards('pending',   this)">⏳ Pending</button>
        <button class="tab" onclick="filterCards('published', this)">✅ Published</button>
        <button class="tab" onclick="filterCards('draft',     this)">📝 Draft</button>
        <button class="tab" onclick="filterCards('rejected',  this)">❌ Rejected</button>
    </div>
    <div class="admin-filter-wrap">
        <select class="cat-select" id="catFilter" onchange="filterCards(null,null)">
            <option value="">All Categories</option>
            <option>Technology</option>
            <option>AI / ML</option>
            <option>Design</option>
            <option>Lifestyle</option>
            <option>Startup</option>
            <option>Business</option>
            <option>Travel</option>
            <option>Fitness</option>
            <option>DevOps</option>
        </select>
        <button class="admin-toggle" id="adminToggleBtn" onclick="toggleAdminFilter()">
            <i class="fa-regular fa-user"></i> My Posts Only
        </button>
    </div>
</div>

    <%-- Blog list --%>
    <div id="blogContainer">
        <c:choose>
            <c:when test="${empty blogList}">
                <div class="empty">📭 No blogs found.</div>
            </c:when>
            <c:otherwise>
                <c:forEach var="blog" items="${blogList}">
                <div class="blog-card"
                     id="blog-${blog.id}"
                     data-status="${blog.status}"
                     data-author="${blog.authorEmail}"
                     data-category="${blog.category }">

                    <%-- Thumbnail --%>
                    <c:choose>
                        <c:when test="${not empty blog.thumbnail}">
                            <img class="blog-thumb"
                                 src="${pageContext.request.contextPath}/${blog.thumbnail}"
                                 alt="${blog.title}"
                                 onerror="this.outerHTML='<div class=\'blog-thumb-ph\'>📝</div>'">
                        </c:when>
                        <c:otherwise>
                            <div class="blog-thumb-ph">📝</div>
                        </c:otherwise>
                    </c:choose>

                    <div class="blog-info">
                        <h3>
                            ${blog.title}
                            <span class="status-badge badge-${blog.status}"
                                  id="badge-${blog.id}">${blog.status}</span>
                            <%-- Mark admin's own posts --%>
                            <c:if test="${blog.authorEmail eq sessionScope.userEmail}">
                                <span class="admin-badge">My Post</span>
                            </c:if>
                        </h3>
                        <div class="meta">
                            <span><i class="fa-regular fa-user"></i>${blog.authorEmail}</span>
                            <span><i class="fa-regular fa-folder"></i>${blog.category}</span>
                            <%--
                                🔥 Dynamic view count — stored in data-views so we can
                                   update it after approve/reject without page reload.
                                   The value comes directly from the database via DAO.
                            --%>
                            <span>
                                <i class="fa-regular fa-eye"></i>
                                <span class="view-count" id="views-${blog.id}">${blog.views}</span> views
                            </span>
                            <span><i class="fa-regular fa-calendar"></i><fmt:formatDate value="${blog.createdAt}" pattern="MMM dd, yyyy"/></span>
                        </div>
                    </div>

                    <%-- Actions --%>
                    <div class="actions" id="actions-${blog.id}">

                        <%-- View blog button — opens modal --%>
                        <button class="btn-act btn-view"
                                onclick="viewBlog(
                                    '${blog.id}',
                                    '${fn:escapeXml(blog.title)}',
                                    '${blog.authorEmail}',
                                    '${blog.category}',
                                    '${blog.status}',
                                    ${blog.views},
                                    '${not empty blog.thumbnail ? blog.thumbnail : ""}',
                                    '${fn:escapeXml(blog.createdAt)}'
                                )">
                            <i class="fa-regular fa-eye"></i> View
                        </button>

                        <%-- Edit (go to admin write blog with id) --%>
                        <a href="${pageContext.request.contextPath}/admin/write-blog?id=${blog.id}"
                           class="btn-act btn-edit">
                            <i class="fa-regular fa-pen-to-square"></i> Edit
                        </a>

                        <%-- Approve --%>
                        <c:if test="${blog.status == 'pending' || blog.status == 'draft'}">
                            <button class="btn-act btn-approve"
                                    id="approve-${blog.id}"
                                    onclick="updateStatus(${blog.id}, 'published', this)">
                                <i class="fa-solid fa-check"></i> Approve
                            </button>
                        </c:if>

                        <%-- Reject --%>
                        <c:if test="${blog.status == 'pending' || blog.status == 'published'}">
                            <button class="btn-act btn-reject"
                                    id="reject-${blog.id}"
                                    onclick="updateStatus(${blog.id}, 'rejected', this)">
                                <i class="fa-solid fa-xmark"></i> Reject
                            </button>
                        </c:if>

                        <%-- Delete --%>
                        <button class="btn-act btn-delete" onclick="confirmDelete(${blog.id})">
                            <i class="fa-regular fa-trash-can"></i> Delete
                        </button>
                    </div>
                </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<%-- ══ VIEW BLOG MODAL ══ --%>
<div id="viewModal" class="modal-overlay">
    <div class="modal-box">
        <button class="modal-close" onclick="closeViewModal()">✕</button>
        <img id="modalThumb" class="modal-thumb" src="" alt="" style="display:none;"
             onerror="this.style.display='none'">
        <div class="modal-title" id="modalTitle"></div>
        <div class="modal-meta" id="modalMeta"></div>
        <div class="modal-content" id="modalContent">
            <i class="fa-solid fa-spinner" style="margin-right:6px;"></i> Loading content...
        </div>
    </div>
</div>

<script>
    const CTX       = '${pageContext.request.contextPath}';
    const MY_EMAIL  = '${sessionScope.userEmail}';

    // ── Status filter tabs ────────────────────────────────────────────
    let _activeStatus = 'all';
let _adminOnly    = false;
const _myEmail    = '${sessionScope.userEmail}';

function filterCards(status, btn) {
    if (status !== null) {
        _activeStatus = status;
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        if (btn) btn.classList.add('active');
    }
    const cat = document.getElementById('catFilter').value;
    document.querySelectorAll('.blog-card').forEach(card => {
        const statusMatch = _activeStatus === 'all' || card.dataset.status === _activeStatus;
        const catMatch    = !cat || card.dataset.category === cat;
        const adminMatch  = !_adminOnly || card.dataset.author === _myEmail;
        card.classList.toggle('hidden', !(statusMatch && catMatch && adminMatch));
    });
}
function toggleAdminFilter() {
    _adminOnly = !_adminOnly;
    document.getElementById('adminToggleBtn').classList.toggle('active', _adminOnly);
    filterCards(null, null);
}

    /* function applyFilters() {
        document.querySelectorAll('.blog-card').forEach(card => {
            const statusOk = currentFilter === 'all' || card.dataset.status === currentFilter;
            const authorOk = !adminOnly || card.dataset.author === MY_EMAIL;
            card.classList.toggle('hidden', !(statusOk && authorOk));
        });
    } */

    // ── Approve / Reject ─────────────────────────────────────────────
    function updateStatus(blogId, newStatus, btn) {
        const label = newStatus === 'published' ? 'Approve' : 'Reject';
        Swal.fire({
            title: label + ' this blog?', icon: 'question',
            showCancelButton: true,
            confirmButtonColor: newStatus === 'published' ? '#16a34a' : '#dc2626',
            confirmButtonText: 'Yes, ' + label
        }).then(result => {
            if (!result.isConfirmed) return;
            doStatusUpdate(blogId, newStatus);
        });
    }

    function doStatusUpdate(blogId, newStatus) {
        fetch(CTX + '/admin/update-blog-status', {
            method: 'POST',
            headers: {'Content-Type':'application/x-www-form-urlencoded'},
            body: 'id=' + blogId + '&status=' + newStatus
        })
        .then(r => r.text())
        .then(res => {
            if (res === 'success') {
                const card  = document.getElementById('blog-' + blogId);
                const badge = document.getElementById('badge-' + blogId);
                badge.textContent   = newStatus;
                badge.className     = 'status-badge badge-' + newStatus;
                card.dataset.status = newStatus;

                // Rebuild action buttons
                rebuildActions(blogId, newStatus, card.dataset.author);

                // Update stats
                updateStats();

                Swal.fire({
                    icon: 'success',
                    title: newStatus === 'published' ? '✅ Approved!' : '❌ Rejected',
                    timer: 1800, showConfirmButton: false
                });
            } else {
                Swal.fire('Error', 'Status update failed.', 'error');
            }
        });
    }

    function rebuildActions(blogId, status, authorEmail) {
        const actDiv = document.getElementById('actions-' + blogId);
        let html = `
            <button class="btn-act btn-view" onclick="viewBlogById(${blogId})">
                <i class="fa-regular fa-eye"></i> View
            </button>
            <a href="${CTX}/admin/write-blog?id=${blogId}" class="btn-act btn-edit">
                <i class="fa-regular fa-pen-to-square"></i> Edit
            </a>`;
        if (status === 'pending' || status === 'draft') {
            html += `<button class="btn-act btn-approve" onclick="updateStatus(${blogId},'published',this)">
                <i class="fa-solid fa-check"></i> Approve</button>`;
        }
        if (status === 'pending' || status === 'published') {
            html += `<button class="btn-act btn-reject" onclick="updateStatus(${blogId},'rejected',this)">
                <i class="fa-solid fa-xmark"></i> Reject</button>`;
        }
        html += `<button class="btn-act btn-delete" onclick="confirmDelete(${blogId})">
            <i class="fa-regular fa-trash-can"></i> Delete</button>`;
        actDiv.innerHTML = html;
    }

    // ── Approve ALL pending ───────────────────────────────────────────
    function approveAllPending() {
        const pending = document.querySelectorAll('.blog-card[data-status="pending"]');
        const count   = pending.length;
        if (count === 0) {
            Swal.fire('No Pending Blogs', 'There are no pending blogs to approve.', 'info');
            return;
        }
        Swal.fire({
            title: 'Approve all ' + count + ' pending blog(s)?',
            text: 'All pending blogs will be published immediately.',
            icon: 'question', showCancelButton: true,
            confirmButtonColor: '#16a34a', confirmButtonText: 'Yes, Approve All!'
        }).then(result => {
            if (!result.isConfirmed) return;

            const btn = document.getElementById('approveAllBtn');
            btn.disabled = true;
            btn.textContent = '⏳ Approving...';

            const ids = Array.from(pending).map(c => c.id.replace('blog-', ''));
            let done  = 0;

            ids.forEach(id => {
                fetch(CTX + '/admin/update-blog-status', {
                    method: 'POST',
                    headers: {'Content-Type':'application/x-www-form-urlencoded'},
                    body: 'id=' + id + '&status=published'
                })
                .then(r => r.text())
                .then(res => {
                    if (res === 'success') {
                        const card  = document.getElementById('blog-' + id);
                        const badge = document.getElementById('badge-' + id);
                        badge.textContent   = 'published';
                        badge.className     = 'status-badge badge-published';
                        card.dataset.status = 'published';
                        rebuildActions(id, 'published', card.dataset.author);
                    }
                    done++;
                    if (done === ids.length) {
                        btn.disabled = false;
                        btn.innerHTML = '<i class="fa-solid fa-check-double"></i> Approve All Pending';
                        updateStats();
                        Swal.fire({ icon:'success', title:'✅ All Approved!',
                                    text: done + ' blogs are now live.', timer:2200, showConfirmButton:false });
                    }
                });
            });
        });
    }

    // ── View blog modal ───────────────────────────────────────────────
    function viewBlog(id, title, author, category, status, views, thumbPath, created) {
        document.getElementById('modalTitle').textContent   = title;
        document.getElementById('modalMeta').innerHTML =
            '<span>✍️ ' + author + '</span>' +
            '<span>🗂️ ' + category + '</span>' +
            '<span><span class="status-badge badge-' + status + '">' + status + '</span></span>' +
            '<span>👁️ ' + views + ' views</span>';

        const img = document.getElementById('modalThumb');
        if (thumbPath && thumbPath !== '') {
            img.src = CTX + '/' + thumbPath;
            img.style.display = 'block';
        } else {
            img.style.display = 'none';
        }

        document.getElementById('modalContent').innerHTML =
            '<i class="fa-solid fa-spinner"></i> Loading content...';
        document.getElementById('viewModal').classList.add('open');

        // Fetch the actual blog content via existing AJAX endpoint
        fetch(CTX + '/author/get-blog-content?id=' + id)
        .then(r => r.text())
        .then(content => {
            document.getElementById('modalContent').textContent =
                content || '(No content)';
        })
        .catch(() => {
            document.getElementById('modalContent').textContent = '(Could not load content)';
        });
    }

    // Also callable with just an id (after rebuild)
    function viewBlogById(id) {
        const card = document.getElementById('blog-' + id);
        if (!card) return;
        const badge  = document.getElementById('badge-' + id);
        const views  = document.getElementById('views-' + id);
        const h3     = card.querySelector('.blog-info h3');
        const title  = h3 ? h3.childNodes[0].textContent.trim() : 'Blog';
        const meta   = card.querySelectorAll('.meta span');
        const author = meta[0] ? meta[0].textContent.trim() : '';
        const cat    = meta[1] ? meta[1].textContent.trim() : '';
        const status = badge  ? badge.textContent.trim() : '';
        const img    = card.querySelector('.blog-thumb');
        const thumb  = img ? img.src.replace(window.location.origin + CTX + '/', '') : '';
        viewBlog(id, title, author, cat, status, views ? views.textContent : '0', thumb, '');
    }

    function closeViewModal() {
        document.getElementById('viewModal').classList.remove('open');
        document.getElementById('modalContent').textContent = '';
    }
    document.getElementById('viewModal').addEventListener('click', function(e) {
        if (e.target === this) closeViewModal();
    });

    // ── Update stats after approve/reject ─────────────────────────────
    function updateStats() {
        const cards   = document.querySelectorAll('.blog-card');
        let pending   = 0, published = 0, totalViews = 0;
        cards.forEach(c => {
            if (c.dataset.status === 'pending')   pending++;
            if (c.dataset.status === 'published') published++;
            const v = document.getElementById('views-' + c.id.replace('blog-',''));
            if (v) totalViews += parseInt(v.textContent) || 0;
        });
        document.getElementById('statPending').textContent   = pending;
        document.getElementById('statPublished').textContent = published;
        document.getElementById('statViews').textContent     = totalViews;
    }

    // ── Delete ────────────────────────────────────────────────────────
    function confirmDelete(id) {
        Swal.fire({
            title: 'Delete this blog?', text: 'This cannot be undone!',
            icon: 'warning', showCancelButton: true,
            confirmButtonColor: '#ef4444', confirmButtonText: 'Yes, Delete!'
        }).then(result => {
            if (!result.isConfirmed) return;
            fetch(CTX + '/author/delete-blog?id=' + id)
            .then(r => r.text())
            .then(data => {
                if (data === 'success') {
                    document.getElementById('blog-' + id).remove();
                    updateStats();
                    Swal.fire({ title:'Deleted!', icon:'success', timer:1500, showConfirmButton:false });
                } else {
                    Swal.fire('Error', 'Delete failed.', 'error');
                }
            });
        });
    }
</script>
</body>
</html>
