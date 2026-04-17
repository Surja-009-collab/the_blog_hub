<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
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
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box;  }
        body { display:flex; min-height:100vh; background:#f8fafc; color:#1e293b; font-family:'Sora',sans-serif; }
        .main { flex:1; padding:40px 44px; overflow-y:auto; }

        /* HEADER */
        .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:28px; }
        .header h1 { font-family:'Lora',serif; font-size:28px; color:#0f172a; }
        .header p { color:#64748b; margin-top:5px; font-size:14px; }
        .write-btn {
            background:#6366f1; color:white; padding:12px 22px; border-radius:12px;
            text-decoration:none; font-weight:700; font-size:14px;
            display:inline-flex; align-items:center; gap:8px;
            box-shadow:0 4px 15px rgba(99,102,241,0.3); transition:0.2s;
        }
        .write-btn:hover { background:#4f46e5; transform:translateY(-1px); }

        /* STATS */
        .stats-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:18px; margin-bottom:28px; }
        .stat-card { background:#fff; padding:20px; border-radius:16px; border:1px solid #e2e8f0; }
        .stat-card .label { font-size:11px; color:#64748b; text-transform:uppercase; letter-spacing:0.8px; font-weight:600; }
        .stat-card .value { font-size:28px; font-weight:700; margin-top:8px; }
        .v-total { color:#6366f1; } .v-appr { color:#22c55e; } .v-pend { color:#f59e0b; } .v-views { color:#0ea5e9; }

        /* TABS */
        .tab-bar { display:flex; gap:10px; margin-bottom:22px; flex-wrap:wrap; }
        .tab {
            padding:8px 20px; border-radius:30px; border:1px solid #e2e8f0;
            background:white; cursor:pointer; font-size:13px; font-weight:600;
            color:#64748b; transition:0.2s; font-family:'Sora',sans-serif;
        }
        .tab.active { background:#6366f1; color:white; border-color:#6366f1; }

        /* PODCAST LIST */
        .pod-list { background:white; border-radius:20px; border:1px solid #e2e8f0; overflow:hidden; }

        .pod-row {
            display:flex; align-items:center; gap:16px;
            padding:18px 24px; border-bottom:1px solid #f1f5f9; transition:0.15s;
        }
        .pod-row:last-child { border-bottom:none; }
        .pod-row:hover { background:#f8fafc; }
        .pod-row.hidden { display:none; }

        .pod-thumb {
            width:72px; height:60px; border-radius:10px; object-fit:cover;
            background:linear-gradient(135deg,#6366f1,#8b5cf6);
            display:flex; align-items:center; justify-content:center;
            color:white; font-size:24px; flex-shrink:0; overflow:hidden;
        }
        .pod-thumb img { width:100%; height:100%; object-fit:cover; border-radius:10px; }

        .pod-info { flex:1; min-width:0; }
        .pod-title-row { display:flex; align-items:center; gap:10px; margin-bottom:6px; flex-wrap:wrap; }
        .pod-title { font-size:15px; font-weight:700; color:#0f172a; }
        .pod-desc { font-size:13px; color:#64748b; margin-bottom:8px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:500px; }
        .pod-meta { display:flex; gap:16px; font-size:12px; color:#94a3b8; flex-wrap:wrap; }
        .meta-item { display:flex; align-items:center; gap:5px; }

        .badge { padding:3px 10px; border-radius:20px; font-size:11px; font-weight:700; text-transform:uppercase; }
        .badge-approved { background:#dcfce7; color:#15803d; }
        .badge-pending  { background:#fef9c3; color:#854d0e; }
        .badge-rejected { background:#fee2e2; color:#b91c1c; }
        .badge-draft    { background:#f1f5f9; color:#64748b; }

        .pod-actions { display:flex; gap:8px; flex-shrink:0; }
        .btn-act {
            padding:7px 14px; border-radius:9px; font-size:12px; font-weight:700;
            border:none; cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif;
            display:inline-flex; align-items:center; gap:5px;
        }
        .btn-play   { background:#eef2ff; color:#4f46e5; }
        .btn-play:hover   { background:#4f46e5; color:white; }
        .btn-edit   { background:#fef9c3; color:#854d0e; }
        .btn-edit:hover   { background:#f59e0b; color:white; }
        .btn-delete { background:#f1f5f9; color:#64748b; }
        .btn-delete:hover { background:#ef4444; color:white; }

        .empty { text-align:center; padding:70px 20px; color:#94a3b8; }
        .empty i { font-size:48px; display:block; margin-bottom:16px; color:#e2e8f0; }

        /* PLAYER MODAL */
        .player-overlay { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.65); backdrop-filter:blur(10px); z-index:9999; align-items:center; justify-content:center; }
        .player-overlay.open { display:flex; }
        .player-box { background:white; border-radius:24px; padding:36px; width:90%; max-width:480px; text-align:center; position:relative; }
        .player-close { position:absolute; top:14px; right:16px; background:none; border:none; font-size:20px; cursor:pointer; color:#94a3b8; }
        .player-cover { width:100px; height:100px; border-radius:18px; background:linear-gradient(135deg,#6366f1,#8b5cf6); margin:0 auto 18px; display:flex; align-items:center; justify-content:center; overflow:hidden; }
        .player-cover img { width:100%; height:100%; object-fit:cover; }
        .player-cover .pod-icon { font-size:40px; color:white; }
        .player-title { font-size:18px; font-weight:700; color:#0f172a; margin-bottom:4px; }
        .player-author { font-size:13px; color:#94a3b8; margin-bottom:20px; }

        /* Interactions */
        .interactions { display:flex; gap:16px; justify-content:center; margin-top:16px; padding-top:16px; border-top:1px solid #f1f5f9; }
        .interact-btn { display:flex; align-items:center; gap:6px; padding:8px 14px; border-radius:10px; border:1.5px solid #e2e8f0; background:#f8fafc; cursor:pointer; font-size:13px; font-weight:600; color:#64748b; transition:0.2s; font-family:'Sora',sans-serif; }
        .interact-btn:hover { background:#eef2ff; border-color:#6366f1; color:#6366f1; }
        .interact-btn.liked { background:#fee2e2; border-color:#fecaca; color:#ef4444; }

        @media(max-width:768px) {
            .stats-grid { grid-template-columns:repeat(2,1fr); }
            .main { padding:20px 16px; }
            .pod-actions { flex-wrap:wrap; }
        }
    </style>
</head>
<body>
<jsp:include page="slidebar.jsp" />

<div class="main">
    <div class="header">
        <div>
            <h1>My Podcasts</h1>
            <p>Welcome back, <strong>${sessionScope.user.fullName}</strong>!</p>
        </div>
        <a href="${pageContext.request.contextPath}/author/upload_podcast" class="write-btn">
            <i class="fa-solid fa-microphone"></i> + Publish New Podcast
        </a>
    </div>

    <!-- Stats -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="label">Total Podcasts</div>
            <div class="value v-total">${fn:length(podcasts)}</div>
        </div>
        <div class="stat-card">
            <div class="label">Approved</div>
            <div class="value v-appr">
                <c:set var="apprCount" value="0"/>
                <c:forEach var="p" items="${podcasts}"><c:if test="${p.status eq 'approved'}"><c:set var="apprCount" value="${apprCount+1}"/></c:if></c:forEach>
                ${apprCount}
            </div>
        </div>
        <div class="stat-card">
            <div class="label">Pending</div>
            <div class="value v-pend">
                <c:set var="pendCount" value="0"/>
                <c:forEach var="p" items="${podcasts}"><c:if test="${p.status eq 'pending'}"><c:set var="pendCount" value="${pendCount+1}"/></c:if></c:forEach>
                ${pendCount}
            </div>
        </div>
        <div class="stat-card">
            <div class="label">Total Views</div>
            <div class="value v-views">
                <c:set var="totalV" value="0"/>
                <c:forEach var="p" items="${podcasts}"><c:set var="totalV" value="${totalV+p.views}"/></c:forEach>
                ${totalV}
            </div>
        </div>
    </div>

    <!-- Tabs -->
    <div class="tab-bar">
        <button class="tab active" onclick="filterPods('all',this)">All</button>
        <button class="tab" onclick="filterPods('approved',this)">✅ Approved</button>
        <button class="tab" onclick="filterPods('pending',this)">⏳ Pending</button>
        <button class="tab" onclick="filterPods('rejected',this)">❌ Rejected</button>
    </div>

    <!-- Podcast List -->
    <div class="pod-list">
        <c:choose>
            <c:when test="${empty podcasts}">
                <div class="empty">
                    <i class="fa-solid fa-podcast"></i>
                    <p>No podcasts yet. Start uploading!</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="pod" items="${podcasts}">
                    <div class="pod-row" id="pod-${pod.id}" data-status="${pod.status}">
                        <!-- Thumbnail -->
                        <div class="pod-thumb">
                            <c:choose>
                                <c:when test="${not empty pod.coverImage}">
                                    <img src="${pageContext.request.contextPath}/${pod.coverImage}" alt="${pod.title}"
                                         onerror="this.parentElement.innerHTML='🎙️'">
                                </c:when>
                                <c:otherwise>🎙️</c:otherwise>
                            </c:choose>
                        </div>

                        <div class="pod-info">
                            <div class="pod-title-row">
                                <span class="pod-title">${pod.title}</span>
                                <span class="badge badge-${pod.status}">${pod.status}</span>
                            </div>
                            <div class="pod-desc">${pod.description}</div>
                            <div class="pod-meta">
                                <div class="meta-item"><i class="fa-regular fa-calendar"></i> <fmt:formatDate value="${pod.createdAt}" pattern="MMM dd, yyyy"/></div>
                                <div class="meta-item"><i class="fa-solid fa-headphones"></i> ${pod.views} plays</div>
                                <c:if test="${not empty pod.category}">
                                    <div class="meta-item"><i class="fa-solid fa-tag"></i> ${pod.category}</div>
                                </c:if>
                            </div>
                        </div>

                        <div class="pod-actions">
                            <button class="btn-act btn-play"
                                    onclick="previewPod(${pod.id},'${fn:escapeXml(pod.title)}','${fn:escapeXml(pod.description)}','${pageContext.request.contextPath}/${pod.filePath}','${pageContext.request.contextPath}/${pod.coverImage}')">
                                <i class="fa-solid fa-play"></i> Play
                            </button>
                            <a href="${pageContext.request.contextPath}/author/edit-podcast?id=${pod.id}" class="btn-act btn-edit">
                                <i class="fa-solid fa-pen"></i> Edit
                            </a>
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

<!-- Preview Player Modal -->
<div class="player-overlay" id="previewOverlay">
    <div class="player-box">
        <button class="player-close" onclick="closePreview()"><i class="fa-solid fa-xmark"></i></button>
        <div class="player-cover">
            <img id="playerCoverImg" src="" alt="" style="display:none;" onerror="this.style.display='none';document.getElementById('playerIcon').style.display='block'">
            <i class="fa-solid fa-podcast pod-icon" id="playerIcon"></i>
        </div>
        <div class="player-title" id="playerTitle">—</div>
        <div class="player-author" id="playerDesc" style="font-size:13px;color:#64748b;max-height:60px;overflow:hidden;text-overflow:ellipsis;margin-bottom:16px;">—</div>
        <audio style="width:100%;" id="playerAudio" controls>
            <source id="playerSrc" src="" type="audio/mpeg">
        </audio>

        <!-- Interactions -->
        <div class="interactions">
            <button class="interact-btn" id="likeBtn" onclick="toggleLike()">
                <i class="fa-regular fa-heart"></i> <span id="likeCount">0</span>
            </button>
            <button class="interact-btn" onclick="shareModal()">
                <i class="fa-solid fa-share-nodes"></i> Share
            </button>
            <a id="downloadBtn" href="#" class="interact-btn" download>
                <i class="fa-solid fa-download"></i> Download
            </a>
        </div>
    </div>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';
    let currentPodId = null;

    function filterPods(status, btn) {
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        btn.classList.add('active');
        document.querySelectorAll('.pod-row').forEach(row => {
            row.classList.toggle('hidden', status !== 'all' && row.dataset.status !== status);
        });
    }

    function previewPod(id, title, desc, src, cover) {
        currentPodId = id;
        document.getElementById('playerTitle').textContent = title;
        document.getElementById('playerDesc').textContent = desc || '';
        document.getElementById('downloadBtn').href = src;

        const img = document.getElementById('playerCoverImg');
        const icon = document.getElementById('playerIcon');
        if (cover && cover.length > 10 && !cover.endsWith('/')) {
            img.src = cover; img.style.display = 'block'; icon.style.display = 'none';
        } else {
            img.style.display = 'none'; icon.style.display = 'block';
        }
        document.getElementById('playerSrc').src = src;
        document.getElementById('playerAudio').load();
        document.getElementById('previewOverlay').classList.add('open');

        // Load like count
        fetch(CTX + '/interaction/likes?contentId=' + id + '&contentType=podcast')
        .then(r => r.text()).then(count => {
            document.getElementById('likeCount').textContent = count || 0;
        }).catch(() => {});
    }

    function closePreview() {
        document.getElementById('playerAudio').pause();
        document.getElementById('previewOverlay').classList.remove('open');
        currentPodId = null;
    }

    function toggleLike() {
        if (!currentPodId) return;
        fetch(CTX + '/interaction/toggle-like', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'contentId=' + currentPodId + '&contentType=podcast'
        }).then(r => r.text()).then(res => {
            const btn = document.getElementById('likeBtn');
            const countEl = document.getElementById('likeCount');
            if (res === 'liked') {
                btn.classList.add('liked');
                countEl.textContent = parseInt(countEl.textContent || 0) + 1;
            } else {
                btn.classList.remove('liked');
                countEl.textContent = Math.max(0, parseInt(countEl.textContent || 0) - 1);
            }
        }).catch(() => {});
    }

    function shareModal() {
        Swal.fire({
            title: 'Share Podcast',
            html: '<p style="color:#64748b;font-size:14px;">Share this podcast episode with your network.</p>',
            icon: 'info',
            showConfirmButton: false,
            showCloseButton: true
        });
    }

    function confirmDelete(id) {
        Swal.fire({
            title: 'Delete Podcast?',
            text: 'This cannot be undone.',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#ef4444',
            confirmButtonText: 'Delete'
        }).then(r => {
            if (r.isConfirmed) {
                fetch(CTX + '/author/delete-podcast', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: 'id=' + id
                }).then(res => res.text()).then(data => {
                    if (data === 'success') {
                        document.getElementById('pod-' + id).remove();
                        Swal.fire('Deleted!', '', 'success');
                    } else {
                        Swal.fire('Error', 'Could not delete. Try again.', 'error');
                    }
                });
            }
        });
    }

    document.getElementById('previewOverlay').addEventListener('click', function(e) {
        if (e.target === this) closePreview();
    });
</script>
</body>
</html>
