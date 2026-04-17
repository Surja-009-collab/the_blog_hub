<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
<script>



const CTX = document.getElementById('ctxPath')?.value || '';


function getCSRF() {
    const meta = document.querySelector('meta[name="_csrf"]');
    return meta ? meta.getAttribute('content') : '';
}

// ─────────────────────────────────────────────────────────────
//  1. VIEW TRACKING
//  Fire-and-forget: call once when page loads
// ─────────────────────────────────────────────────────────────
function trackView(contentId, contentType) {
    fetch(`${CTX}/interact/view`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: `contentId=${contentId}&contentType=${contentType}`
    })
    .then(r => r.json())
    .then(data => {
        // Update view count in UI if element exists
        const viewEl = document.getElementById(`viewCount-${contentId}`);
        if (viewEl && data.count !== undefined) {
            viewEl.textContent = formatCount(data.count);
        }
    })
    .catch(() => {}); // Silent fail — view tracking is non-critical
}

// ─────────────────────────────────────────────────────────────
//  2. LIKE / UNLIKE
//  Optimistic UI: update count immediately, rollback on error
// ─────────────────────────────────────────────────────────────
function toggleLike(contentId, contentType) {
    const btn        = document.getElementById(`likeBtn-${contentId}`);
    const countEl    = document.getElementById(`likeCount-${contentId}`);
    const isLiked    = btn.dataset.liked === 'true';

    // Optimistic update
    const currentCount = parseInt(countEl.textContent) || 0;
    btn.dataset.liked  = (!isLiked).toString();
    countEl.textContent = formatCount(isLiked ? currentCount - 1 : currentCount + 1);
    updateLikeBtn(btn, !isLiked);

    fetch(`${CTX}/interact/like`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: `contentId=${contentId}&contentType=${contentType}`
    })
    .then(r => r.json())
    .then(data => {
        if (data.status === 'login_required') {
            // Rollback optimistic update
            btn.dataset.liked = isLiked.toString();
            countEl.textContent = formatCount(currentCount);
            updateLikeBtn(btn, isLiked);
            showLoginPrompt();
            return;
        }
        if (data.status === 'ok') {
            // Sync with real server count
            countEl.textContent = formatCount(data.count);
            btn.dataset.liked   = (data.action === 'liked').toString();
            updateLikeBtn(btn, data.action === 'liked');
            showToast(data.action === 'liked' ? '❤️ Liked!' : '🤍 Like removed');
        }
    })
    .catch(() => {
        // Rollback on network error
        btn.dataset.liked = isLiked.toString();
        countEl.textContent = formatCount(currentCount);
        updateLikeBtn(btn, isLiked);
        showToast('❌ Something went wrong. Try again.', 'error');
    });
}

function updateLikeBtn(btn, isLiked) {
    const icon = btn.querySelector('.like-icon');
    if (icon) icon.textContent = isLiked ? '❤️' : '🤍';
    btn.classList.toggle('liked', isLiked);
}

// ─────────────────────────────────────────────────────────────
//  3. COMMENTS
// ─────────────────────────────────────────────────────────────

/** Toggle the comment panel open/closed */
function toggleComments(contentId) {
    const panel = document.getElementById(`commentPanel-${contentId}`);
    if (!panel) return;
    const isOpen = panel.style.display === 'block';
    panel.style.display = isOpen ? 'none' : 'block';
    if (!isOpen) {
        const input = panel.querySelector('.comment-input');
        if (input) input.focus();
    }
}

/** Submit comment via AJAX */
function submitComment(contentId, contentType) {
    const input   = document.getElementById(`commentInput-${contentId}`);
    const btn     = document.getElementById(`commentSubmitBtn-${contentId}`);
    const list    = document.getElementById(`commentList-${contentId}`);
    const countEl = document.getElementById(`commentCount-${contentId}`);

    const text = input.value.trim();
    if (!text) {
        showToast('Please write a comment first.', 'warning');
        input.focus();
        return;
    }

    // Disable button during request
    btn.disabled = true;
    btn.textContent = 'Posting...';

    fetch(`${CTX}/interact/comment`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: `contentId=${contentId}&contentType=${contentType}&comment=${encodeURIComponent(text)}`
    })
    .then(r => r.json())
    .then(data => {
        if (data.status === 'login_required') {
            showLoginPrompt();
            return;
        }
        if (data.status === 'ok') {
            // Prepend new comment to list (newest first)
            const commentHTML = buildCommentHTML(data, CTX);
            if (list) list.insertAdjacentHTML('afterbegin', commentHTML);

            // Update comment count
            if (countEl) countEl.textContent = formatCount(data.count);

            // Clear input
            input.value = '';
            showToast('💬 Comment posted!');
        } else {
            showToast(data.message || 'Failed to post comment.', 'error');
        }
    })
    .catch(() => showToast('Network error. Try again.', 'error'))
    .finally(() => {
        btn.disabled = false;
        btn.textContent = 'Post';
    });
}

/** Delete a comment (own or admin) */
function deleteComment(commentId, elementId) {
    if (!confirm('Delete this comment?')) return;

    fetch(`${CTX}/interact/delete-comment`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: `commentId=${commentId}`
    })
    .then(r => r.json())
    .then(data => {
        if (data.status === 'ok') {
            const el = document.getElementById(elementId);
            if (el) {
                el.style.opacity = '0';
                el.style.transition = 'opacity 0.3s';
                setTimeout(() => el.remove(), 300);
            }
            showToast('Comment deleted.');
        }
    });
}

/** Build comment HTML from AJAX response */
function buildCommentHTML(data, ctx) {
    const picSrc = `${ctx}/uploads/profiles/${data.userPic}`;
    const avatarFallback = `https://ui-avatars.com/api/?name=${encodeURIComponent(data.userName)}&background=3b82f6&color=fff&size=36`;
    return `
    <div class="comment-item" style="display:flex;gap:12px;padding:14px 0;border-bottom:1px solid #f1f5f9;animation:fadeIn 0.3s ease;">
        <img src="${picSrc}" onerror="this.src='${avatarFallback}'"
             style="width:36px;height:36px;border-radius:50%;object-fit:cover;flex-shrink:0;">
        <div style="flex:1;">
            <div style="font-weight:600;font-size:14px;">${escapeHTML(data.userName)}</div>
            <div style="font-size:12px;color:#94a3b8;margin-bottom:4px;">${data.time}</div>
            <div style="font-size:14px;color:#374151;line-height:1.5;">${escapeHTML(data.comment)}</div>
        </div>
    </div>`;
}

// ─────────────────────────────────────────────────────────────
//  4. SHARE
// ─────────────────────────────────────────────────────────────
function shareContent(contentId, contentType, shareUrl) {
    const countEl = document.getElementById(`shareCount-${contentId}`);

    // Check login (handled server-side, but show prompt early)
    const loggedIn = document.getElementById('isLoggedIn')?.value === 'true';

    // Build share URL
    const fullUrl = shareUrl || window.location.href;

    // Try Web Share API first (mobile native)
    if (navigator.share) {
        navigator.share({
            title: document.title,
            url:   fullUrl
        }).then(() => {
            recordShare(contentId, contentType, 'native', countEl);
        }).catch(() => {}); // User cancelled — don't record
        return;
    }

    // Desktop fallback — show share panel
    showSharePanel(contentId, contentType, fullUrl, countEl, loggedIn);
}

function showSharePanel(contentId, contentType, url, countEl, loggedIn) {
    // Remove existing panel
    document.getElementById('sharePanel')?.remove();

    const panel = document.createElement('div');
    panel.id = 'sharePanel';
    panel.style.cssText = `
        position:fixed;bottom:24px;right:24px;background:white;
        border-radius:16px;padding:20px 24px;box-shadow:0 8px 40px rgba(0,0,0,0.15);
        z-index:9999;min-width:280px;font-family:'Poppins',sans-serif;
        animation:slideUp 0.3s ease;
    `;
    panel.innerHTML = `
        <div style="font-weight:700;font-size:15px;margin-bottom:12px;">🔗 Share This</div>
        <div style="display:flex;gap:10px;margin-bottom:14px;flex-wrap:wrap;">
            <button onclick="shareTo('${url}','twitter','${contentId}','${contentType}')" style="${shareBtnStyle('#1DA1F2')}">🐦 Twitter</button>
            <button onclick="shareTo('${url}','whatsapp','${contentId}','${contentType}')" style="${shareBtnStyle('#25D366')}">💬 WhatsApp</button>
            <button onclick="shareTo('${url}','linkedin','${contentId}','${contentType}')" style="${shareBtnStyle('#0077B5')}">💼 LinkedIn</button>
        </div>
        <div style="display:flex;gap:8px;">
            <input id="shareLinkInput" type="text" value="${url}"
                   style="flex:1;padding:8px 12px;border:1.5px solid #e2e8f0;border-radius:8px;font-size:12px;outline:none;">
            <button onclick="copyLink('${contentId}','${contentType}')" 
                    style="padding:8px 14px;background:#3b82f6;color:white;border:none;border-radius:8px;font-weight:600;cursor:pointer;font-size:12px;">
                Copy
            </button>
        </div>
        <button onclick="document.getElementById('sharePanel').remove()"
                style="position:absolute;top:10px;right:14px;background:none;border:none;font-size:18px;cursor:pointer;color:#94a3b8;">✕</button>
    `;
    document.body.appendChild(panel);

    // Close on outside click
    setTimeout(() => {
        document.addEventListener('click', function closeFn(e) {
            if (!panel.contains(e.target)) {
                panel.remove();
                document.removeEventListener('click', closeFn);
            }
        });
    }, 200);
}

function shareTo(url, platform, contentId, contentType) {
    let shareUrl;
    const encoded = encodeURIComponent(url);
    const title   = encodeURIComponent(document.title);

    switch(platform) {
        case 'twitter':  shareUrl = `https://twitter.com/intent/tweet?url=${encoded}&text=${title}`; break;
        case 'whatsapp': shareUrl = `https://wa.me/?text=${title}%20${encoded}`; break;
        case 'linkedin': shareUrl = `https://www.linkedin.com/sharing/share-offsite/?url=${encoded}`; break;
        default: return;
    }

    window.open(shareUrl, '_blank', 'width=600,height=400');
    recordShare(contentId, contentType, platform, document.getElementById(`shareCount-${contentId}`));
    document.getElementById('sharePanel')?.remove();
}

function copyLink(contentId, contentType) {
    const input = document.getElementById('shareLinkInput');
    navigator.clipboard.writeText(input.value).then(() => {
        showToast('🔗 Link copied to clipboard!');
        recordShare(contentId, contentType, 'link', document.getElementById(`shareCount-${contentId}`));
        document.getElementById('sharePanel')?.remove();
    }).catch(() => {
        input.select();
        document.execCommand('copy'); // Fallback
        showToast('🔗 Link copied!');
    });
}

function recordShare(contentId, contentType, platform, countEl) {
    fetch(`${CTX}/interact/share`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: `contentId=${contentId}&contentType=${contentType}&platform=${platform}`
    })
    .then(r => r.json())
    .then(data => {
        if (data.status === 'ok' && countEl) {
            countEl.textContent = formatCount(data.count);
        }
    })
    .catch(() => {});
}

// ─────────────────────────────────────────────────────────────
//  5. UTILITIES
// ─────────────────────────────────────────────────────────────

/** Format large numbers: 1200 → 1.2K */
function formatCount(n) {
    if (n >= 1000000) return (n / 1000000).toFixed(1) + 'M';
    if (n >= 1000)    return (n / 1000).toFixed(1) + 'K';
    return n.toString();
}

/** Escape HTML to prevent XSS in dynamically inserted content */
function escapeHTML(str) {
    const div = document.createElement('div');
    div.appendChild(document.createTextNode(str));
    return div.innerHTML;
}

/** Toast notification (auto-dismiss after 3s) */
function showToast(message, type = 'success') {
    document.getElementById('bhToast')?.remove();

    const colors = {
        success: { bg: '#f0fdf4', border: '#bbf7d0', text: '#166534' },
        error:   { bg: '#fef2f2', border: '#fecaca', text: '#dc2626' },
        warning: { bg: '#fffbeb', border: '#fde68a', text: '#92400e' }
    };
    const c = colors[type] || colors.success;

    const toast = document.createElement('div');
    toast.id = 'bhToast';
    toast.style.cssText = `
        position:fixed;top:20px;right:20px;
        background:${c.bg};border:1px solid ${c.border};color:${c.text};
        padding:12px 20px;border-radius:12px;font-size:14px;font-weight:500;
        box-shadow:0 4px 20px rgba(0,0,0,0.1);z-index:99999;
        font-family:'Poppins',sans-serif;animation:slideIn 0.3s ease;
        max-width:300px;
    `;
    toast.textContent = message;
    document.body.appendChild(toast);
    setTimeout(() => toast?.remove(), 3000);
}

/** Redirect to login with current URL as return target */
function showLoginPrompt() {
    const currentUrl = encodeURIComponent(window.location.href);
    if (confirm('You need to be logged in to do this.\n\nGo to login page?')) {
        window.location.href = `${CTX}/auth/login?redirect=${currentUrl}`;
    }
}

function shareBtnStyle(bg) {
    return `background:${bg};color:white;border:none;padding:8px 14px;border-radius:8px;font-size:12px;font-weight:600;cursor:pointer;`;
}

// ─────────────────────────────────────────────────────────────
//  6. CSS ANIMATIONS (injected once)
// ─────────────────────────────────────────────────────────────
(function injectStyles() {
    if (document.getElementById('bhInteractionStyles')) return;
    const style = document.createElement('style');
    style.id = 'bhInteractionStyles';
    style.textContent = `
        @keyframes fadeIn  { from { opacity:0; transform:translateY(-8px); } to { opacity:1; transform:translateY(0); } }
        @keyframes slideIn { from { opacity:0; transform:translateX(20px); } to { opacity:1; transform:translateX(0); } }
        @keyframes slideUp { from { opacity:0; transform:translateY(20px); } to { opacity:1; transform:translateY(0); } }
        .like-btn { transition: transform 0.15s ease; }
        .like-btn:active { transform: scale(0.9); }
        .like-btn.liked .like-icon { animation: pop 0.3s ease; }
        @keyframes pop { 0%,100% { transform:scale(1); } 50% { transform:scale(1.4); } }
        .comment-panel { animation: fadeIn 0.25s ease; }
        .interaction-bar { display:flex; gap:6px; align-items:center; flex-wrap:wrap; }
        .int-btn {
            display:inline-flex; align-items:center; gap:6px;
            padding:8px 16px; border-radius:25px;
            border:1.5px solid #e2e8f0; background:white;
            cursor:pointer; font-size:13px; font-weight:600;
            color:#64748b; transition:all 0.2s ease;
            font-family:'Poppins',sans-serif;
        }
        .int-btn:hover { border-color:#3b82f6; color:#3b82f6; background:#eff6ff; }
        .int-btn.liked { background:#fef2f2; border-color:#f43f5e; color:#f43f5e; }
        .comment-input-wrapper { padding:16px; background:#f8fafc; border-radius:12px; margin-top:12px; }
        .comment-input {
            width:100%; padding:10px 14px; border:1.5px solid #e2e8f0;
            border-radius:10px; font-size:13px; resize:none; outline:none;
            font-family:'Poppins',sans-serif; transition:border 0.2s;
        }
        .comment-input:focus { border-color:#3b82f6; }
        .comment-submit {
            margin-top:8px; padding:9px 20px; background:#3b82f6;
            color:white; border:none; border-radius:10px;
            font-weight:600; font-size:13px; cursor:pointer; transition:0.2s;
        }
        .comment-submit:hover { background:#2563eb; }
        .comment-submit:disabled { opacity:0.6; cursor:not-allowed; }
    `;
    document.head.appendChild(style);
})();
</script>
</body>
</html>