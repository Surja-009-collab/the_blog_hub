<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${blog.title} - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Merriweather:ital,wght@0,300;0,400;0,700;1,400&family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <style>
        :root{
            --primary:#3b82f6; --primary-dark:#2563eb;
            --text-dark:#111827; --text-body:#374151; --text-muted:#6b7280;
            --bg:#f9fafb; --border:#e5e7eb; --white:#fff;
            --shadow:0 1px 4px rgba(0,0,0,0.06);
        }
        *,*::before,*::after{margin:0;padding:0;box-sizing:border-box;}
        body{font-family:'Poppins',sans-serif;background:var(--bg);color:var(--text-dark);}
        .page-wrap{max-width:760px;margin:0 auto;padding:36px 20px 80px;}
        .back-link{display:inline-flex;align-items:center;gap:6px;color:var(--text-muted);text-decoration:none;font-size:13px;font-weight:500;padding:7px 14px;background:white;border:1px solid var(--border);border-radius:8px;margin-bottom:28px;transition:.2s;}
        .back-link:hover{border-color:var(--primary);color:var(--primary);}
        .cat-badge{display:inline-block;background:#eff6ff;color:var(--primary);font-size:11px;font-weight:700;padding:4px 12px;border-radius:20px;text-transform:uppercase;margin-bottom:12px;}
        .article-title{font-family:'Merriweather',serif;font-size:clamp(22px,3.5vw,34px);font-weight:700;line-height:1.3;margin-bottom:18px;}
        .article-meta{display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:22px;}
        .meta-av{width:42px;height:42px;border-radius:50%;object-fit:cover;border:2px solid var(--border);flex-shrink:0;}
        .meta-author{font-size:14px;font-weight:600;}
        .meta-sub{font-size:12px;color:var(--text-muted);display:flex;align-items:center;gap:8px;margin-top:2px;}
        .interact-bar{display:flex;align-items:center;gap:4px;padding:12px 16px;background:white;border:1px solid #f3f4f6;border-radius:12px;box-shadow:var(--shadow);margin-bottom:28px;flex-wrap:wrap;}
        .ibar-btn{display:flex;align-items:center;gap:6px;padding:7px 13px;border-radius:8px;font-size:13px;font-weight:500;color:var(--text-muted);background:none;border:none;cursor:pointer;font-family:'Poppins',sans-serif;transition:.2s;text-decoration:none;}
        .ibar-btn:hover{background:#f3f4f6;color:var(--primary);}
        .ibar-btn.liked{color:#ef4444;}
        .ibar-btn.liked i{color:#ef4444;}
        .ibar-sep{color:var(--border);font-size:16px;user-select:none;}
        .featured-img{width:100%;border-radius:14px;overflow:hidden;margin-bottom:28px;max-height:420px;}
        .featured-img img{width:100%;height:100%;object-fit:cover;display:block;}
        .blog-content{font-family:'Merriweather',serif;font-size:16px;line-height:1.9;color:var(--text-body);}
        .blog-content p{margin-bottom:20px;}
        .author-card{display:flex;gap:16px;align-items:center;padding:20px 22px;background:white;border-radius:14px;border:1px solid #f3f4f6;box-shadow:var(--shadow);margin-top:36px;}
        .author-card img{width:54px;height:54px;border-radius:50%;object-fit:cover;flex-shrink:0;border:2px solid var(--border);}
        .author-card h4{font-size:15px;font-weight:700;margin-bottom:3px;}
        .author-card p{font-size:12px;color:var(--text-muted);line-height:1.6;}

        /* ── COMMENTS ── */
        .comments-section{margin-top:44px;}
        .comments-section>h2{font-size:18px;font-weight:700;margin-bottom:18px;padding-bottom:12px;border-bottom:2px solid #f3f4f6;}
        .comment-form{display:flex;gap:10px;margin-bottom:28px;}
        .comment-form input{flex:1;padding:12px 15px;border-radius:10px;border:1.5px solid var(--border);font-family:'Poppins',sans-serif;font-size:14px;outline:none;transition:.2s;background:white;}
        .comment-form input:focus{border-color:var(--primary);}
        .post-btn{padding:12px 18px;background:var(--primary);color:white;border:none;border-radius:10px;font-size:13px;font-weight:600;cursor:pointer;font-family:'Poppins',sans-serif;transition:.2s;white-space:nowrap;}
        .post-btn:hover{background:var(--primary-dark);}
        .login-prompt{background:#eff6ff;border:1.5px solid #bfdbfe;border-radius:12px;padding:20px;text-align:center;font-size:14px;color:#1e40af;margin-bottom:24px;}
        .login-prompt i{font-size:24px;display:block;margin-bottom:8px;}
        .login-prompt a{color:var(--primary);font-weight:600;}

        /* Comment items */
        .comment-item{display:flex;gap:11px;margin-bottom:18px;}
        .comment-av{width:38px;height:38px;border-radius:50%;object-fit:cover;flex-shrink:0;border:2px solid var(--border);}
        .comment-bubble{background:white;padding:13px 16px;border-radius:12px;border:1px solid #f3f4f6;flex:1;}
        .comment-name{font-size:13px;font-weight:700;margin-bottom:1px;}
        .comment-date{font-size:11px;color:#9ca3af;margin-bottom:6px;}
        .comment-text{font-size:13px;color:var(--text-body);line-height:1.6;}
        .comment-actions{display:flex;align-items:center;gap:12px;margin-top:9px;}
        .cmt-btn{background:none;border:none;cursor:pointer;font-size:12px;color:#9ca3af;display:flex;align-items:center;gap:4px;font-family:'Poppins',sans-serif;padding:0;transition:.2s;}
        .cmt-btn:hover{color:var(--primary);}
        .cmt-btn.liked{color:#ef4444;}
        .cmt-btn.liked i{color:#ef4444;}

        /* Reply form */
        .reply-form{display:none;gap:8px;margin-top:10px;align-items:center;}
        .reply-form.open{display:flex;}
        .reply-form input{flex:1;padding:9px 13px;border-radius:9px;border:1.5px solid var(--border);font-family:'Poppins',sans-serif;font-size:13px;outline:none;transition:.2s;background:#f9fafb;}
        .reply-form input:focus{border-color:var(--primary);}
        .reply-btn{padding:9px 14px;background:var(--primary);color:white;border:none;border-radius:9px;font-size:12px;font-weight:600;cursor:pointer;font-family:'Poppins',sans-serif;white-space:nowrap;}

        /* Replies */
        .replies-list{margin-top:12px;margin-left:14px;border-left:2px solid #f0f0f0;padding-left:14px;}
        .reply-item{display:flex;gap:9px;margin-bottom:12px;}
        .reply-av{width:30px;height:30px;border-radius:50%;object-fit:cover;flex-shrink:0;border:2px solid var(--border);}
        .reply-bubble{background:#f9fafb;padding:10px 14px;border-radius:10px;border:1px solid #f3f4f6;flex:1;}
        .reply-bubble .comment-name{font-size:12px;}
        .reply-bubble .comment-date{font-size:10px;}
        .reply-bubble .comment-text{font-size:12px;}
        .reply-bubble .comment-actions{margin-top:7px;}

        /* Related */
        .related-section{margin-top:50px;}
        .related-section h2{font-size:18px;font-weight:700;margin-bottom:18px;text-align:center;}
        .related-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:16px;}
        .related-card{background:white;border-radius:12px;overflow:hidden;border:1px solid #f3f4f6;text-decoration:none;color:inherit;transition:.25s;display:flex;flex-direction:column;}
        .related-card:hover{transform:translateY(-3px);box-shadow:0 6px 20px rgba(0,0,0,0.08);}
        .related-card img{width:100%;height:110px;object-fit:cover;display:block;}
        .related-ph{width:100%;height:110px;background:linear-gradient(135deg,#dbeafe,#ede9fe);display:flex;align-items:center;justify-content:center;font-size:28px;color:#93c5fd;}
        .related-body{padding:12px;}
        .related-body h4{font-size:12px;font-weight:700;line-height:1.4;margin-bottom:3px;}
        .related-body p{font-size:10px;color:var(--text-muted);}
        .toast{position:fixed;bottom:24px;right:24px;background:#1e293b;color:white;padding:10px 18px;border-radius:8px;font-size:13px;z-index:9999;opacity:0;transition:.3s;pointer-events:none;}
        .toast.show{opacity:1;}
        @media(max-width:600px){.page-wrap{padding:20px 13px 60px;}.interact-bar{gap:2px;}.ibar-btn{padding:6px 10px;font-size:12px;}}
    </style>
</head>
<body>

<%--
  SHARED blog_details.jsp used by:
    author/blog_details  — role = author / admin
    viewer/blog_details  — role = viewer
    visitor/blog_details — not logged in

  isLoggedIn = viewer or author → full like/comment/reply
  isVisitor  = not logged in   → see counts, click → login redirect
--%>
<c:set var="userRole"   value="${sessionScope.userRole}" />
<c:set var="isLoggedIn" value="${not empty sessionScope.userEmail}" />
<c:set var="isViewer"   value="${userRole eq 'viewer'}" />
<c:set var="isAuthor"   value="${userRole eq 'author' or userRole eq 'admin'}" />

<%-- Navbar --%>
<c:choose>
    <c:when test="${isViewer}"><jsp:include page="../viewer/navbar.jsp" /></c:when>
    <c:when test="${isAuthor}"><jsp:include page="navbar.jsp" /></c:when>
    <c:otherwise>             <jsp:include page="../visitor/navbar.jsp" /></c:otherwise>
</c:choose>

<%-- Hidden data element: all server values passed to JS cleanly --%>
<div id="pageData"
     data-blog-id="${blog.id}"
     data-ctx="${pageContext.request.contextPath}"
     data-is-logged-in="${isLoggedIn}"
     data-is-liked="${isLiked}"
     data-login-url="${pageContext.request.contextPath}/auth/login"
     data-username="${not empty sessionScope.user.fullName ? sessionScope.user.fullName : sessionScope.userEmail}"
     data-default-photo="${pageContext.request.contextPath}/assets/images/default-user.png"
     style="display:none;"></div>

<div class="page-wrap">

    <%-- Back link --%>
    <c:choose>
        <c:when test="${isViewer}">
            <a href="${pageContext.request.contextPath}/viewer/blogs" class="back-link"><i class="fa-solid fa-arrow-left"></i> Back</a>
        </c:when>
        <c:when test="${isAuthor}">
            <a href="${pageContext.request.contextPath}/author/explore" class="back-link"><i class="fa-solid fa-arrow-left"></i> Back</a>
        </c:when>
        <c:otherwise>
            <a href="${pageContext.request.contextPath}/blogs" class="back-link"><i class="fa-solid fa-arrow-left"></i> Back to Articles</a>
        </c:otherwise>
    </c:choose>

    <span class="cat-badge">${blog.category}</span>
    <h1 class="article-title">${blog.title}</h1>

    <div class="article-meta">
        <img class="meta-av"
             src="${pageContext.request.contextPath}/${not empty blog.authorPhoto ? blog.authorPhoto : 'assets/images/default-user.png'}"
             alt="${blog.authorName}"
             onerror="this.src='https://ui-avatars.com/api/?name=${blog.authorName}&background=3b82f6&color=fff&size=42'">
        <div>
            <div class="meta-author">By ${not empty blog.authorName ? blog.authorName : blog.authorEmail}</div>
            <div class="meta-sub">
                <fmt:formatDate value="${blog.createdAt}" pattern="MMMM dd, yyyy"/>
                <span>·</span>
                <i class="fa-regular fa-eye"></i> ${blog.views} views
            </div>
        </div>
    </div>

    <%-- INTERACTION BAR --%>
    <div class="interact-bar">
        <c:choose>
            <c:when test="${isLoggedIn}">
                <%-- Logged-in: functional like button — initial state from ${isLiked} --%>
                <button class="ibar-btn${isLiked ? ' liked' : ''}" id="likeBtn"
                        data-id="${blog.id}" data-type="blog" onclick="handleLike(this)">
                    <i class="${isLiked ? 'fa-solid' : 'fa-regular'} fa-heart"
                       style="${isLiked ? 'color:#ef4444;' : ''}"></i>
                    <span id="likeCount">${likeCount}</span> Likes
                </button>
                <span class="ibar-sep">|</span>
                <button class="ibar-btn" onclick="scrollToComments()">
                    <i class="fa-regular fa-comment"></i>
                    <span id="commentCountBtn">${commentCount}</span> Comments
                </button>
            </c:when>
            <c:otherwise>
                <%-- Visitor: show counts, click redirects to login --%>
                <button class="ibar-btn" onclick="redirectToLogin()">
                    <i class="fa-regular fa-heart"></i> <span>${likeCount}</span> Likes
                </button>
                <span class="ibar-sep">|</span>
                <button class="ibar-btn" onclick="redirectToLogin()">
                    <i class="fa-regular fa-comment"></i> <span>${commentCount}</span> Comments
                </button>
            </c:otherwise>
        </c:choose>
        <span class="ibar-sep">|</span>
        <button class="ibar-btn" onclick="handleShare()">
            <i class="fa-regular fa-share-from-square"></i> Share
        </button>
    </div>

    <c:if test="${not empty blog.thumbnail}">
        <div class="featured-img">
            <img src="${pageContext.request.contextPath}/${blog.thumbnail}" alt="${blog.title}"
                 onerror="this.parentElement.style.display='none'">
        </div>
    </c:if>

    <div class="blog-content">${blog.content}</div>

    <div class="author-card">
        <img src="${pageContext.request.contextPath}/${not empty blog.authorPhoto ? blog.authorPhoto : 'assets/images/default-user.png'}"
             alt="${blog.authorName}"
             onerror="this.src='https://ui-avatars.com/api/?name=${blog.authorName}&background=3b82f6&color=fff&size=54'">
        <div>
            <h4>${not empty blog.authorName ? blog.authorName : blog.authorEmail}</h4>
            <p>${not empty blog.authorBio ? blog.authorBio : 'A passionate writer on The Blog Hub.'}</p>
        </div>
    </div>

    <%-- COMMENTS --%>
    <section class="comments-section" id="commentsSection">
        <h2><span id="commentCountH">${commentCount}</span> Comments</h2>

        <c:choose>
            <c:when test="${isLoggedIn}">
                <div class="comment-form">
                    <input type="text" id="commentInput" placeholder="Write a comment...">
                    <button class="post-btn" onclick="submitComment(0, null)">Post</button>
                </div>
            </c:when>
            <c:otherwise>
                <div class="login-prompt">
                    <i class="fa-regular fa-comment-dots"></i>
                    <strong>Want to join the conversation?</strong><br>
                    <a href="${pageContext.request.contextPath}/auth/login">Sign in</a>
                    or
                    <a href="${pageContext.request.contextPath}/auth/register">create an account</a>
                    to comment and reply.
                </div>
            </c:otherwise>
        </c:choose>

        <div id="commentsContainer">
            <p style="text-align:center;color:#94a3b8;font-size:13px;padding:20px 0;">Loading comments…</p>
        </div>
    </section>

    <c:if test="${not empty related}">
    <section class="related-section">
        <h2>Related Posts</h2>
        <div class="related-grid">
            <c:forEach var="r" items="${related}">
            <c:choose>
                <c:when test="${isViewer}">
                    <a href="${pageContext.request.contextPath}/viewer/blog/${r.id}" class="related-card">
                </c:when>
                <c:when test="${isAuthor}">
                    <a href="${pageContext.request.contextPath}/author/blog/${r.id}" class="related-card">
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/blog/${r.id}" class="related-card">
                </c:otherwise>
            </c:choose>
                <c:choose>
                    <c:when test="${not empty r.thumbnail}">
                        <img src="${pageContext.request.contextPath}/${r.thumbnail}" alt="${r.title}"
                             onerror="this.parentElement.innerHTML='<div class=\'related-ph\'><i class=\'fa-regular fa-image\'></i></div>'">
                    </c:when>
                    <c:otherwise><div class="related-ph"><i class="fa-regular fa-image"></i></div></c:otherwise>
                </c:choose>
                <div class="related-body">
                    <h4>${r.title}</h4>
                    <p>${r.category} · ${not empty r.authorName ? r.authorName : 'Author'}</p>
                </div>
            </a>
            </c:forEach>
        </div>
    </section>
    </c:if>

</div>

<div class="toast" id="toast"></div>

<c:choose>
    <c:when test="${isViewer}"><jsp:include page="../viewer/footer.jsp" /></c:when>
    <c:when test="${isAuthor}"><jsp:include page="footer.jsp" /></c:when>
    <c:otherwise>             <jsp:include page="../visitor/footer.jsp" /></c:otherwise>
</c:choose>

<script>
var pd          = document.getElementById('pageData');
var CTX         = pd.getAttribute('data-ctx');
var BLOG_ID     = pd.getAttribute('data-blog-id');
var IS_LOGGED_IN = pd.getAttribute('data-is-logged-in') === 'true';
var LOGIN_URL   = pd.getAttribute('data-login-url');
var USERNAME    = pd.getAttribute('data-username');
var DEF_PHOTO   = pd.getAttribute('data-default-photo');

// ── Redirect visitor to login ────────────────────────────────────
function redirectToLogin() {
    window.location.href = LOGIN_URL + '?error=login_required';
}

// ── LIKE (blog) ──────────────────────────────────────────────────
// Heart is pre-set server-side via ${isLiked} on the button class.
// JS only updates the DOM after the user clicks — no page reload.
function handleLike(btn) {
    if (!IS_LOGGED_IN) { redirectToLogin(); return; }
    if (btn.dataset.pending === 'true') return;
    btn.dataset.pending = 'true';
    fetch(CTX + '/interact/like', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'contentId=' + btn.getAttribute('data-id') + '&contentType=' + btn.getAttribute('data-type')
    })
    .then(function(r){ return r.text(); })
    .then(function(res) {
        if (res === 'login_required') { redirectToLogin(); return; }
        var parts = res.split(':');
        var liked = parts[0] === 'liked';
        var count = parts[1];
        var icon  = btn.querySelector('i');
        btn.classList.toggle('liked', liked);
        icon.className   = liked ? 'fa-solid fa-heart' : 'fa-regular fa-heart';
        icon.style.color = liked ? '#ef4444' : '';
        var el = document.getElementById('likeCount');
        if (el && count) el.textContent = count;
    })
    .finally(function(){ btn.dataset.pending = 'false'; });
}

// ── POST COMMENT / REPLY ─────────────────────────────────────────
// parentId=0 → top-level comment
// parentId=N → reply (DB stores flat under parent comment)
function submitComment(parentId, replyInputId) {
    if (!IS_LOGGED_IN) { redirectToLogin(); return; }
    var inputEl = replyInputId
        ? document.getElementById(replyInputId)
        : document.getElementById('commentInput');
    var text = inputEl ? inputEl.value.trim() : '';
    if (!text) { showToast('Please write something first.'); return; }

    fetch(CTX + '/interact/comment', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'},
        body: 'contentId=' + encodeURIComponent(BLOG_ID) +
              '&contentType=blog' +
              '&comment=' + encodeURIComponent(text) +
              '&parentId=' + encodeURIComponent(parentId || 0)
    })
    .then(function(r){ return r.text(); })
    .then(function(res) {
        if (res === 'success') {
            if (inputEl) inputEl.value = '';
            if (replyInputId) {
                var rf = document.getElementById('rf-' + parentId);
                if (rf) rf.classList.remove('open');
            }
            loadComments();
            showToast('Comment posted!');
        } else if (res === 'login_required') {
            redirectToLogin();
        } else {
            showToast('Could not post comment. Try again.');
        }
    })
    .catch(function(){ showToast('Network error.'); });
}

// ── LIKE A COMMENT ───────────────────────────────────────────────
// likedByCurrentUser is in the JSON from InteractionDAO.getComments(id,type,userId)
// so the heart is already correct on first render — no extra call needed.
function likeComment(btn, commentId) {
    if (!IS_LOGGED_IN) { redirectToLogin(); return; }
    if (btn.dataset.pending === 'true') return;
    btn.dataset.pending = 'true';
    fetch(CTX + '/interact/comment-like', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'commentId=' + commentId
    })
    .then(function(r){ return r.text(); })
    .then(function(res) {
        if (res === 'login_required') { redirectToLogin(); return; }
        var parts = res.split(':');
        var liked = parts[0] === 'liked';
        var count = parts[1] || '0';
        btn.classList.toggle('liked', liked);
        btn.querySelector('i').className = liked ? 'fa-solid fa-heart' : 'fa-regular fa-heart';
        btn.querySelector('.clk-cnt').textContent = count;
    })
    .finally(function(){ btn.dataset.pending = 'false'; });
}

// ── TOGGLE REPLY FORM ────────────────────────────────────────────
function toggleReplyForm(commentId) {
    if (!IS_LOGGED_IN) { redirectToLogin(); return; }
    document.querySelectorAll('.reply-form.open').forEach(function(el){
        if (el.id !== 'rf-' + commentId) el.classList.remove('open');
    });
    var rf = document.getElementById('rf-' + commentId);
    if (!rf) return;
    rf.classList.toggle('open');
    if (rf.classList.contains('open')) {
        var inp = rf.querySelector('input');
        if (inp) inp.focus();
    }
}

// ── LOAD COMMENTS (called on page load + after posting) ──────────
function loadComments() {
    fetch(CTX + '/interact/comment?contentId=' + BLOG_ID + '&contentType=blog')
    .then(function(r){ return r.json(); })
    .then(renderComments)
    .catch(function(){});
}

// ── RENDER COMMENTS ──────────────────────────────────────────────
function renderComments(comments) {
    var container = document.getElementById('commentsContainer');
    if (!container) return;

    var total = countAll(comments);
    var h = document.getElementById('commentCountH');
    var b = document.getElementById('commentCountBtn');
    if (h) h.textContent = total;
    if (b) b.textContent = total;

    if (!comments || comments.length === 0) {
        container.innerHTML = '<p style="text-align:center;color:#94a3b8;font-size:13px;padding:20px 0;">No comments yet. Be the first!</p>';
        return;
    }
    container.innerHTML = comments.map(function(c){ return renderComment(c, false, c.id); }).join('');
}

function countAll(list) {
    if (!list) return 0;
    var n = list.length;
    list.forEach(function(c){ n += countAll(c.replies); });
    return n;
}

// rootId: used so reply-to-reply still attaches to the root comment
// in the DB (flat storage design — all replies under one parent_id).
function renderComment(c, isReply, rootId) {
    var name    = esc(c.userName || 'User');
    var dateStr = c.createdAt
        ? new Date(c.createdAt).toLocaleDateString('en-US',{year:'numeric',month:'short',day:'numeric'})
        : '';
    var text    = esc(c.comment || '');
    var likes   = c.likes || 0;
    // ── likedByCurrentUser comes from JSON (set by InteractionDAO) ──
    var liked   = c.likedByCurrentUser === true;
    var photo   = c.userPhoto
        ? CTX + '/' + c.userPhoto
        : 'https://ui-avatars.com/api/?name=' + encodeURIComponent(c.userName || 'U') + '&background=3b82f6&color=fff&size=38';

    var avClass   = isReply ? 'reply-av'     : 'comment-av';
    var bblClass  = isReply ? 'reply-bubble' : 'comment-bubble';
    var wrapClass = isReply ? 'reply-item'   : 'comment-item';

    // Reply-to-reply uses rootId so DB stays flat
    var replyParentId = isReply ? rootId : c.id;

    // Reply form — only shown if logged in
    var replyFormHtml = IS_LOGGED_IN
        ? '<div class="reply-form" id="rf-' + c.id + '">' +
              '<input type="text" id="ri-' + c.id + '" placeholder="Write a reply..." maxlength="300">' +
              '<button class="reply-btn" onclick="submitComment(' + replyParentId + ',\'ri-' + c.id + '\')">Reply</button>' +
          '</div>'
        : '';

    // Only show nested replies under top-level comments
    var repliesHtml = '';
    if (!isReply && c.replies && c.replies.length > 0) {
        repliesHtml = '<div class="replies-list">' +
            c.replies.map(function(r){ return renderComment(r, true, c.id); }).join('') +
        '</div>';
    }

    return '<div class="' + wrapClass + '">' +
        '<img class="' + avClass + '" src="' + photo + '" alt="' + name + '" ' +
             'onerror="this.src=\'https://ui-avatars.com/api/?name=' + encodeURIComponent(c.userName || 'U') + '&background=3b82f6&color=fff&size=38\'">' +
        '<div style="flex:1;">' +
            '<div class="' + bblClass + '">' +
                '<div class="comment-name">' + name + '</div>' +
                '<div class="comment-date">' + dateStr + '</div>' +
                '<p class="comment-text">' + text + '</p>' +
            '</div>' +
            '<div class="comment-actions">' +
                // Like button — class "liked" pre-set from JSON likedByCurrentUser
                '<button class="cmt-btn' + (liked ? ' liked' : '') + '" ' +
                        'onclick="likeComment(this,' + c.id + ')" data-pending="false">' +
                    '<i class="' + (liked ? 'fa-solid' : 'fa-regular') + ' fa-heart"></i>' +
                    '<span class="clk-cnt">' + likes + '</span>' +
                '</button>' +
                // Reply button — works for top-level AND replies (reply-to-reply)
                '<button class="cmt-btn" onclick="toggleReplyForm(' + c.id + ')">' +
                    '<i class="fa-regular fa-comment"></i> Reply' +
                '</button>' +
            '</div>' +
            replyFormHtml +
            repliesHtml +
        '</div>' +
    '</div>';
}

function handleShare() {
    navigator.clipboard.writeText(window.location.href)
    .then(function(){
        showToast('Link copied to clipboard!');
        fetch(CTX + '/interact/share', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'contentId=' + BLOG_ID + '&contentType=blog&platform=link'
        });
    })
    .catch(function(){ showToast('Copy: ' + window.location.href); });
}

function scrollToComments() {
    var el = document.getElementById('commentsSection');
    if (el) el.scrollIntoView({behavior:'smooth'});
}

function showToast(msg) {
    var t = document.getElementById('toast');
    if (!t) return;
    t.textContent = msg;
    t.classList.add('show');
    setTimeout(function(){ t.classList.remove('show'); }, 3000);
}

function esc(str) {
    var d = document.createElement('div');
    d.appendChild(document.createTextNode(String(str)));
    return d.innerHTML;
}

// Load comments on page ready
loadComments();
</script>
</body>
</html>
