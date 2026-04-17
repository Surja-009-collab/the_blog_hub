<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Resources - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box;  }
        body { display:flex; min-height:100vh; background:#f8fafc; color:#1e293b;font-family:'Sora',sans-serif; }
        .main { flex:1; padding:36px 40px 60px; overflow-y:auto; }

        .page-header { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:28px; flex-wrap:wrap; gap:12px; }
        .page-header h1 { font-size:clamp(22px,2.5vw,30px); font-weight:700; color:#0f172a; }
        .page-header p  { color:#64748b; margin-top:4px; font-size:14px; }
        .upload-btn {
            display:inline-flex; align-items:center; gap:7px;
            background:#3b82f6; color:white; padding:11px 22px;
            border-radius:11px; text-decoration:none; font-weight:600; font-size:14px;
            transition:0.2s; white-space:nowrap;
        }
        .upload-btn:hover { background:#2563eb; transform:translateY(-2px); }

        /* Banners */
        .banner { padding:10px 16px; border-radius:10px; margin-bottom:20px; font-size:13px; font-weight:600; }
        .banner-success { background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; }
        .banner-error   { background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; }

        /* Stats */
        .stats-row { display:grid; grid-template-columns:repeat(auto-fit,minmax(130px,1fr)); gap:16px; margin-bottom:26px; }
        .stat-box { background:white; padding:18px 20px; border-radius:14px; border:1px solid #e2e8f0; }
        .stat-box h4 { font-size:12px; color:#64748b; font-weight:600; text-transform:uppercase; }
        .stat-box p  { font-size:22px; font-weight:700; margin-top:6px; }

        /* Filter bar */
        .filter-bar { display:flex; gap:8px; margin-bottom:20px; flex-wrap:wrap; }
        .filter-btn { padding:7px 18px; border-radius:25px; border:1.5px solid #e2e8f0; background:white; cursor:pointer; font-size:12px; font-weight:600; color:#64748b; transition:0.2s; font-family:'Poppins',sans-serif; }
        .filter-btn.active { background:#3b82f6; color:white; border-color:#3b82f6; }

        /* Resource card — identical layout to blog card */
        .res-card {
            background:white; padding:20px 24px; border-radius:18px;
            border:1px solid #e2e8f0; margin-bottom:14px;
            display:flex; align-items:center; gap:16px;
            box-shadow:0 2px 8px rgba(0,0,0,0.03); transition:0.2s; flex-wrap:wrap;
        }
        .res-card:hover { border-color:#93c5fd; box-shadow:0 6px 20px rgba(0,0,0,0.05); }
        .res-card.hidden { display:none !important; }

        /* Thumbnail */
        .res-thumb {
            width:70px; height:56px; border-radius:10px; object-fit:cover;
            flex-shrink:0; border:1px solid #e2e8f0;
        }
        .res-thumb-ph {
            width:70px; height:56px; border-radius:10px; flex-shrink:0;
            display:flex; align-items:center; justify-content:center; font-size:22px;
            background:linear-gradient(135deg,#dbeafe,#ede9fe);
        }
        .res-info { flex:1; min-width:0; }
        .res-info h3 { font-size:15px; font-weight:700; margin-bottom:6px; display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
        .res-info p  { font-size:13px; color:#64748b; margin-bottom:7px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; max-width:500px; }
        .res-meta { display:flex; align-items:center; gap:16px; font-size:12px; color:#94a3b8; flex-wrap:wrap; }

        /* Badges */
        .badge { padding:3px 10px; border-radius:8px; font-size:10px; font-weight:800; text-transform:uppercase; white-space:nowrap; }
        .badge-published { background:#dcfce7; color:#15803d; }
        .badge-pending   { background:#fef3c7; color:#b45309; }
        .badge-draft     { background:#f1f5f9; color:#64748b; }
        .badge-rejected  { background:#fee2e2; color:#b91c1c; }
        .badge-approved  { background:#dcfce7; color:#15803d; }
        .type-badge { padding:3px 9px; border-radius:7px; font-size:10px; font-weight:800; text-transform:uppercase; }
        .tbadge-pdf    { background:#fee2e2; color:#b91c1c; }
        .tbadge-doc    { background:#eff6ff; color:#1d4ed8; }
        .tbadge-link   { background:#dcfce7; color:#15803d; }
        .tbadge-ebook  { background:#fef3c7; color:#b45309; }
        .tbadge-course { background:#ede9fe; color:#7c3aed; }
        .tbadge-tool   { background:#f1f5f9; color:#475569; }

        /* Actions */
        .res-actions { display:flex; gap:8px; flex-shrink:0; }
        .action-btn {
            width:36px; height:36px; display:flex; align-items:center; justify-content:center;
            border-radius:10px; border:1.5px solid #e2e8f0; background:white;
            cursor:pointer; transition:0.2s; text-decoration:none; font-size:14px; font-family:'Poppins',sans-serif;
        }
        .action-btn:hover { border-color:#3b82f6; background:#eff6ff; }
        .action-btn.del:hover { border-color:#ef4444; background:#fef2f2; }
        .action-btn.view-btn {
            width:auto; padding:0 14px; font-size:12px; font-weight:600; color:#3b82f6;
        }

        /* Empty state */
        .empty-state { text-align:center; padding:60px; color:#94a3b8; }

        @media(max-width:700px) {
            .main { padding:24px 18px 50px; }
            .res-card { flex-direction:column; align-items:flex-start; }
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

    <div class="page-header">
        <div>
            <h1>My Resources</h1>
            <p>Manage your shared PDFs, documents, and links.</p>
        </div>
        <a href="${pageContext.request.contextPath}/author/upload_resources" class="upload-btn">
            <i class="fa-solid fa-upload"></i> Upload Resource
        </a>
    </div>

    <!-- Banners -->
    <c:if test="${param.status eq 'success'}">
        <div class="banner banner-success">✅ Resource submitted for admin review!</div>
    </c:if>
    <c:if test="${param.status eq 'updated'}">
        <div class="banner banner-success">✅ Resource updated successfully!</div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="banner banner-error">❌ Error: ${param.error}</div>
    </c:if>

    <!-- Stats -->
    <div class="stats-row">
        <div class="stat-box">
            <h4>Total</h4>
            <p>${resources.size()}</p>
        </div>
        <div class="stat-box">
            <h4>Approved</h4>
            <p style="color:#10b981;">
                <c:set var="ac" value="0"/>
                <c:forEach items="${resources}" var="r"><c:if test="${r.status eq 'approved'}"><c:set var="ac" value="${ac+1}"/></c:if></c:forEach>
                ${ac}
            </p>
        </div>
        <div class="stat-box">
            <h4>Pending</h4>
            <p style="color:#f59e0b;">
                <c:set var="pc" value="0"/>
                <c:forEach items="${resources}" var="r"><c:if test="${r.status eq 'pending'}"><c:set var="pc" value="${pc+1}"/></c:if></c:forEach>
                ${pc}
            </p>
        </div>
        <div class="stat-box">
            <h4>Drafts</h4>
            <p style="color:#6b7280;">
                <c:set var="dc" value="0"/>
                <c:forEach items="${resources}" var="r"><c:if test="${r.status eq 'draft'}"><c:set var="dc" value="${dc+1}"/></c:if></c:forEach>
                ${dc}
            </p>
        </div>
    </div>

    <!-- Filters -->
   <!-- my_resources.jsp — replace the filter-bar div -->
<div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px;margin-bottom:20px;">
    <div class="filter-bar" style="margin-bottom:0;">
        <button class="filter-btn active" data-filter="all">All</button>
        <button class="filter-btn" data-filter="approved">✅ Approved</button>
        <button class="filter-btn" data-filter="pending">⏳ Pending</button>
        <button class="filter-btn" data-filter="draft">📝 Draft</button>
        <button class="filter-btn" data-filter="rejected">❌ Rejected</button>
    </div>
    <select class="cat-select" id="typeFilter" onchange="applyFilters()">
        <option value="">All Types</option>
        <option>PDF</option>
        <option>DOC</option>
        <option>Ebook</option>
        <option>Course</option>
        <option>Link</option>
        <option>Tool</option>
    </select>
</div>

    <!-- Resource list -->
    <c:choose>
        <c:when test="${empty resources}">
            <div class="empty-state">
                <div style="font-size:44px;margin-bottom:14px;">📂</div>
                <h3 style="font-size:16px;font-weight:600;color:#475569;">No resources yet</h3>
                <p style="margin-top:6px;font-size:14px;">Click "Upload Resource" to share your first resource.</p>
            </div>
        </c:when>
        <c:otherwise>
            <c:forEach items="${resources}" var="res">
            <div class="res-card" id="res-${res.id}" data-status="${res.status}" data-type="${ res.type }">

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
                        <span class="badge badge-${res.status}">${res.status}</span>
                    </h3>
                    <p>${fn:substring(res.description, 0, 120)}<c:if test="${fn:length(res.description) > 120}">...</c:if></p>
                    <div class="res-meta">
                        <span>📅 <fmt:formatDate value="${res.createdAt}" pattern="MMM dd, yyyy"/></span>
                        <span>👁️ ${res.visibility}</span>
                        <c:if test="${res.downloads > 0}">
                            <span>⬇️ ${res.downloads} downloads</span>
                        </c:if>
                    </div>
                </div>

                <div class="res-actions">
                    <!-- View file/link -->
                    <c:choose>
                        <c:when test="${not empty res.filePath and res.filePath ne ''}">
                            <a href="${pageContext.request.contextPath}/${res.filePath}" target="_blank"
                               class="action-btn view-btn" title="View File">👁️ View</a>
                        </c:when>
                        <c:when test="${not empty res.externalUrl and res.externalUrl ne '' and not fn:startsWith(res.externalUrl,'assets/')}">
                            <a href="${res.externalUrl}" target="_blank"
                               class="action-btn view-btn" title="Open Link">↗ Open</a>
                        </c:when>
                    </c:choose>
                    <!-- Edit -->
                    <a href="${pageContext.request.contextPath}/author/edit-resource?id=${res.id}"
                       class="action-btn" title="Edit">✏️</a>
                    <!-- Delete -->
                    <button class="action-btn del" title="Delete"
                            data-id="${res.id}"
                            onclick="handleDelete(this.dataset.id)">🗑️</button>
                </div>
            </div>
            </c:forEach>
        </c:otherwise>
    </c:choose>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';

    // Filter
   let _activeFilter = 'all';
document.querySelectorAll('.filter-btn').forEach(btn => {
    btn.addEventListener('click', () => {
        document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        _activeFilter = btn.dataset.filter;
        applyFilters();
    });
});
function applyFilters() {
    const type = document.getElementById('typeFilter').value;
    document.querySelectorAll('.res-card').forEach(card => {
        const statusMatch = _activeFilter === 'all' || card.dataset.status === _activeFilter;
        const typeMatch   = !type || card.dataset.type === type;
        card.classList.toggle('hidden', !(statusMatch && typeMatch));
    });
}

    // Delete
    function handleDelete(id) {
        Swal.fire({
            title: 'Delete this resource?',
            text: 'This cannot be undone.',
            icon: 'warning', showCancelButton: true,
            confirmButtonColor: '#ef4444', confirmButtonText: 'Delete'
        }).then(r => {
            if (!r.isConfirmed) return;
            fetch(CTX + '/author/delete-resource', {
                method:'POST',
                headers:{'Content-Type':'application/x-www-form-urlencoded'},
                body:'id=' + id
            })
            .then(r => r.text())
            .then(data => {
                if (data === 'success') {
                    document.getElementById('res-' + id).remove();
                    Swal.fire({icon:'success', title:'Deleted!', timer:1500, showConfirmButton:false});
                } else {
                    Swal.fire('Error', 'Delete failed.', 'error');
                }
            });
        });
    }
</script>
</body>
</html>
