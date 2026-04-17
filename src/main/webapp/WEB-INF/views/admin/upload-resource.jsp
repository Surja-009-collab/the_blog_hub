<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Upload Resource - Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <link href="https://cdn.quilljs.com/1.3.7/quill.snow.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
        body { display:flex; min-height:100vh; background:#f1f5f9; color:#1e293b; }
        .main { flex:1; padding:36px 40px 60px; overflow-y:auto; }

        .page-header { margin-bottom:24px; }
        .page-header h1 { font-size:clamp(22px,2.5vw,30px); color:#0f172a; font-weight:700; }
        .page-header p  { color:#64748b; margin-top:5px; font-size:14px; }

        .notice { display:flex; align-items:flex-start; gap:10px; padding:12px 18px; border-radius:12px; margin-bottom:22px; font-size:13px; font-weight:600; }
        .notice-admin   { background:#dcfce7; border:1px solid #bbf7d0; color:#15803d; }
        .notice-success { background:#dcfce7; border:1px solid #bbf7d0; color:#15803d; }
        .notice-error   { background:#fee2e2; border:1px solid #fecaca; color:#b91c1c; }

        .editor-grid { display:grid; grid-template-columns:1.6fr 1fr; gap:26px; max-width:1300px; }

        .card { background:#fff; padding:28px; border-radius:18px; border:1px solid #e2e8f0; box-shadow:0 2px 12px rgba(0,0,0,0.04); margin-bottom:20px; }
        .card-title { font-size:15px; font-weight:700; color:#0f172a; margin-bottom:18px; display:flex; align-items:center; gap:8px; }

        .form-group { margin-bottom:20px; }
        .form-group label { display:block; font-weight:700; font-size:13px; margin-bottom:8px; color:#1e293b; }
        .form-group label .req { color:#ef4444; }
        .form-group .hint { font-size:11px; color:#94a3b8; font-weight:400; margin-left:4px; }

        input[type="text"], input[type="url"], textarea, select {
            width:100%; padding:13px 15px; border-radius:11px;
            border:1.5px solid #e2e8f0; background:#f8fafc;
            font-size:14px; font-family:'Poppins',sans-serif;
            outline:none; transition:0.2s;
        }
        input:focus, textarea:focus, select:focus { border-color:#334155; background:#fff; }
        .invalid { border-color:#ef4444!important; background:#fef2f2!important; }
        .valid   { border-color:#22c55e; }
        .err-hint { color:#ef4444; font-size:11px; margin-top:4px; display:none; font-weight:600; }
        .char-count { font-size:11px; color:#94a3b8; text-align:right; margin-top:3px; }

        .ai-row { display:flex; gap:8px; margin-top:8px; flex-wrap:wrap; }
        .btn-ai {
            display:inline-flex; align-items:center; gap:6px;
            padding:7px 14px; background:#f0f4ff; color:#4f46e5;
            border:1px solid #c7d2fe; border-radius:9px; font-size:12px;
            font-weight:600; cursor:pointer; transition:0.2s; font-family:'Poppins',sans-serif;
        }
        .btn-ai:hover { background:#e0e7ff; border-color:#a5b4fc; }
        .btn-ai:disabled { background:#f1f5f9; color:#94a3b8; border-color:#e2e8f0; cursor:not-allowed; }
        .btn-ai .spin { display:none; animation:spin 1s linear infinite; }
        .btn-ai.loading .spin { display:inline; }
        .btn-ai.loading .icon { display:none; }
        @keyframes spin { to { transform:rotate(360deg); } }

        .type-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:10px; }
        .type-btn {
            padding:12px 8px; border-radius:12px; border:2px solid #e2e8f0;
            background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s; font-family:'Poppins',sans-serif;
        }
        .type-btn:hover { border-color:#334155; background:#f8fafc; }
        .type-btn.selected { border-color:#334155; background:#f1f5f9; }
        .type-btn .icon { font-size:22px; display:block; margin-bottom:5px; }
        .type-btn .label { font-size:12px; font-weight:700; color:#475569; }
        .type-btn.selected .label { color:#1e293b; }

        .upload-zone {
            border:2px dashed #cbd5e1; border-radius:14px; padding:24px;
            text-align:center; cursor:pointer; transition:0.2s; background:#f8fafc;
            min-height:130px; display:flex; flex-direction:column;
            align-items:center; justify-content:center; overflow:hidden;
        }
        .upload-zone:hover { border-color:#334155; background:#f1f5f9; }
        .upload-zone.has-file { border-color:#10b981; background:#f0fdf4; }
        .upload-zone.error { border-color:#ef4444; background:#fef2f2; }
        .upload-zone .u-icon { font-size:28px; margin-bottom:8px; }
        .upload-zone p { font-size:13px; font-weight:600; color:#475569; margin:0; }
        .upload-zone small { font-size:11px; color:#94a3b8; margin-top:4px; }
        .preview-img { width:100%; max-height:120px; object-fit:cover; border-radius:10px; display:none; margin-bottom:8px; }
        .preview-img.show { display:block; }

        .vis-toggle { display:flex; gap:10px; }
        .vis-opt {
            flex:1; padding:12px; border-radius:11px; border:2px solid #e2e8f0;
            background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s; font-family:'Poppins',sans-serif;
        }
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
        .btn-submit:hover { background:#1e293b; transform:translateY(-1px); }
        .btn-submit:disabled { background:#94a3b8; cursor:not-allowed; transform:none; }


        /* ══ Quill Rich Text Editor ══════════════════════════════════ */
        .ql-wrapper {
            border: 1.5px solid #e2e8f0;
            border-radius: 11px;
            overflow: hidden;
            background: #fff;
            transition: border-color 0.2s, box-shadow 0.2s;
        }
        .ql-wrapper:focus-within {
            border-color: #6366f1;
            box-shadow: 0 0 0 3px rgba(99,102,241,0.10);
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
            border-left: 4px solid #6366f1;
            padding: 8px 14px; margin: 10px 0;
            color: #475569; background: #eef2ff;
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
        .rte-err { color:#ef4444; font-size:11px; font-weight:600; display:none; }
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
        <h1>📎 Upload New Resource</h1>
        <p>Resources uploaded by admin are published immediately without review.</p>
    </div>

    <c:if test="${param.status eq 'success'}">
        <div class="notice notice-success">✅ Resource published successfully!</div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="notice notice-error">❌ Error: ${param.error}</div>
    </c:if>

    <div class="notice notice-admin">
        ✅ <strong>Admin Mode:</strong> Resources you upload will be <strong>published immediately</strong> without requiring approval.
    </div>

    <form id="resourceForm"
          action="${pageContext.request.contextPath}/admin/save-resource"
          method="POST"
          enctype="multipart/form-data">

        <input type="hidden" name="status"     id="statusField"     value="approved">
        <input type="hidden" name="visibility" id="visibilityField" value="public">

        <div class="editor-grid">

            <!-- LEFT: Main details -->
            <div>
                <div class="card">
                    <div class="card-title">📋 Resource Details</div>

                    <div class="form-group">
                        <label>Title <span class="req">*</span></label>
                        <input type="text" id="titleInput" name="title"
                               placeholder="e.g. Complete Java Spring Boot Guide"
                               maxlength="150"
                               oninput="updateCharCount('titleInput','titleCount',150); liveValidate()">
                        <div class="char-count"><span id="titleCount">0</span>/150</div>
                        <div class="err-hint" id="titleErr">Title must be at least 5 characters.</div>
                        <div class="ai-row">
                            <input type="text" id="topicInput" placeholder="Enter topic keyword to generate title..."
                                   style="flex:1;padding:9px 12px;font-size:13px;">
                            <button type="button" class="btn-ai" id="genTitleBtn" onclick="generateTitle()">
                                <span class="icon">✨</span>
                                <span class="spin">↻</span>
                                Generate Title
                            </button>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Description <span class="req">*</span>
                            <span class="hint">(min 20 characters)</span>
                        </label>
                        <input type="hidden" id="descHidden" name="description" value="">
                        <div class="ql-wrapper" id="qlWrapper">
                            <div id="quillEditor"></div>
                        </div>
                        <div class="rte-footer">
                            <span class="rte-err" id="descErr">Description must be at least 20 characters.</span>
                            <span class="rte-count" id="rteCount">0 chars (min 20)</span>
                        </div>
                        <div class="ai-row">
                            <button type="button" class="btn-ai" id="genDescBtn" onclick="generateDescription()">
                                <span class="icon">✨</span>
                                <span class="spin">↻</span>
                                AI Generate Description
                            </button>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>External URL <span class="hint">(for links — leave empty if uploading a file)</span></label>
                        <input type="text" id="urlInput" name="externalUrl"
                               placeholder="https://example.com/resource">
                        <div class="err-hint" id="urlErr">URL must start with https://</div>
                    </div>
                </div>

                <!-- File upload -->
                <div class="card">
                    <div class="card-title">📁 Upload File</div>
                    <p style="font-size:13px;color:#64748b;margin-bottom:16px;">Upload a PDF or DOC file. Visitors must download to read.</p>
                    <div class="upload-zone" id="fileZone" onclick="document.getElementById('fileInput').click()">
                        <div class="u-icon">📁</div>
                        <p>Click to select file</p>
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
                <!-- Resource Type -->
                <div class="card">
                    <div class="card-title">🗂️ Resource Type</div>
                    <div class="type-grid" id="typeGrid">
                        <div class="type-btn selected" data-type="PDF" onclick="selectType(this)">
                            <span class="icon">📄</span><span class="label">PDF</span>
                        </div>
                        <div class="type-btn" data-type="DOC" onclick="selectType(this)">
                            <span class="icon">📝</span><span class="label">DOC</span>
                        </div>
                        <div class="type-btn" data-type="Link" onclick="selectType(this)">
                            <span class="icon">🔗</span><span class="label">Link</span>
                        </div>
                        <div class="type-btn" data-type="Ebook" onclick="selectType(this)">
                            <span class="icon">📚</span><span class="label">Ebook</span>
                        </div>
                        <div class="type-btn" data-type="Course" onclick="selectType(this)">
                            <span class="icon">🎓</span><span class="label">Course</span>
                        </div>
                        <div class="type-btn" data-type="Tool" onclick="selectType(this)">
                            <span class="icon">🛠️</span><span class="label">Tool</span>
                        </div>
                    </div>
                    <input type="hidden" name="type" id="typeField" value="PDF">
                </div>

                <!-- Cover Image -->
                <div class="card">
                    <div class="card-title">🖼️ Cover Thumbnail <span style="font-weight:400;font-size:12px;color:#94a3b8;">(optional)</span></div>
                    <div class="upload-zone" id="coverZone" onclick="document.getElementById('coverInput').click()">
                        <img id="coverPreview" class="preview-img" alt="">
                        <div id="coverPlaceholder">
                            <div class="u-icon">🖼️</div>
                            <p>Click to upload cover</p>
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
                        <div class="vis-opt selected-public" id="optPublic" onclick="selectVisibility('public')">
                            <span class="s-icon">🌍</span>
                            <span class="s-label">Public</span>
                            <span class="s-desc">Visible to everyone</span>
                        </div>
                        <div class="vis-opt" id="optPrivate" onclick="selectVisibility('private')">
                            <span class="s-icon">🔒</span>
                            <span class="s-label">Private</span>
                            <span class="s-desc">Only admins</span>
                        </div>
                    </div>
                </div>

                <!-- Publish -->
                <div class="card">
                    <div class="card-title">🚀 Publish</div>
                    <p style="font-size:13px;color:#64748b;margin-bottom:14px;">
                        As admin, your resource will be <strong style="color:#15803d;">published immediately</strong> and visible to all users.
                    </p>
                    <div class="footer-actions">
                        <a href="${pageContext.request.contextPath}/admin/manage-resources" class="btn btn-cancel">
                            ← Cancel
                        </a>
                        <button type="submit" class="btn btn-submit" id="submitBtn">
                            ✅ Publish Resource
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

    function handleFileSelect(input) {
        const errEl = document.getElementById('fileErr');
        if (!input.files || !input.files[0]) return;
        if (input.files[0].size > 10 * 1024 * 1024) {
            errEl.style.display = 'block';
            input.value = '';
            document.getElementById('fileZone').classList.add('error');
            return;
        }
        errEl.style.display = 'none';
        const zone = document.getElementById('fileZone');
        zone.classList.remove('error');
        zone.classList.add('has-file');
        zone.innerHTML = '<div class="u-icon">✅</div><p>' + input.files[0].name + '</p><small>' + formatBytes(input.files[0].size) + '</small>';
        const ext = input.files[0].name.split('.').pop().toLowerCase();
        if (ext === 'pdf') selectType(document.querySelector('[data-type="PDF"]'));
        else if (ext === 'doc' || ext === 'docx') selectType(document.querySelector('[data-type="DOC"]'));
    }

    function handleCoverSelect(input) {
        const errEl = document.getElementById('coverErr');
        if (!input.files || !input.files[0]) return;
        if (input.files[0].size > 2 * 1024 * 1024) {
            errEl.style.display = 'block';
            input.value = '';
            return;
        }
        errEl.style.display = 'none';
        const reader = new FileReader();
        reader.onload = e => {
            const img = document.getElementById('coverPreview');
            img.src = e.target.result;
            img.classList.add('show');
            document.getElementById('coverPlaceholder').style.display = 'none';
            document.getElementById('coverZone').classList.add('has-file');
        };
        reader.readAsDataURL(input.files[0]);
    }

    function formatBytes(bytes) {
        if (bytes < 1024) return bytes + ' B';
        if (bytes < 1024*1024) return (bytes/1024).toFixed(1) + ' KB';
        return (bytes/(1024*1024)).toFixed(1) + ' MB';
    }

    function generateTitle() {
        const topic = document.getElementById('topicInput').value.trim();
        if (!topic) { document.getElementById('topicInput').focus(); return; }
        const btn = document.getElementById('genTitleBtn');
        btn.classList.add('loading'); btn.disabled = true;
        fetch(CTX + '/ai/generate-title', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body: 'topic=' + encodeURIComponent(topic) + '&type=resource'
        })
        .then(r => r.text())
        .then(data => {
            btn.classList.remove('loading'); btn.disabled = false;
            if (data && !data.startsWith('error:')) {
                document.getElementById('titleInput').value = data;
                updateCharCount('titleInput','titleCount',150);
                liveValidate();
            } else { Swal.fire('AI Error','Could not generate title. Try again.','warning'); }
        })
        .catch(() => { btn.classList.remove('loading'); btn.disabled = false; });
    }

    function generateDescription() {
        const title = document.getElementById('titleInput').value.trim();
        if (title.length < 5) {
            Swal.fire('Enter Title First','Please enter or generate a title first.','info');
            return;
        }
        const btn = document.getElementById('genDescBtn');
        btn.classList.add('loading'); btn.disabled = true;
        fetch(CTX + '/ai/generate-description', {
            method:'POST',
            headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body: 'title=' + encodeURIComponent(title) + '&type=resource'
        })
        .then(r => r.text())
        .then(data => {
            btn.classList.remove('loading'); btn.disabled = false;
            if (data && !data.startsWith('error:')) {
                window._quill.root.innerHTML = data;
                window._quill.update();
            } else { Swal.fire('AI Error','Could not generate description. Try again.','warning'); }
        })
        .catch(() => { btn.classList.remove('loading'); btn.disabled = false; });
    }

    function liveValidate() {
        const title = document.getElementById('titleInput');
        if (title.value.trim().length >= 5) {
            title.classList.add('valid'); title.classList.remove('invalid');
            document.getElementById('titleErr').style.display = 'none';
        } else if (title.value.length > 0) {
            title.classList.add('invalid'); title.classList.remove('valid');
        }
        // desc validated live by Quill syncCount()
    }

    document.getElementById('resourceForm').addEventListener('submit', function(e) {
        const title = document.getElementById('titleInput');
        const url   = document.getElementById('urlInput');
        const file  = document.getElementById('fileInput');
        let ok = true;

        ['titleErr','descErr','urlErr'].forEach(id => document.getElementById(id).style.display='none');
        title.classList.remove('invalid');

        if (title.value.trim().length < 5) {
            title.classList.add('invalid');
            document.getElementById('titleErr').style.display = 'block';
            ok = false;
        }
        // desc validated by Quill capture listener
        const urlVal = url.value.trim();
        if (urlVal.length > 0 && !urlVal.startsWith('http')) {
            document.getElementById('urlErr').style.display = 'block';
            ok = false;
        }
        if (urlVal.length === 0 && (!file.files || file.files.length === 0)) {
            e.preventDefault();
            Swal.fire({ icon:'warning', title:'Missing Content', text:'Please provide either an External URL or upload a file (PDF/DOC).' });
            return;
        }
        if (!ok) { e.preventDefault(); return; }

        const btn = document.getElementById('submitBtn');
        btn.disabled = true;
        btn.textContent = '⏳ Publishing...';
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

    /* expose so form submit handler can read it */
    window._quill = quill;

    /* sync char counter and live error clear */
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

    /* keep hidden input in sync */
    quill.on('text-change', function() {
        var txt = quill.getText().trim();
        document.getElementById('descHidden').value =
            txt.length > 0 ? quill.root.innerHTML : '';
    });

    /* patch form submit to sync + validate before server call */
    var form = document.querySelector('form');
    if (form) {
        form.addEventListener('submit', function(ev) {
            var txt = quill.getText().trim();
            document.getElementById('descHidden').value =
                txt.length > 0 ? quill.root.innerHTML : '';
            if (txt.length < 20) {
                document.getElementById('qlWrapper').classList.add('invalid-rte');
                document.getElementById('descErr').style.display = 'block';
                ev.preventDefault();
                var w = document.getElementById('qlWrapper');
                if (w) w.scrollIntoView({ behavior: 'smooth', block: 'center' });
            }
        }, true);   /* capture=true so it runs BEFORE the existing submit listener */
    }
})();
</script>
</body>
</html>
