<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${resource.title} - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&family=Merriweather:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <style>
        :root {
            --primary:#3b82f6; --primary-dark:#2563eb;
            --text-dark:#0f172a; --text-muted:#64748b; --bg:#f8fafc;
        }
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
        body { background:var(--bg); color:var(--text-dark); }

        .container { max-width:900px; margin:0 auto; padding:40px 20px 80px; }

        /* ── BACK LINK ── */
        .back-link {
            display:inline-flex; align-items:center; gap:6px;
            padding:8px 16px; background:#eff6ff; color:#334155;
            border-radius:8px; text-decoration:none; font-size:13px;
            transition:0.2s; margin-bottom:28px;
        }
        .back-link:hover { background:var(--primary); color:white; }

        /* ── HERO CARD ── */
        .res-hero {
            background:white; border-radius:24px;
            overflow:hidden; box-shadow:0 8px 30px rgba(0,0,0,0.07);
            margin-bottom:30px;
        }
        .res-cover {
            width:100%; height:340px; object-fit:cover; display:block;
        }
        .res-cover-placeholder {
            width:100%; height:280px;
            background:linear-gradient(135deg,#eff6ff,#dbeafe);
            display:flex; align-items:center; justify-content:center; font-size:80px;
        }
        .res-hero-body { padding:32px; }

        .type-badge {
            display:inline-block; font-size:12px; font-weight:700;
            padding:4px 12px; border-radius:10px; text-transform:uppercase;
            margin-bottom:14px;
        }
        .badge-pdf    { background:#fef2f2; color:#dc2626; }
        .badge-video  { background:#fdf4ff; color:#9333ea; }
        .badge-link   { background:#f0fdf4; color:#16a34a; }
        .badge-ebook  { background:#fff7ed; color:#ea580c; }
        .badge-course { background:#eff6ff; color:#1d4ed8; }
        .badge-tool   { background:#f1f5f9; color:#475569; }

        .res-hero-body h1 {
            font-family:'Merriweather',serif;
            font-size:clamp(20px,3vw,28px); margin-bottom:12px; line-height:1.3;
        }
        .res-meta {
            display:flex; flex-wrap:wrap; gap:18px;
            font-size:13px; color:var(--text-muted); margin-bottom:20px;
        }
        .res-meta i { color:var(--primary); margin-right:4px; }
        .res-description {
            font-size:15px; color:#374151; line-height:1.8;
            margin-bottom:26px; white-space:pre-wrap;
        }

        /* ── ACTION BAR ── */
        .action-bar {
            display:flex; gap:12px; flex-wrap:wrap;
            padding:18px 0; border-top:1px solid #f1f5f9;
            border-bottom:1px solid #f1f5f9; margin-bottom:10px;
        }
        .btn {
            display:inline-flex; align-items:center; gap:8px;
            padding:11px 22px; border-radius:10px; font-size:14px;
            font-weight:600; cursor:pointer; transition:0.25s;
            text-decoration:none; border:none; font-family:'Poppins',sans-serif;
        }
        .btn-primary  { background:var(--primary); color:white; }
        .btn-primary:hover  { background:var(--primary-dark); }
        .btn-download { background:#10b981; color:white; }
        .btn-download:hover { background:#059669; }
        .btn-like {
            background:#fef2f2; color:#dc2626; border:none; cursor:pointer;
            font-family:'Poppins',sans-serif;
        }
        .btn-like.liked { background:#dc2626; color:white; }
        .btn-like:hover { background:#dc2626; color:white; }
        .btn-share { background:#f1f5f9; color:#475569; }
        .btn-share:hover { background:#e2e8f0; }

        /* ── INLINE FILE VIEWER ── */
        .file-viewer {
            background:#1e293b; border-radius:16px; overflow:hidden;
            margin:20px 0; display:none;
        }
        .file-viewer.open { display:block; }
        .viewer-header {
            display:flex; justify-content:space-between; align-items:center;
            padding:12px 18px; color:white;
        }
        .viewer-header h4 { font-size:14px; font-weight:600; }
        .viewer-close-btn {
            background:rgba(255,255,255,0.15); border:none; color:white;
            padding:5px 12px; border-radius:7px; cursor:pointer; font-size:13px;
        }
        .viewer-iframe {
            width:100%; height:600px; border:none; display:block;
        }

        /* ── COMMENTS ── */
        .comments-section { margin-top:36px; }
        .comments-section h2 { font-size:20px; font-weight:700; margin-bottom:20px; }

        .comment-form { display:flex; gap:12px; margin-bottom:28px; align-items:flex-start; }
        .comment-form textarea {
            flex:1; padding:12px 16px; border-radius:12px;
            border:1.5px solid #e2e8f0; font-family:'Poppins',sans-serif;
            font-size:14px; resize:none; height:50px; transition:0.3s; outline:none;
        }
        .comment-form textarea:focus { border-color:var(--primary); height:80px; }
        .comment-submit {
            padding:12px 20px; background:var(--primary); color:white;
            border:none; border-radius:10px; font-size:14px; font-weight:600;
            cursor:pointer; font-family:'Poppins',sans-serif; white-space:nowrap;
        }
        .comment-submit:hover { background:var(--primary-dark); }

        .login-prompt {
            background:#eff6ff; border:1px solid #bfdbfe; border-radius:12px;
            padding:20px; text-align:center; font-size:14px; color:#1e40af;
            margin-bottom:24px;
        }
        .login-prompt a { color:var(--primary); font-weight:600; }

        .comment-item { display:flex; gap:12px; margin-bottom:22px; }
        .comment-avatar {
            width:42px; height:42px; border-radius:50%; object-fit:cover;
            flex-shrink:0; border:2px solid #e2e8f0;
        }
        .comment-body {
            background:white; padding:15px 18px; border-radius:14px;
            box-shadow:0 3px 10px rgba(0,0,0,0.05); flex:1;
        }
        .comment-name { font-weight:700; font-size:14px; }
        .comment-date { font-size:12px; color:#94a3b8; margin-bottom:7px; }
        .comment-text { font-size:14px; color:#374151; line-height:1.6; }

        /* ── RELATED ── */
        .related-section { margin-top:50px; }
        .related-section h2 { font-size:20px; font-weight:700; margin-bottom:20px; }
        .related-grid {
            display:grid; grid-template-columns:repeat(auto-fill,minmax(240px,1fr)); gap:20px;
        }
        .related-card {
            background:white; border-radius:14px; overflow:hidden;
            box-shadow:0 3px 12px rgba(0,0,0,0.05); transition:0.3s;
            text-decoration:none; color:inherit; display:flex; flex-direction:column;
        }
        .related-card:hover { transform:translateY(-4px); box-shadow:0 8px 24px rgba(0,0,0,0.09); }
        .related-img { width:100%; height:130px; object-fit:cover; }
        .related-placeholder {
            width:100%; height:130px;
            background:linear-gradient(135deg,#eff6ff,#dbeafe);
            display:flex; align-items:center; justify-content:center; font-size:36px;
        }
        .related-body { padding:14px; }
        .related-body h4 { font-size:14px; font-weight:700; margin-bottom:4px; line-height:1.4; }
        .related-body p  { font-size:12px; color:var(--text-muted); }

        /* ── TOAST ── */
        .toast {
            position:fixed; bottom:28px; right:28px; padding:13px 22px;
            border-radius:12px; font-size:14px; font-weight:600; z-index:9999;
            opacity:0; transition:0.35s; pointer-events:none;
        }
        .toast.show { opacity:1; }
        .toast-success { background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; }
        .toast-error   { background:#fee2e2; color:#b91c1c; border:1px solid #fecaca; }

        @media(max-width:600px) {
            .container { padding:20px 14px 60px; }
            .res-cover { height:220px; }
            .res-hero-body { padding:20px; }
            .action-bar { gap:8px; }
            .btn { padding:9px 16px; font-size:13px; }
            .related-grid { grid-template-columns:1fr 1fr; }
        }
    </style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<div class="container">
    <a href="${pageContext.request.contextPath}/resources" class="back-link">
        <i class="fa-solid fa-arrow-left"></i> Back to Resources
    </a>

    <%-- ═══ HERO CARD ═══ --%>
    <div class="res-hero">
        <c:choose>
            <c:when test="${not empty resource.coverImage}">
                <img class="res-cover"
                     src="${pageContext.request.contextPath}/${resource.coverImage}"
                     alt="${resource.title}"
                     onerror="this.style.display='none'">
            </c:when>
            <c:otherwise>
                <div class="res-cover-placeholder">
                    <c:choose>
                        <c:when test="${resource.type eq 'PDF'}">📄</c:when>
                        <c:when test="${resource.type eq 'Video'}">🎥</c:when>
                        <c:when test="${resource.type eq 'Ebook'}">📚</c:when>
                        <c:when test="${resource.type eq 'Course'}">🎓</c:when>
                        <c:when test="${resource.type eq 'Tool'}">🛠️</c:when>
                        <c:otherwise>🔗</c:otherwise>
                    </c:choose>
                </div>
            </c:otherwise>
        </c:choose>

        <div class="res-hero-body">
            <span class="type-badge badge-${resource.type.toLowerCase()}">${resource.type}</span>
            <h1>${resource.title}</h1>
            <div class="res-meta">
                <span><i class="fa-regular fa-user"></i>${not empty resource.authorName ? resource.authorName : 'Author'}</span>
                <span><i class="fa-regular fa-calendar"></i><fmt:formatDate value="${resource.createdAt}" pattern="MMMM dd, yyyy"/></span>
                <span><i class="fa-solid fa-download"></i>${resource.downloads} downloads</span>
                <span><i class="fa-regular fa-heart"></i><span id="likeCount">${likeCount}</span> likes</span>
                <span><i class="fa-regular fa-comment"></i><span id="commentCount">${commentCount}</span> comments</span>
            </div>
            <p class="res-description">${resource.description}</p>

            <%-- ACTION BAR ─────────────────────────────────────────── --%>
            <div class="action-bar">
                <%-- View / Open --%>
                <c:choose>
                    <c:when test="${not empty resource.filePath}">
                        <button class="btn btn-primary" onclick="toggleViewer()">
                            <i class="fa-regular fa-eye"></i> <span id="viewBtnLabel">View Resource</span>
                        </button>
                    </c:when>
                    <c:when test="${not empty resource.externalUrl}">
                        <a href="${resource.externalUrl}" target="_blank" class="btn btn-primary">
                            <i class="fa-solid fa-arrow-up-right-from-square"></i> Open Resource
                        </a>
                    </c:when>
                </c:choose>

                <%-- Download ─────────────────────────────────────────── --%>
                <c:choose>
                    <c:when test="${not empty sessionScope.userEmail}">
                        <a href="${pageContext.request.contextPath}/resource/download/${resource.id}"
                           class="btn btn-download">
                            <i class="fa-solid fa-download"></i> Download
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/auth/login?error=login_required"
                           class="btn btn-download">
                            <i class="fa-solid fa-lock"></i> Login to Download
                        </a>
                    </c:otherwise>
                </c:choose>

                <%-- Like ─────────────────────────────────────────────── --%>
                <c:choose>
                    <c:when test="${not empty sessionScope.userEmail}">
                        <button class="btn btn-like ${isLiked ? 'liked' : ''}"
                                id="likeBtn"
                                data-id="${resource.id}"
                                data-type="resource"
                                onclick="handleLike(this)">
                            <i class="${isLiked ? 'fa-solid' : 'fa-regular'} fa-heart"></i>
                            <span>${isLiked ? 'Liked' : 'Like'}</span>
                        </button>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/auth/login?error=login_required"
                           class="btn btn-like">
                            <i class="fa-regular fa-heart"></i> Like
                        </a>
                    </c:otherwise>
                </c:choose>

                <%-- Share ─────────────────────────────────────────────── --%>
                <button class="btn btn-share" onclick="handleShare()">
                    <i class="fa-regular fa-share-from-square"></i> Share
                </button>
            </div>

            <%-- INLINE FILE VIEWER (PDF / DOC) ─────────────────────── --%>
            <c:if test="${not empty resource.filePath}">
            <div class="file-viewer" id="fileViewer">
                <div class="viewer-header">
                    <h4><i class="fa-regular fa-file"></i> &nbsp;${resource.title}</h4>
                    <button class="viewer-close-btn" onclick="toggleViewer()">✕ Close</button>
                </div>
                <iframe class="viewer-iframe"
                        id="viewerIframe"
                        src=""
                        allowfullscreen></iframe>
            </div>
            </c:if>
        </div>
    </div>

    <%-- ═══ COMMENTS ═══ --%>
    <div class="comments-section">
        <h2><i class="fa-regular fa-comments"></i> Comments
            (<span id="commentCount2">${commentCount}</span>)
        </h2>

        <c:choose>
            <c:when test="${not empty sessionScope.userEmail}">
                <div class="comment-form">
                    <textarea id="commentInput" placeholder="Share your thoughts about this resource..."></textarea>
                    <button class="comment-submit" onclick="postComment(${resource.id})">Post</button>
                </div>
            </c:when>
            <c:otherwise>
                <div class="login-prompt">
                    <i class="fa-regular fa-comment-dots" style="font-size:22px;display:block;margin-bottom:8px;"></i>
                    <strong>Want to join the discussion?</strong><br>
                    <a href="${pageContext.request.contextPath}/auth/login?error=login_required">Sign in</a>
                    to post a comment.
                </div>
            </c:otherwise>
        </c:choose>

        <div id="commentsContainer">
            <c:forEach items="${comments}" var="c">
            <div class="comment-item">
                <img class="comment-avatar"
                     src="${pageContext.request.contextPath}/${not empty c.userPhoto ? c.userPhoto : 'assets/images/default-user.png'}"
                     onerror="this.src='https://i.pravatar.cc/42'">
                <div class="comment-body">
                    <div class="comment-name">${c.userName}</div>
                    <div class="comment-date">
                        <fmt:formatDate value="${c.createdAt}" pattern="MMM dd, yyyy · hh:mm a"/>
                    </div>
                    <p class="comment-text">${c.comment}</p>
                </div>
            </div>
            </c:forEach>
        </div>
    </div>

    <%-- ═══ RELATED RESOURCES ═══ --%>
    <c:if test="${not empty related}">
    <div class="related-section">
        <h2>Related Resources</h2>
        <div class="related-grid">
            <c:forEach items="${related}" var="r">
            <a href="${pageContext.request.contextPath}/resource/${r.id}" class="related-card">
                <c:choose>
                    <c:when test="${not empty r.coverImage}">
                        <img class="related-img"
                             src="${pageContext.request.contextPath}/${r.coverImage}"
                             alt="${r.title}"
                             onerror="this.style.display='none'">
                    </c:when>
                    <c:otherwise>
                        <div class="related-placeholder">
                            <c:choose>
                                <c:when test="${r.type eq 'PDF'}">📄</c:when>
                                <c:when test="${r.type eq 'Video'}">🎥</c:when>
                                <c:when test="${r.type eq 'Ebook'}">📚</c:when>
                                <c:otherwise>🔗</c:otherwise>
                            </c:choose>
                        </div>
                    </c:otherwise>
                </c:choose>
                <div class="related-body">
                    <h4>${r.title}</h4>
                    <p>${r.type} · By ${not empty r.authorName ? r.authorName : 'Author'}</p>
                </div>
            </a>
            </c:forEach>
        </div>
    </div>
    </c:if>
</div>

<div class="toast" id="toast"></div>
<jsp:include page="footer.jsp" />

<script>
    const CTX       = '${pageContext.request.contextPath}';
    const FILE_PATH = '${not empty resource.filePath ? pageContext.request.contextPath.concat("/").concat(resource.filePath) : ""}';
    const FILE_EXT  = FILE_PATH.split('.').pop().toLowerCase();

    // ── Inline viewer toggle ──────────────────────────────────
    let viewerOpen = false;
    function toggleViewer() {
        const viewer = document.getElementById('fileViewer');
        const iframe = document.getElementById('viewerIframe');
        const label  = document.getElementById('viewBtnLabel');
        viewerOpen = !viewerOpen;
        if (viewerOpen) {
            viewer.classList.add('open');
            label.textContent = 'Close Viewer';
            // Load the file
            if (FILE_EXT === 'pdf') {
                iframe.src = FILE_PATH;
            } else if (FILE_EXT === 'doc' || FILE_EXT === 'docx') {
                iframe.src = 'https://docs.google.com/gview?url='
                             + encodeURIComponent(window.location.origin + FILE_PATH)
                             + '&embedded=true';
            } else {
                iframe.src = FILE_PATH;
            }
            viewer.scrollIntoView({ behavior:'smooth', block:'nearest' });
        } else {
            viewer.classList.remove('open');
            iframe.src = '';
            label.textContent = 'View Resource';
        }
    }

    // ── Like ──────────────────────────────────────────────────
    function handleLike(btn) {
        fetch(CTX + '/interact/like', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'contentId=' + btn.dataset.id + '&contentType=' + btn.dataset.type
        })
        .then(r => r.text())
        .then(res => {
            const [state, count] = res.split(':');
            const icon  = btn.querySelector('i');
            const label = btn.querySelector('span');
            if (state === 'liked') {
                btn.classList.add('liked');
                icon.className = 'fa-solid fa-heart';
                label.textContent = 'Liked';
            } else {
                btn.classList.remove('liked');
                icon.className = 'fa-regular fa-heart';
                label.textContent = 'Like';
            }
            document.getElementById('likeCount').textContent = count;
        });
    }

    // ── Post comment ──────────────────────────────────────────
    function postComment(resourceId) {
        const input   = document.getElementById('commentInput');
        const comment = input.value.trim();
        if (!comment) { showToast('Write something first!', 'error'); return; }

        fetch(CTX + '/interact/comment', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'contentId=' + resourceId + '&contentType=resource&comment=' + encodeURIComponent(comment)
        })
        .then(r => r.text())
        .then(data => {
            if (data === 'success') {
                const container = document.getElementById('commentsContainer');
                const now = new Date().toLocaleString('en-US',
                    {month:'short',day:'2-digit',year:'numeric',hour:'2-digit',minute:'2-digit'});
                container.insertAdjacentHTML('afterbegin', `
                    <div class="comment-item">
                        <img class="comment-avatar"
                             src="${CTX}/assets/images/default-user.png"
                             onerror="this.src='https://i.pravatar.cc/42'">
                        <div class="comment-body">
                            <div class="comment-name">${'${sessionScope.user.fullName}'}</div>
                            <div class="comment-date">${'${now}'}</div>
                            <p class="comment-text">${'${comment}'}</p>
                        </div>
                    </div>
                `);
                // Update counts
                ['commentCount','commentCount2'].forEach(id => {
                    const el = document.getElementById(id);
                    if (el) el.textContent = parseInt(el.textContent) + 1;
                });
                input.value = '';
                showToast('Comment posted!', 'success');
            } else {
                showToast('Failed to post. Try again.', 'error');
            }
        });
    }

    // ── Share ─────────────────────────────────────────────────
    function handleShare() {
        navigator.clipboard.writeText(window.location.href)
        .then(() => showToast('Link copied to clipboard!', 'success'))
        .catch(() => showToast('Copy this URL: ' + window.location.href, 'error'));
    }

    // ── Toast ─────────────────────────────────────────────────
    function showToast(msg, type) {
        const t = document.getElementById('toast');
        t.textContent = msg;
        t.className   = 'toast toast-' + type;
        t.classList.add('show');
        setTimeout(() => t.classList.remove('show'), 3000);
    }
</script>
</body>
</html>
