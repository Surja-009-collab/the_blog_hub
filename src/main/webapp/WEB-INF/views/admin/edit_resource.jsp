<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%
    response.setCharacterEncoding("UTF-8");
%>
<%@ taglib prefix="c"  uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Resource - Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <link href="https://cdn.quilljs.com/1.3.7/quill.snow.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body { display:flex; min-height:100vh; background:#f1f5f9; color:#1e293b; font-family:'Sora',sans-serif; }
        .main { flex:1; padding:36px 40px 60px; overflow-y:auto; }

        .page-header { margin-bottom:24px; }
        .page-header h1 { font-size:clamp(22px,2.5vw,30px); color:#0f172a; font-weight:700; }
        .page-header p  { color:#64748b; margin-top:5px; font-size:14px; }

        .notice { display:flex; align-items:flex-start; gap:10px; padding:12px 18px; border-radius:12px; margin-bottom:22px; font-size:13px; font-weight:600; }
        .notice-edit  { background:#eff6ff; border:1px solid #bfdbfe; color:#1e40af; }
        .notice-admin { background:#dcfce7; border:1px solid #bbf7d0; color:#15803d; }
        .notice-error { background:#fee2e2; border:1px solid #fecaca; color:#b91c1c; }

        .editor-grid { display:grid; grid-template-columns:1.6fr 1fr; gap:26px; max-width:1300px; }

        .card { background:#fff; padding:28px; border-radius:18px; border:1px solid #e2e8f0; box-shadow:0 2px 12px rgba(0,0,0,0.04); margin-bottom:20px; }
        .card-title { font-size:15px; font-weight:700; color:#0f172a; margin-bottom:18px; display:flex; align-items:center; gap:8px; }

        .form-group { margin-bottom:20px; }
        .form-group label { display:block; font-weight:700; font-size:13px; margin-bottom:8px; color:#1e293b; }
        .form-group label .req { color:#ef4444; }
        .form-group .hint { font-size:11px; color:#94a3b8; font-weight:400; margin-left:4px; }

        input[type="text"], select {
            width:100%; padding:13px 15px; border-radius:11px;
            border:1.5px solid #e2e8f0; background:#f8fafc;
            font-size:14px; font-family:'Poppins',sans-serif; outline:none; transition:0.2s;
        }
        input:focus, select:focus { border-color:#334155; background:#fff; }
        .invalid { border-color:#ef4444!important; background:#fef2f2!important; }
        .valid { border-color:#22c55e; }
        .err-hint { color:#ef4444; font-size:11px; margin-top:4px; display:none; font-weight:600; }
        .char-count { font-size:11px; color:#94a3b8; text-align:right; margin-top:3px; }

        .ai-row { display:flex; gap:8px; margin-top:8px; flex-wrap:wrap; }
        .btn-ai {
            display:inline-flex; align-items:center; gap:6px;
            padding:7px 14px; background:#f0f4ff; color:#4f46e5;
            border:1px solid #c7d2fe; border-radius:9px; font-size:12px;
            font-weight:600; cursor:pointer; transition:0.2s; font-family:'Poppins',sans-serif;
        }
        .btn-ai:hover { background:#e0e7ff; }
        .btn-ai:disabled { background:#f1f5f9; color:#94a3b8; border-color:#e2e8f0; cursor:not-allowed; }
        .btn-ai .spin { display:none; animation:spin 1s linear infinite; }
        .btn-ai.loading .spin { display:inline; }
        .btn-ai.loading .icon { display:none; }
        @keyframes spin { to { transform:rotate(360deg); } }

        .type-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:10px; }
        .type-btn { padding:12px 8px; border-radius:12px; border:2px solid #e2e8f0; background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s; font-family:'Poppins',sans-serif; }
        .type-btn:hover { border-color:#334155; background:#f1f5f9; }
        .type-btn.selected { border-color:#334155; background:#f1f5f9; }
        .type-btn .icon  { font-size:22px; display:block; margin-bottom:5px; }
        .type-btn .label { font-size:12px; font-weight:700; color:#475569; }
        .type-btn.selected .label { color:#1e293b; }

        .upload-zone { border:2px dashed #cbd5e1; border-radius:14px; padding:20px; text-align:center; cursor:pointer; transition:0.2s; background:#f8fafc; min-height:100px; display:flex; flex-direction:column; align-items:center; justify-content:center; overflow:hidden; }
        .upload-zone:hover { border-color:#334155; background:#f1f5f9; }
        .upload-zone.has-file { border-color:#10b981; background:#f0fdf4; }
        .upload-zone .u-icon { font-size:24px; margin-bottom:6px; }
        .upload-zone p { font-size:13px; font-weight:600; color:#475569; margin:0; }
        .upload-zone small { font-size:11px; color:#94a3b8; margin-top:4px; }
        .preview-img { width:100%; max-height:110px; object-fit:cover; border-radius:10px; display:none; margin-bottom:8px; }
        .preview-img.show { display:block; }
        .existing-file { background:#f0fdf4; border:1px solid #bbf7d0; border-radius:10px; padding:10px 14px; font-size:12px; color:#15803d; display:flex; align-items:center; gap:8px; margin-bottom:10px; word-break:break-all; }

        .status-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:8px; }
        .status-opt-btn {
            padding:10px 8px; border-radius:10px; border:2px solid #e2e8f0;
            background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s; font-family:'Poppins',sans-serif;
        }
        .status-opt-btn:hover { border-color:#64748b; }
        .status-opt-btn.sel-approved { border-color:#16a34a; background:#f0fdf4; }
        .status-opt-btn.sel-pending  { border-color:#d97706; background:#fefce8; }
        .status-opt-btn.sel-draft    { border-color:#64748b; background:#f1f5f9; }
        .status-opt-btn .s-icon  { font-size:18px; display:block; margin-bottom:3px; }
        .status-opt-btn .s-label { font-size:11px; font-weight:700; }

        .vis-toggle { display:flex; gap:10px; }
        .vis-opt { flex:1; padding:12px; border-radius:11px; border:2px solid #e2e8f0; background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s; font-family:'Poppins',sans-serif; }
        .vis-opt:hover { border-color:#64748b; }
        .vis-opt.selected-public  { border-color:#334155; background:#f1f5f9; }
        .vis-opt.selected-private { border-color:#6b7280; background:#f1f5f9; }
        .vis-opt .s-icon  { font-size:20px; display:block; margin-bottom:4px; }
        .vis-opt .s-label { font-size:12px; font-weight:700; }
        .vis-opt .s-desc  { font-size:10px; color:#94a3b8; margin-top:2px; }

        .footer-actions { display:flex; gap:12px; margin-top:18px; }
        .btn { padding:13px 24px; border-radius:10px; font-weight:700; cursor:pointer; transition:0.25s; border:none; font-size:14px; font-family:'Poppins',sans-serif; }
        .btn-cancel { background:#f1f5f9; color:#475569; text-decoration:none; display:inline-flex; align-items:center; }
        .btn-cancel:hover { background:#e2e8f0; }
        .btn-submit { background:#334155; color:#fff; flex:1; }
        .btn-submit:hover { background:#1e293b; }
        .btn-submit:disabled { background:#94a3b8; cursor:not-allowed; }

        /* ══ Quill Rich Text Editor ══════════════════════════════════ */
        .ql-wrapper {
            border: 1.5px solid #e2e8f0;
            border-radius: 11px;
            overflow: hidden;
            background: #fff;
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        .ql-wrapper:focus-within {
            border-color: #334155;
            box-shadow: 0 0 0 3px rgba(51,65,85,0.10);
        }
        .ql-wrapper.invalid-rte {
            border-color: #ef4444 !important;
            background: #fef2f2 !important;
        }
        .ql-toolbar.ql-snow {
            border: none !important;
            border-bottom: 1.5px solid #e2e8f0 !important;
            background: #f8fafc;
            padding: 8px 10px;
        }
        .ql-container.ql-snow {
            border: none !important;
            font-family: inherit;
            font-size: 14px;
        }
        .ql-editor {
            min-height: 280px;
            max-height: 520px;
            overflow-y: auto;
            overflow-x: hidden;
            word-break: break-word;
            word-wrap: break-word;
            white-space: pre-wrap;
            padding: 14px 16px;
            color: #1e293b;
            line-height: 1.8;
        }
        .ql-editor.ql-blank::before {
            color: #94a3b8;
            font-style: normal;
            font-size: 14px;
        }
        .ql-editor h1 { font-size:1.8em; font-weight:800; margin:10px 0 5px; }
        .ql-editor h2 { font-size:1.4em; font-weight:700; margin:8px 0 4px; }
        .ql-editor h3 { font-size:1.15em; font-weight:700; margin:6px 0 3px; }
        .ql-editor ul, .ql-editor ol { padding-left:1.5em; margin:6px 0; }
        .ql-editor blockquote {
            border-left: 4px solid #334155;
            padding: 8px 14px; margin: 10px 0;
            color: #475569; background: #f1f5f9;
            border-radius: 0 8px 8px 0;
        }
        .ql-editor pre {
            background: #1e293b; color: #e2e8f0;
            border-radius: 8px; padding: 12px 16px; font-size: 13px;
        }
        .rte-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-top: 6px;
        }
        .rte-err   { color:#ef4444; font-size:11px; font-weight:600; display:none; }
        .rte-count { font-size:11px; color:#94a3b8; }
        .rte-count.warn { color:#f59e0b; font-weight:700; }
        .rte-count.over { color:#ef4444; font-weight:700; }

        @media(max-width:900px) { .editor-grid { grid-template-columns:1fr; } .main { padding:22px 16px 50px; } }
    </style>
</head>
<body>
<jsp:include page="sidebar.jsp" />

<div class="main">
    <div class="page-header">
        <h1>✏️ Edit Resource</h1>
        <p>Update resource details. Admin changes are saved immediately.</p>
    </div>

    <c:if test="${not empty param.error}">
        <div class="notice notice-error">❌ Error: ${param.error}</div>
    </c:if>
    <div class="notice notice-edit">
        ✏️ <strong>Edit Mode:</strong> You are editing "<strong>${resource.title}</strong>".
    </div>
    <div class="notice notice-admin">
        ✅ <strong>Admin Mode:</strong> You can set any status directly — no approval required.
    </div>

    <form id="editForm"
          action="${pageContext.request.contextPath}/admin/update-resource-full"
          method="POST"
          enctype="multipart/form-data">

        <input type="hidden" name="id"            value="${resource.id}">
        <input type="hidden" name="existingCover" value="${resource.coverImage}">
        <input type="hidden" name="existingFile"  value="${resource.filePath}">
        <input type="hidden" name="status"        id="statusField"     value="${not empty resource.status ? resource.status : 'approved'}">
        <input type="hidden" name="visibility"    id="visibilityField" value="${not empty resource.visibility ? resource.visibility : 'public'}">
        <input type="hidden" name="description"   id="descHidden"      value="" data-existing="${resource.description}">

        <div class="editor-grid">

            <!-- LEFT -->
            <div>
                <div class="card">
                    <div class="card-title">📋 Resource Details</div>

                    <div class="form-group">
                        <label>Title <span class="req">*</span></label>
                        <input type="text" id="titleInput" name="title"
                               value="${resource.title}"
                               maxlength="150"
                               oninput="updateCharCount('titleInput','titleCount',150); liveValidate()">
                        <div class="char-count"><span id="titleCount">${fn:length(resource.title)}</span>/150</div>
                        <div class="err-hint" id="titleErr">Title must be at least 5 characters.</div>
                    </div>

                    <div class="form-group">
                        <label>Description <span class="req">*</span></label>
                        <div class="ql-wrapper" id="qlWrapper">
                            <div id="quillEditor"></div>
                        </div>
                        <div class="rte-footer">
                            <span class="rte-err" id="descErr">Description must be at least 20 characters.</span>
                            <span class="rte-count" id="rteCount">0 chars (min 20)</span>
                        </div>
                        <div class="ai-row">
                            <button type="button" class="btn-ai" id="genDescBtn" onclick="generateDescription()">
                                <span class="icon">✨</span><span class="spin">↻</span>
                                AI Regenerate Description
                            </button>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>External URL <span class="hint">(for links)</span></label>
                        <input type="text" id="urlInput" name="externalUrl" value="${resource.externalUrl}">
                        <div class="err-hint" id="urlErr">URL must start with http</div>
                    </div>
                </div>

                <!-- File -->
                <div class="card">
                    <div class="card-title">📁 Update File <span style="font-weight:400;font-size:12px;color:#94a3b8;">(leave empty to keep current)</span></div>
                    <c:if test="${not empty resource.filePath and resource.filePath ne ''}">
                        <div class="existing-file">
                            ✅ Current: <strong>${resource.filePath}</strong>
                            <a href="${pageContext.request.contextPath}/${resource.filePath}" target="_blank"
                               style="margin-left:auto;color:#0369a1;font-weight:700;text-decoration:none;white-space:nowrap;">View</a>
                        </div>
                    </c:if>
                    <div class="upload-zone" id="fileZone" onclick="document.getElementById('fileInput').click()">
                        <div class="u-icon">📁</div>
                        <p>Click to replace file</p>
                        <small>PDF, DOC, DOCX · Max 10MB</small>
                    </div>
                    <div class="err-hint" id="fileErr">File too large. Max 10MB allowed.</div>
                    <input type="file" id="fileInput" name="resourceFile"
                           style="display:none;" accept=".pdf,.doc,.docx"
                           onchange="handleFileSelect(this)">
                </div>
            </div>

            <!-- RIGHT -->
            <div>
                <!-- Type -->
                <div class="card">
                    <div class="card-title">🗂️ Resource Type</div>
                    <div class="type-grid">
                        <c:set var="typeList" value="PDF,DOC,Link,Ebook,Course,Tool" />
                        <c:forEach var="t" items="${fn:split(typeList, ',')}">
                        <div class="type-btn ${resource.type eq t ? 'selected' : ''}"
                             data-type="${t}" onclick="selectType(this)">
                            <span class="icon">
                                <c:choose>
                                    <c:when test="${t eq 'PDF'}"><i class="fa-solid fa-file-pdf"></i></c:when>
                                    <c:when test="${t eq 'DOC'}"><i class="fa-solid fa-file-word"></i></c:when>
                                    <c:when test="${t eq 'Link'}"><i class="fa-solid fa-link"></i></c:when>
                                    <c:when test="${t eq 'Ebook'}"><i class="fa-solid fa-book"></i></c:when>
                                    <c:when test="${t eq 'Course'}"><i class="fa-solid fa-graduation-cap"></i></c:when>
                                    <c:otherwise><i class="fa-solid fa-toolbox"></i></c:otherwise>
                                </c:choose>
                            </span>
                            <span class="label">${t}</span>
                        </div>
                        </c:forEach>
                    </div>
                    <input type="hidden" name="type" id="typeField" value="${resource.type}">
                </div>

                <!-- Cover -->
                <div class="card">
                    <div class="card-title">🖼️ Cover Thumbnail</div>
                    <c:if test="${not empty resource.coverImage and resource.coverImage ne ''}">
                        <div style="margin-bottom:10px;">
                            <img src="${pageContext.request.contextPath}/${resource.coverImage}"
                                 style="width:100%;max-height:120px;object-fit:cover;border-radius:10px;"
                                 onerror="this.style.display='none'">
                            <p style="font-size:11px;color:#64748b;margin-top:4px;">Current cover — upload new to replace</p>
                        </div>
                    </c:if>
                    <div class="upload-zone" id="coverZone" onclick="document.getElementById('coverInput').click()">
                        <img id="coverPreview" class="preview-img" alt="">
                        <div id="coverPlaceholder">
                            <div class="u-icon">🖼️</div>
                            <p>Click to ${not empty resource.coverImage ? 'replace' : 'upload'} cover</p>
                            <small>JPG, PNG, WEBP · Max 2MB</small>
                        </div>
                    </div>
                    <div class="err-hint" id="coverErr">Image too large. Max 2MB allowed.</div>
                    <input type="file" id="coverInput" name="coverImage"
                           style="display:none;" accept="image/jpeg,image/png,image/webp"
                           onchange="handleCoverSelect(this)">
                </div>

                <!-- Visibility -->
                <div class="card">
                    <div class="card-title">👁️ Visibility</div>
                    <div class="vis-toggle">
                        <div class="vis-opt ${resource.visibility eq 'public' or empty resource.visibility ? 'selected-public' : ''}"
                             id="optPublic" onclick="selectVisibility('public')">
                            <span class="s-icon">🌍</span>
                            <span class="s-label">Public</span>
                            <span class="s-desc">Visible to everyone</span>
                        </div>
                        <div class="vis-opt ${resource.visibility eq 'private' ? 'selected-private' : ''}"
                             id="optPrivate" onclick="selectVisibility('private')">
                            <span class="s-icon">🔒</span>
                            <span class="s-label">Private</span>
                            <span class="s-desc">Admins only</span>
                        </div>
                    </div>
                </div>

                <!-- Status -->
                <div class="card">
                    <div class="card-title">🚦 Status</div>
                    <div class="status-grid">
                        <div class="status-opt-btn ${resource.status eq 'approved' or empty resource.status ? 'sel-approved' : ''}"
                             id="btnApproved" onclick="selectStatus('approved')">
                            <span class="s-icon">✅</span>
                            <span class="s-label">Approved</span>
                        </div>
                        <div class="status-opt-btn ${resource.status eq 'pending' ? 'sel-pending' : ''}"
                             id="btnPending" onclick="selectStatus('pending')">
                            <span class="s-icon">⏳</span>
                            <span class="s-label">Pending</span>
                        </div>
                        <div class="status-opt-btn ${resource.status eq 'draft' ? 'sel-draft' : ''}"
                             id="btnDraft" onclick="selectStatus('draft')">
                            <span class="s-icon">📝</span>
                            <span class="s-label">Draft</span>
                        </div>
                    </div>
                    <p style="font-size:11px;color:#94a3b8;margin-top:10px;">Admin can set status directly without approval.</p>

                    <div class="footer-actions">
                        <a href="${pageContext.request.contextPath}/admin/manage-resources" class="btn btn-cancel">
                            ← Cancel
                        </a>
                        <button type="submit" class="btn btn-submit" id="submitBtn">
                            💾 Update Resource
                        </button>
                    </div>
                </div>
            </div>

        </div>
    </form>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';

    function updateCharCount(inputId, countId, max) {
        document.getElementById(countId).textContent = document.getElementById(inputId).value.length;
    }

    function selectType(el) {
        document.querySelectorAll('.type-btn').forEach(b => b.classList.remove('selected'));
        el.classList.add('selected');
        document.getElementById('typeField').value = el.dataset.type;
    }

    function selectVisibility(vis) {
        document.getElementById('visibilityField').value = vis;
        document.getElementById('optPublic').classList.remove('selected-public','selected-private');
        document.getElementById('optPrivate').classList.remove('selected-public','selected-private');
        if (vis === 'public') document.getElementById('optPublic').classList.add('selected-public');
        else document.getElementById('optPrivate').classList.add('selected-private');
    }

    function selectStatus(status) {
        document.getElementById('statusField').value = status;
        ['btnApproved','btnPending','btnDraft'].forEach(id => {
            document.getElementById(id).classList.remove('sel-approved','sel-pending','sel-draft');
        });
        const map    = { approved:'sel-approved', pending:'sel-pending', draft:'sel-draft' };
        const btnMap = { approved:'btnApproved',  pending:'btnPending',  draft:'btnDraft'  };
        document.getElementById(btnMap[status]).classList.add(map[status]);
    }

    function handleFileSelect(input) {
        const errEl = document.getElementById('fileErr');
        if (!input.files || !input.files[0]) return;
        if (input.files[0].size > 10*1024*1024) {
            errEl.style.display = 'block'; input.value = ''; return;
        }
        errEl.style.display = 'none';
        const zone = document.getElementById('fileZone');
        zone.classList.add('has-file');
        zone.innerHTML = '<div class="u-icon">✅</div><p>' + input.files[0].name + '</p>';
    }

    function handleCoverSelect(input) {
        if (!input.files || !input.files[0]) return;
        if (input.files[0].size > 2*1024*1024) {
            document.getElementById('coverErr').style.display = 'block';
            input.value = ''; return;
        }
        document.getElementById('coverErr').style.display = 'none';
        const reader = new FileReader();
        reader.onload = e => {
            const img = document.getElementById('coverPreview');
            img.src = e.target.result; img.classList.add('show');
            document.getElementById('coverPlaceholder').style.display = 'none';
            document.getElementById('coverZone').classList.add('has-file');
        };
        reader.readAsDataURL(input.files[0]);
    }

    function liveValidate() {
        const title = document.getElementById('titleInput');
        if (title.value.trim().length >= 5) {
            title.classList.add('valid'); title.classList.remove('invalid');
            document.getElementById('titleErr').style.display = 'none';
        } else if (title.value.length > 0) {
            title.classList.add('invalid'); title.classList.remove('valid');
        }
    }

    function generateDescription() {
        const title = document.getElementById('titleInput').value.trim();
        if (title.length < 5) { Swal.fire('Enter Title First','Please fill in the title.','info'); return; }
        const btn = document.getElementById('genDescBtn');
        btn.classList.add('loading'); btn.disabled = true;
        fetch(CTX + '/ai/generate-description', {
            method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'title=' + encodeURIComponent(title) + '&type=resource'
        }).then(r => r.text()).then(data => {
            btn.classList.remove('loading'); btn.disabled = false;
            if (data && !data.startsWith('error:')) {
                window._quill.root.innerHTML = data;
                window._quill.update();
            } else { Swal.fire('AI Error','Generation failed. Try again.','warning'); }
        }).catch(() => { btn.classList.remove('loading'); btn.disabled = false; });
    }

    document.getElementById('editForm').addEventListener('submit', function(e) {
        const title = document.getElementById('titleInput');
        let ok = true;

        title.classList.remove('invalid');
        document.getElementById('titleErr').style.display = 'none';
        document.getElementById('descErr').style.display  = 'none';
        document.getElementById('qlWrapper').classList.remove('invalid-rte');

        // Sync quill content before submit
        var quillTxt = window._quill ? window._quill.getText().trim() : '';
        document.getElementById('descHidden').value = (quillTxt.length > 0 && window._quill) ? window._quill.root.innerHTML : '';

        if (title.value.trim().length < 5) {
            title.classList.add('invalid');
            document.getElementById('titleErr').style.display = 'block';
            ok = false;
        }
        if (quillTxt.length < 20) {
            document.getElementById('qlWrapper').classList.add('invalid-rte');
            document.getElementById('descErr').style.display = 'block';
            ok = false;
        }
        if (!ok) { e.preventDefault(); return; }

        const btn = document.getElementById('submitBtn');
        btn.disabled = true; btn.textContent = '⏳ Saving...';
    });
</script>

<!-- ══ Quill JS ══════════════════════════════════════════════ -->
<script src="https://cdn.quilljs.com/1.3.7/quill.min.js"></script>
<script>
(function() {
    var quill = new Quill('#quillEditor', {
        theme: 'snow',
        placeholder: 'Write your description here… Use the toolbar above to format.',
        modules: {
            toolbar: [
                [{ header: [1, 2, 3, false] }],
                [{ font: ['', 'serif', 'monospace'] }],
                [{ size: ['small', false, 'large', 'huge'] }],
                ['bold', 'italic', 'underline', 'strike'],
                [{ color: [] }, { background: [] }],
                [{ list: 'ordered' }, { list: 'bullet' }],
                [{ indent: '-1' }, { indent: '+1' }],
                [{ align: [] }],
                ['blockquote', 'code-block'],
                ['link', 'clean']
            ]
        }
    });

    window._quill = quill;

    /* Pre-populate existing description */
    var existingDesc = document.getElementById('descHidden').getAttribute('data-existing');
    if (existingDesc && existingDesc.trim().length > 0) {
        quill.root.innerHTML = existingDesc;
        document.getElementById('descHidden').value = existingDesc;
    }

    /* Sync char counter and live error clear */
    function syncCount() {
        var txt = quill.getText().trim();
        var len = txt.length;
        var sp  = document.getElementById('rteCount');
        if (sp) {
            sp.textContent = len + ' chars (min 20)';
            sp.className   = 'rte-count' +
                             (len > 10000 ? ' over' : len > 8500 ? ' warn' : '');
        }
        if (len >= 20) {
            var w = document.getElementById('qlWrapper');
            if (w) w.classList.remove('invalid-rte');
            var e = document.getElementById('descErr');
            if (e) e.style.display = 'none';
        }
    }
    quill.on('text-change', syncCount);
    syncCount();

    /* Keep hidden input in sync */
    quill.on('text-change', function() {
        var txt = quill.getText().trim();
        document.getElementById('descHidden').value =
            txt.length > 0 ? quill.root.innerHTML : '';
    });
})();
</script>
</body>
</html>
