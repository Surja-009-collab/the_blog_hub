<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
    <title>Upload Podcast — Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700&family=Lora:wght@600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link href="https://cdn.quilljs.com/1.3.7/quill.snow.css" rel="stylesheet">
    <style>
        *,*::before,*::after{margin:0;padding:0;box-sizing:border-box; }
        body{display:flex;min-height:100vh;background:#f8fafc;color:#1e293b; font-family:'Sora',sans-serif;}
        .main{flex:1;padding:36px 40px 60px;overflow-y:auto;}
        .page-header{margin-bottom:28px;}
        .page-header h1{font-family:'Lora',serif;font-size:28px;color:#0f172a;display:flex;align-items:center;gap:10px;}
        .page-header p{color:#64748b;margin-top:6px;font-size:14px;}
        .result-banner{display:none;padding:16px 22px;border-radius:14px;margin-bottom:22px;font-size:14px;font-weight:600;align-items:center;gap:12px;}
        .result-banner.show{display:flex;}
        .banner-success{background:#dcfce7;border:1px solid #bbf7d0;color:#15803d;}
        .banner-error{background:#fee2e2;border:1px solid #fecaca;color:#b91c1c;}
        .banner-icon{font-size:20px;}
        .banner-actions{margin-left:auto;display:flex;gap:10px;}
        .banner-link{padding:8px 16px;background:rgba(0,0,0,0.08);border-radius:8px;text-decoration:none;color:inherit;font-size:13px;font-weight:700;transition:0.2s;}
        .banner-link:hover{background:rgba(0,0,0,0.15);}
        .editor-grid{display:grid;grid-template-columns:1.5fr 1fr;gap:24px;max-width:1280px;}
        .editor-grid > div{min-width:0;}
        .card{background:#fff;padding:26px 28px;border-radius:18px;border:1px solid #e2e8f0;box-shadow:0 2px 10px rgba(0,0,0,0.04);margin-bottom:20px;overflow:hidden;}
        .card-title{font-size:14px;font-weight:700;color:#0f172a;margin-bottom:18px;display:flex;align-items:center;gap:8px;}
        .form-group{margin-bottom:20px;}
        .form-group label{display:block;font-weight:700;font-size:13px;margin-bottom:8px;color:#1e293b;}
        .req{color:#ef4444;}
        .char-count{font-size:11px;color:#94a3b8;text-align:right;margin-top:3px;}
        .err-hint{color:#ef4444;font-size:11px;margin-top:4px;display:none;font-weight:600;}
        input[type="text"],textarea{width:100%;padding:13px 15px;border-radius:11px;border:1.5px solid #e2e8f0;background:#f8fafc;font-size:14px;font-family:'Sora',sans-serif;outline:none;transition:0.2s;color:#1e293b;}
        input:focus,textarea:focus{border-color:#6366f1;background:#fff;box-shadow:0 0 0 3px rgba(99,102,241,0.08);}
        input.invalid,textarea.invalid{border-color:#ef4444!important;background:#fef2f2!important;}
        input.valid,textarea.valid{border-color:#22c55e;}
        .ai-row{display:flex;gap:8px;margin-top:8px;flex-wrap:wrap;}
        .btn-ai{display:inline-flex;align-items:center;gap:6px;padding:8px 14px;background:#eef2ff;color:#4f46e5;border:1px solid #c7d2fe;border-radius:9px;font-size:12px;font-weight:700;cursor:pointer;transition:0.2s;font-family:'Sora',sans-serif;}
        .btn-ai:hover{background:#e0e7ff;}
        .btn-ai:disabled{opacity:0.5;cursor:not-allowed;}
        .spin{animation:spin 1s linear infinite;display:none;}
        .btn-ai.loading .spin{display:inline;}
        .btn-ai.loading .ai-icon{display:none;}
        @keyframes spin{to{transform:rotate(360deg);}}
        .upload-zone{border:2px dashed #cbd5e1;border-radius:14px;padding:24px;text-align:center;cursor:pointer;transition:0.2s;background:#f8fafc;min-height:130px;display:flex;flex-direction:column;align-items:center;justify-content:center;overflow:hidden;}
        .upload-zone:hover{border-color:#6366f1;background:#eef2ff;}
        .upload-zone.has-file{border-color:#22c55e;background:#f0fdf4;}
        .upload-zone.invalid-zone{border-color:#ef4444!important;background:#fef2f2!important;}
        .upload-zone .u-icon{font-size:30px;margin-bottom:8px;}
        .upload-zone p{font-size:13px;font-weight:600;color:#475569;margin:0;max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;word-break:break-all;}
        .upload-zone small{font-size:11px;color:#94a3b8;margin-top:4px;}
        .preview-img{width:100%;max-height:130px;object-fit:cover;border-radius:10px;display:none;margin-bottom:8px;}
        .preview-img.show{display:block;}
        .cat-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:10px;}
        .cat-btn{padding:12px 8px;border-radius:12px;border:2px solid #e2e8f0;background:#f8fafc;cursor:pointer;text-align:center;transition:0.2s;font-family:'Sora',sans-serif;}
        .cat-btn:hover,.cat-btn.selected{border-color:#6366f1;background:#eef2ff;}
        .cat-btn .icon{font-size:22px;display:block;margin-bottom:4px;}
        .cat-btn .label{font-size:11px;font-weight:700;color:#475569;}
        .cat-btn.selected .label{color:#4f46e5;}
        .info-badge{background:#dcfce7;border:1px solid #bbf7d0;color:#15803d;padding:12px 18px;border-radius:12px;font-size:13px;font-weight:600;display:flex;align-items:center;gap:8px;}
        .footer-actions{display:flex;gap:12px;margin-top:16px;}
        .btn{padding:13px 24px;border-radius:10px;font-weight:700;cursor:pointer;transition:0.25s;border:none;font-size:14px;font-family:'Sora',sans-serif;}
        .btn-cancel{background:#f1f5f9;color:#475569;text-decoration:none;display:inline-flex;align-items:center;}
        .btn-cancel:hover{background:#e2e8f0;}
        .btn-submit{background:linear-gradient(135deg,#6366f1,#8b5cf6);color:#fff;flex:1;}
        .btn-submit:hover{opacity:0.9;}
        .btn-submit:disabled{opacity:0.6;cursor:not-allowed;}
        .upload-progress{display:none;margin-top:12px;}
        .upload-progress.show{display:block;}
        .progress-bar-wrap{background:#e2e8f0;border-radius:8px;height:8px;overflow:hidden;}
        .progress-bar-fill{height:100%;background:linear-gradient(90deg,#6366f1,#8b5cf6);border-radius:8px;width:0%;transition:width 0.3s;}
        .progress-text{font-size:12px;color:#64748b;margin-top:6px;text-align:center;}

        /* ── Media Type Toggle ───────────────────────────────────── */
        .media-toggle { display:flex; gap:10px; margin-bottom:20px; }
        .media-opt {
            flex:1; padding:14px 10px; border-radius:13px; border:2px solid #e2e8f0;
            background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s;
            font-family:'Sora',sans-serif;
        }
        .media-opt:hover { border-color:#6366f1; background:#eef2ff; }
        .media-opt .m-icon  { font-size:26px; display:block; margin-bottom:5px; }
        .media-opt .m-label { font-size:13px; font-weight:700; color:#475569; }
        .media-opt .m-desc  { font-size:10px; color:#94a3b8; margin-top:2px; }
        .media-opt.sel-audio { border-color:#6366f1; background:#eef2ff; }
        .media-opt.sel-audio .m-label { color:#4f46e5; }
        .media-opt.sel-video { border-color:#7c3aed; background:#f5f3ff; }
        .media-opt.sel-video .m-label { color:#7c3aed; }
        .media-upload-section { display:none; }
        .media-upload-section.active { display:block; }

        /* ── Quill RTE ──────────────────────────────────────────── */
        .ql-wrapper{border:1.5px solid #e2e8f0;border-radius:11px;overflow:hidden;background:#fff;transition:0.2s;}
        .ql-wrapper:focus-within{border-color:#6366f1;box-shadow:0 0 0 3px rgba(99,102,241,0.08);}
        .ql-wrapper.invalid-rte{border-color:#ef4444!important;background:#fef2f2!important;}
        .ql-toolbar.ql-snow{border:none;border-bottom:1.5px solid #e2e8f0;background:#f8fafc;padding:8px 10px;flex-wrap:wrap;}
        .ql-toolbar.ql-snow .ql-formats{margin-right:6px;}
        .ql-container.ql-snow{border:none;font-size:14px;}
        .ql-editor
        {min-height: 280px;
            max-height: 520px;
            overflow-y: auto;
            overflow-x: hidden;
            word-break: break-word;
            word-wrap: break-word;
            white-space: pre-wrap;
            padding: 14px 16px;
            color: #1e293b;
            line-height: 1.8;}
        .ql-editor.ql-blank::before{color:#94a3b8;font-style:normal;font-size:14px;}
        .rte-footer{display:flex;align-items:center;justify-content:space-between;margin-top:5px;}
        .rte-err{color:#ef4444;font-size:11px;font-weight:600;display:none;}
        .rte-char-count{font-size:11px;color:#94a3b8;}
        .rte-char-count.warn{color:#f59e0b;font-weight:700;}
        .rte-char-count.over{color:#ef4444;font-weight:700;}
        @media(max-width:900px){.editor-grid{grid-template-columns:1fr;}.main{padding:20px 16px 50px;}}
    </style>
</head>
<body>
<jsp:include page="sidebar.jsp" />

<div class="main">
    <div class="page-header">
        <h1>🎙️ Upload New Podcast</h1>
        <p>As admin, your podcast will be published immediately without review.</p>
    </div>

    <div class="result-banner banner-success" id="bannerSuccess">
        <span class="banner-icon">🎉</span>
        <span>Podcast published successfully!</span>
        <div class="banner-actions">
            <a href="${pageContext.request.contextPath}/admin/manage-podcasts" class="banner-link">View All Podcasts →</a>
            <button class="banner-link" onclick="resetForm()" style="background:rgba(21,128,61,0.15);border:none;cursor:pointer;">Upload Another</button>
        </div>
    </div>
    <div class="result-banner banner-error" id="bannerError">
        <span class="banner-icon">❌</span>
        <span id="bannerErrorText">Failed to upload podcast. Please try again.</span>
    </div>

    <%-- AJAX form — submitted via JS fetch --%>
    <form id="podcastForm" enctype="multipart/form-data">
        <input type="hidden" name="status"    value="approved">
        <input type="hidden" name="category"  id="categoryField" value="AI">
        <input type="hidden" name="mediaType" id="mediaTypeField" value="">

        <div class="editor-grid">
            <!-- LEFT -->
            <div>
                <div class="card">
                    <div class="card-title">🎧 Podcast Details</div>

                    <div class="form-group">
                        <label>Title <span class="req">*</span></label>
                        <input type="text" id="titleInput" name="title"
                               placeholder="e.g. The Future of AI in Healthcare"
                               maxlength="150"
                               oninput="updateChar('titleInput','titleCount',150);liveValidate()">
                        <div class="char-count"><span id="titleCount">0</span>/150</div>
                        <div class="err-hint" id="titleErr">Title must be at least 5 characters.</div>
                        <div class="ai-row">
                            <input type="text" id="topicInput" placeholder="Enter topic keyword..."
                                   style="flex:1;padding:9px 12px;font-size:13px;border:1.5px solid #e2e8f0;border-radius:9px;background:#f8fafc;outline:none;font-family:'Sora',sans-serif;">
                            <button type="button" class="btn-ai" id="genTitleBtn" onclick="generateTitle()">
                                <span class="ai-icon">✨</span><span class="spin">↻</span> Generate Title
                            </button>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Description <span class="req">*</span></label>
                        <input type="hidden" id="descHidden" name="description" value="">
                        <div class="ql-wrapper" id="qlWrapper">
                            <div id="quillEditor"></div>
                        </div>
                        <div class="rte-footer">
                            <span class="rte-err" id="descErr">Description must be at least 20 characters.</span>
                            <span class="rte-char-count" id="rteCount">0 chars (min 20)</span>
                        </div>
                        <div class="ai-row">
                            <button type="button" class="btn-ai" id="genDescBtn" onclick="generateDescription()">
                                <span class="ai-icon">✨</span><span class="spin">↻</span> AI Generate Description
                            </button>
                        </div>
                    </div>
                </div>

                <!-- ══ Media Type Selection ════════════════════════════ -->
                <div class="card">
                    <div class="card-title">📁 Media Type <span style="color:#ef4444;font-size:12px;font-weight:400;">*choose one</span></div>

                    <div class="media-toggle">
                        <div class="media-opt" id="optAudio" onclick="selectMedia('audio')">
                            <span class="m-icon">🎵</span>
                            <span class="m-label">Audio</span>
                            <div class="m-desc">MP3, WAV, OGG</div>
                        </div>
                        <div class="media-opt" id="optVideo" onclick="selectMedia('video')">
                            <span class="m-icon">🎬</span>
                            <span class="m-label">Video</span>
                            <div class="m-desc">MP4, WebM, MOV</div>
                        </div>
                    </div>
                    <div class="err-hint" id="mediaTypeErr">Please select either Audio or Video.</div>

                    <!-- Audio upload zone -->
                    <div class="media-upload-section" id="audioSection">
                        <div class="upload-zone" id="audioZone" onclick="document.getElementById('audioFileInput').click()">
                            <div class="u-icon">🎵</div>
                            <p>Click to select audio file</p>
                            <small>MP3, WAV, OGG · Max 50MB</small>
                        </div>
                        <div class="err-hint" id="audioErr">Please upload an audio file (max 50MB).</div>
                        <input type="file" id="audioFileInput" name="audioFile"
                               accept="audio/*" style="display:none;"
                               onchange="handleAudioSelect(this)">
                    </div>

                    <!-- Video upload zone -->
                    <div class="media-upload-section" id="videoSection">
                        <div class="upload-zone" id="videoZone" onclick="document.getElementById('videoFileInput').click()">
                            <div class="u-icon">🎬</div>
                            <p>Click to select video file</p>
                            <small>MP4, WebM, MOV · Max 500MB</small>
                        </div>
                        <div class="err-hint" id="videoErr">Please upload a video file (max 500MB).</div>
                        <input type="file" id="videoFileInput" name="videoFile"
                               accept="video/mp4,video/webm,video/quicktime"
                               style="display:none;"
                               onchange="handleVideoSelect(this)">
                    </div>

                    <!-- Progress bar (shown during AJAX upload) -->
                    <div class="upload-progress" id="uploadProgress">
                        <div class="progress-bar-wrap"><div class="progress-bar-fill" id="progressFill"></div></div>
                        <div class="progress-text" id="progressText">Uploading...</div>
                    </div>
                </div>
            </div>

            <!-- RIGHT -->
            <div>
                <div class="card">
                    <div class="card-title">🗂️ Category</div>
                    <div class="cat-grid">
                        <div class="cat-btn selected" data-cat="AI"         onclick="selectCat(this)"><span class="icon">🤖</span><span class="label">AI</span></div>
                        <div class="cat-btn" data-cat="Technology"          onclick="selectCat(this)"><span class="icon">💻</span><span class="label">Technology</span></div>
                        <div class="cat-btn" data-cat="Startup"             onclick="selectCat(this)"><span class="icon">🚀</span><span class="label">Startup</span></div>
                        <div class="cat-btn" data-cat="Business"            onclick="selectCat(this)"><span class="icon">💼</span><span class="label">Business</span></div>
                        <div class="cat-btn" data-cat="Science"             onclick="selectCat(this)"><span class="icon">🔬</span><span class="label">Science</span></div>
                        <div class="cat-btn" data-cat="Education"           onclick="selectCat(this)"><span class="icon">🎓</span><span class="label">Education</span></div>
                    </div>
                </div>

                <!-- Cover Image -->
                <div class="card">
                    <div class="card-title">🖼️ Cover Image <span style="color:#ef4444;font-size:12px;font-weight:400;">*required</span></div>
                    <div class="upload-zone" id="coverZone" onclick="document.getElementById('coverInput').click()">
                        <img id="coverPreview" class="preview-img" alt="">
                        <div id="coverPlaceholder">
                            <div class="u-icon">🖼️</div>
                            <p>Click to upload cover</p>
                            <small>JPG, PNG, WEBP · Max 2MB</small>
                        </div>
                    </div>
                    <div class="err-hint" id="coverErr">Cover image is required.</div>
                    <input type="file" id="coverInput" name="coverImage" style="display:none;"
                           accept="image/jpeg,image/png,image/webp" onchange="handleCoverSelect(this)">
                </div>

                <!-- Publish -->
                <div class="card">
                    <div class="card-title">🚀 Publish</div>
                    <div class="info-badge">✅ Admin podcasts are published immediately — no approval needed.</div>
                    <div class="footer-actions">
                        <a href="${pageContext.request.contextPath}/admin/manage-podcasts" class="btn btn-cancel">← Cancel</a>
                        <button type="button" class="btn btn-submit" id="submitBtn" onclick="submitPodcast()">🎙️ Publish Now</button>
                    </div>
                </div>
            </div>
        </div>
    </form>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';
    let selectedMedia = null;   // 'audio' | 'video' | null

    function updateChar(inputId, countId, max) {
        document.getElementById(countId).textContent = document.getElementById(inputId).value.length;
    }
    function selectCat(el) {
        document.querySelectorAll('.cat-btn').forEach(b => b.classList.remove('selected'));
        el.classList.add('selected');
        document.getElementById('categoryField').value = el.dataset.cat;
    }

    // ── Media type toggle ─────────────────────────────────────────────
    function selectMedia(type) {
        selectedMedia = type;
        document.getElementById('mediaTypeField').value = type;
        document.getElementById('optAudio').className = 'media-opt' + (type === 'audio' ? ' sel-audio' : '');
        document.getElementById('optVideo').className = 'media-opt' + (type === 'video' ? ' sel-video' : '');
        document.getElementById('audioSection').className = 'media-upload-section' + (type === 'audio' ? ' active' : '');
        document.getElementById('videoSection').className = 'media-upload-section' + (type === 'video' ? ' active' : '');
        document.getElementById('mediaTypeErr').style.display = 'none';
        // Clear the other input
        if (type === 'audio') {
            document.getElementById('videoFileInput').value = '';
            document.getElementById('videoZone').classList.remove('has-file','invalid-zone');
            document.getElementById('videoZone').innerHTML = '<div class="u-icon">🎬</div><p>Click to select video file</p><small>MP4, WebM, MOV · Max 500MB</small>';
        } else {
            document.getElementById('audioFileInput').value = '';
            document.getElementById('audioZone').classList.remove('has-file','invalid-zone');
            document.getElementById('audioZone').innerHTML = '<div class="u-icon">🎵</div><p>Click to select audio file</p><small>MP3, WAV, OGG · Max 50MB</small>';
        }
    }

    function handleAudioSelect(input) {
        if (!input.files[0]) return;
        if (input.files[0].size > 50*1024*1024) {
            document.getElementById('audioErr').textContent = 'File too large. Max 50MB.';
            document.getElementById('audioErr').style.display = 'block';
            document.getElementById('audioZone').classList.add('invalid-zone');
            input.value = ''; return;
        }
        document.getElementById('audioErr').style.display = 'none';
        const z = document.getElementById('audioZone');
        z.classList.remove('invalid-zone'); z.classList.add('has-file');
        z.innerHTML = '<div class="u-icon">✅</div><p>' + input.files[0].name + '</p>';
    }
    function handleVideoSelect(input) {
        if (!input.files[0]) return;
        if (input.files[0].size > 500*1024*1024) {
            document.getElementById('videoErr').textContent = 'File too large. Max 500MB.';
            document.getElementById('videoErr').style.display = 'block';
            document.getElementById('videoZone').classList.add('invalid-zone');
            input.value = ''; return;
        }
        document.getElementById('videoErr').style.display = 'none';
        const z = document.getElementById('videoZone');
        z.classList.remove('invalid-zone'); z.classList.add('has-file');
        z.innerHTML = '<div class="u-icon">✅</div><p>' + input.files[0].name + '</p>';
    }
    function handleCoverSelect(input) {
        if (!input.files[0]) return;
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
            document.getElementById('coverZone').classList.remove('invalid-zone');
            document.getElementById('coverZone').classList.add('has-file');
        };
        reader.readAsDataURL(input.files[0]);
    }

    function liveValidate() {
        const t = document.getElementById('titleInput');
        if (t.value.trim().length >= 5) { t.classList.add('valid'); t.classList.remove('invalid'); document.getElementById('titleErr').style.display='none'; }
    }
    function generateTitle() {
        const topic = document.getElementById('topicInput').value.trim();
        if (!topic) { Swal.fire('Enter a Topic','Please enter a topic keyword first.','info'); return; }
        const btn = document.getElementById('genTitleBtn');
        btn.classList.add('loading'); btn.disabled = true;
        fetch(CTX+'/ai/generate-title',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'topic='+encodeURIComponent(topic)+'&type=podcast'})
        .then(r=>r.text()).then(data=>{
            btn.classList.remove('loading'); btn.disabled=false;
            if (data&&!data.startsWith('error:')) { document.getElementById('titleInput').value=data; updateChar('titleInput','titleCount',150); liveValidate(); }
            else Swal.fire('AI Error','Could not generate title.','warning');
        }).catch(()=>{btn.classList.remove('loading');btn.disabled=false;});
    }
    function generateDescription() {
        const title = document.getElementById('titleInput').value.trim();
        if (title.length<5) { Swal.fire('Enter Title First','Please enter or generate a title first.','info'); return; }
        const btn = document.getElementById('genDescBtn');
        btn.classList.add('loading'); btn.disabled = true;
        fetch(CTX+'/ai/generate-description',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'title='+encodeURIComponent(title)+'&type=podcast'})
        .then(r=>r.text()).then(data=>{
            btn.classList.remove('loading'); btn.disabled=false;
            if (data&&!data.startsWith('error:')) { window._quill.root.innerHTML=data; window._quill.update(); }
            else Swal.fire('AI Error','Could not generate description.','warning');
        }).catch(()=>{btn.classList.remove('loading');btn.disabled=false;});
    }

    function resetForm() {
        document.getElementById('podcastForm').reset();
        document.getElementById('bannerSuccess').classList.remove('show');
        selectedMedia = null;
        document.getElementById('mediaTypeField').value = '';
        ['optAudio','optVideo'].forEach(id => document.getElementById(id).className = 'media-opt');
        ['audioSection','videoSection'].forEach(id => document.getElementById(id).className = 'media-upload-section');
        document.getElementById('audioZone').innerHTML = '<div class="u-icon">🎵</div><p>Click to select audio file</p><small>MP3, WAV, OGG · Max 50MB</small>';
        document.getElementById('videoZone').innerHTML = '<div class="u-icon">🎬</div><p style="max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">Click to select video file</p><small>MP4, WebM, MOV · Max 500MB</small>';
        ['audioZone','videoZone','coverZone'].forEach(id => document.getElementById(id).classList.remove('has-file','invalid-zone'));
        document.getElementById('coverPreview').classList.remove('show');
        document.getElementById('coverPlaceholder').style.display = '';
        document.getElementById('submitBtn').disabled = false;
        document.getElementById('submitBtn').textContent = '🎙️ Publish Now';
        if (window._quill) { window._quill.root.innerHTML = ''; }
    }

    // ── AJAX upload ───────────────────────────────────────────────────
    function submitPodcast() {
        const title = document.getElementById('titleInput');
        const cover = document.getElementById('coverInput');
        let ok = true;

        // Reset errors
        ['titleErr','mediaTypeErr','audioErr','videoErr','coverErr','descErr'].forEach(id => {
            document.getElementById(id).style.display = 'none';
        });
        title.classList.remove('invalid');
        ['audioZone','videoZone','coverZone'].forEach(id => document.getElementById(id).classList.remove('invalid-zone'));

        if (title.value.trim().length < 5) {
            title.classList.add('invalid');
            document.getElementById('titleErr').style.display = 'block';
            ok = false;
        }

        // Must choose audio OR video
        if (!selectedMedia) {
            document.getElementById('mediaTypeErr').style.display = 'block';
            ok = false;
        } else if (selectedMedia === 'audio') {
            const af = document.getElementById('audioFileInput');
            if (!af.files || af.files.length === 0) {
                document.getElementById('audioErr').style.display = 'block';
                document.getElementById('audioZone').classList.add('invalid-zone');
                ok = false;
            }
        } else if (selectedMedia === 'video') {
            const vf = document.getElementById('videoFileInput');
            if (!vf.files || vf.files.length === 0) {
                document.getElementById('videoErr').style.display = 'block';
                document.getElementById('videoZone').classList.add('invalid-zone');
                ok = false;
            }
        }

        if (!cover.files || cover.files.length === 0) {
            document.getElementById('coverErr').style.display = 'block';
            document.getElementById('coverZone').classList.add('invalid-zone');
            ok = false;
        }

        // Quill desc
        const quillTxt = window._quill ? window._quill.getText().trim() : '';
        if (quillTxt.length < 20) {
            document.getElementById('qlWrapper').classList.add('invalid-rte');
            document.getElementById('descErr').style.display = 'block';
            ok = false;
        }

        if (!ok) {
            const firstErr = document.querySelector('.invalid,.invalid-zone,.invalid-rte');
            if (firstErr) firstErr.scrollIntoView({behavior:'smooth',block:'center'});
            return;
        }

        const fd = new FormData(document.getElementById('podcastForm'));
        const btn = document.getElementById('submitBtn');
        btn.disabled = true; btn.textContent = '⏳ Uploading...';

        const prog = document.getElementById('uploadProgress');
        const fill = document.getElementById('progressFill');
        const pTxt = document.getElementById('progressText');
        prog.classList.add('show');

        const xhr = new XMLHttpRequest();
        xhr.open('POST', CTX + '/admin/save-podcast');
        xhr.upload.onprogress = e => {
            if (e.lengthComputable) {
                const pct = Math.round(e.loaded / e.total * 100);
                fill.style.width = pct + '%';
                pTxt.textContent = 'Uploading... ' + pct + '%';
            }
        };
        xhr.onload = () => {
            prog.classList.remove('show');
            if (xhr.responseText === 'success') {
                document.getElementById('bannerSuccess').classList.add('show');
                window.scrollTo({top:0,behavior:'smooth'});
            } else {
                document.getElementById('bannerErrorText').textContent =
                    'Upload failed: ' + xhr.responseText;
                document.getElementById('bannerError').classList.add('show');
                btn.disabled = false; btn.textContent = '🎙️ Publish Now';
            }
        };
        xhr.onerror = () => {
            prog.classList.remove('show');
            document.getElementById('bannerError').classList.add('show');
            btn.disabled = false; btn.textContent = '🎙️ Publish Now';
        };
        xhr.send(fd);
    }
</script>
<!-- Quill JS -->
<script src="https://cdn.quilljs.com/1.3.7/quill.min.js"></script>
<script>
(function() {
    var quill = new Quill('#quillEditor', {
        theme: 'snow',
        placeholder: 'Write your description here…',
        modules: {
            toolbar: [
                [{ header: [1, 2, 3, false] }],
                [{ font: ['', 'serif', 'monospace'] }],
                [{ size: ['small', false, 'large', 'huge'] }],
                ['bold', 'italic', 'underline', 'strike'],
                [{ color: [] }, { background: [] }],
                [{ list: 'ordered' }, { list: 'bullet' }],
                [{ align: [] }],
                ['blockquote', 'code-block'],
                ['link', 'clean']
            ]
        }
    });
    window._quill = quill;

    function syncCount() {
        var len = quill.getText().trim().length;
        var sp  = document.getElementById('rteCount');
        if (sp) {
            sp.textContent = len + ' chars (min 20)';
            sp.className   = 'rte-char-count' + (len > 10000 ? ' over' : len > 8500 ? ' warn' : '');
        }
        if (len >= 20) {
            var w = document.getElementById('qlWrapper'); if (w) w.classList.remove('invalid-rte');
            var e = document.getElementById('descErr');   if (e) e.style.display = 'none';
        }
    }
    quill.on('text-change', function() {
        syncCount();
        var txt = quill.getText().trim();
        document.getElementById('descHidden').value = txt.length > 0 ? quill.root.innerHTML : '';
    });
    syncCount();
})();
</script>
</body>
</html>
