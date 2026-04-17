<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    String adminRole = (String) session.getAttribute("userRole");
    if (!"admin".equalsIgnoreCase(adminRole)) {
        response.sendRedirect(request.getContextPath() + "/auth/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${not empty blog ? 'Edit Blog' : 'Write Blog'} — The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700&family=Lora:wght@600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
        <!-- Quill Rich Text Editor -->
    <link href="https://cdn.quilljs.com/1.3.7/quill.snow.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box;  }
        body { display:flex; min-height:100vh; background:#f8fafc; color:#1e293b; font-family:'Sora',sans-serif;}
        .main { flex:1; padding:36px 40px 60px; overflow-y:auto; }

        .page-header { margin-bottom:28px; }
        .page-header h1 { font-family:'Lora',serif; font-size:28px; color:#0f172a; display:flex; align-items:center; gap:10px; }
        .page-header p { color:#64748b; margin-top:6px; font-size:14px; }

        .notice { display:flex; align-items:center; gap:10px; padding:13px 18px; border-radius:12px; margin-bottom:22px; font-size:13px; font-weight:600; }
        .notice-info { background:#eef2ff; border:1px solid #c7d2fe; color:#4338ca; }
        .edit-banner { background:#fef9c3; border:1px solid #fde68a; border-radius:12px; padding:13px 18px; margin-bottom:22px; font-size:13px; color:#92400e; display:flex; align-items:center; gap:8px; }

        .editor-grid { display:grid; grid-template-columns:1.5fr 1fr; gap:24px; max-width:1280px; }
        .editor-grid > div { min-width:0; }

       .card { background:#fff; padding:26px 28px; border-radius:18px; border:1px solid #e2e8f0; box-shadow:0 2px 10px rgba(0,0,0,0.04); margin-bottom:20px; overflow:hidden; }
        .card-title { font-size:14px; font-weight:700; color:#0f172a; margin-bottom:18px; display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
        .req-badge { font-size:10px; font-weight:700; color:#ef4444; background:#fef2f2; border:1px solid #fecaca; border-radius:6px; padding:2px 7px; }
        .opt-badge { font-size:11px; color:#94a3b8; font-weight:400; }

        .form-group { margin-bottom:20px; }
        .form-group label { display:block; font-weight:700; font-size:13px; margin-bottom:8px; color:#1e293b; }
        .form-group label .req { color:#ef4444; }
        .char-count { font-size:11px; color:#94a3b8; text-align:right; margin-top:3px; }
        .err-hint { color:#ef4444; font-size:11px; margin-top:6px; display:none; font-weight:600; }

        input[type="text"], input[type="url"], textarea, select {
            width:100%; padding:13px 15px; border-radius:11px;
            border:1.5px solid #e2e8f0; background:#f8fafc;
            font-size:14px; font-family:'Sora',sans-serif;
            outline:none; transition:0.2s; color:#1e293b;
        }
        input:focus, textarea:focus, select:focus { border-color:#6366f1; background:#fff; box-shadow:0 0 0 3px rgba(99,102,241,0.08); }
        input.invalid, textarea.invalid { border-color:#ef4444!important; background:#fef2f2!important; }
        input.valid, textarea.valid { border-color:#22c55e; }

        /* AI row */
        .ai-row { display:flex; gap:8px; margin-top:8px; flex-wrap:wrap; }
        .btn-ai { display:inline-flex; align-items:center; gap:6px; padding:8px 14px; background:#eef2ff; color:#4f46e5; border:1px solid #c7d2fe; border-radius:9px; font-size:12px; font-weight:700; cursor:pointer; transition:0.2s; font-family:'Sora',sans-serif; }
        .btn-ai:hover { background:#e0e7ff; }
        .btn-ai:disabled { opacity:0.5; cursor:not-allowed; }
        .spin { animation:spin 1s linear infinite; display:none; }
        .btn-ai.loading .spin { display:inline; }
        .btn-ai.loading .ai-icon { display:none; }
        @keyframes spin { to { transform:rotate(360deg); } }

        /* Thumbnail upload zone */
        .upload-zone {
            border:2px dashed #cbd5e1; border-radius:14px; padding:24px;
            text-align:center; cursor:pointer; transition:0.2s; background:#f8fafc;
            min-height:140px; display:flex; flex-direction:column; align-items:center; justify-content:center; overflow:hidden;
        }
        .upload-zone:hover { border-color:#6366f1; background:#eef2ff; }
        .upload-zone.has-file { border-color:#22c55e; background:#f0fdf4; }
        .upload-zone.invalid-zone { border-color:#ef4444!important; background:#fef2f2!important; }
        .upload-zone .u-icon { font-size:30px; margin-bottom:8px; }
        .upload-zone p { font-size:13px; font-weight:600; color:#475569; margin:0; }
        .upload-zone small { font-size:11px; color:#94a3b8; margin-top:4px; }
        .preview-img { width:100%; max-height:140px; object-fit:cover; border-radius:10px; display:none; margin-bottom:8px; }
        .preview-img.show { display:block; }

        /* Video tabs */
        .video-tabs { display:flex; border-radius:10px; overflow:hidden; border:1.5px solid #e2e8f0; margin-bottom:16px; }
        .video-tab { flex:1; padding:10px 6px; text-align:center; cursor:pointer; font-size:12px; font-weight:700; color:#64748b; background:#f8fafc; border:none; font-family:'Sora',sans-serif; transition:0.2s; }
        .video-tab + .video-tab { border-left:1px solid #e2e8f0; }
        .video-tab.active { background:#6366f1; color:#fff; }
        .video-panel { display:none; }
        .video-panel.active { display:block; }

        /* Video file upload zone */
        .video-upload-zone {
            border:2px dashed #cbd5e1; border-radius:14px; padding:22px;
            text-align:center; cursor:pointer; transition:0.2s; background:#f8fafc;
            min-height:110px; display:flex; flex-direction:column; align-items:center; justify-content:center;
            overflow:hidden; max-width:100%;
        }
        .video-upload-zone:hover { border-color:#6366f1; background:#eef2ff; }
        .video-upload-zone.has-file { border-color:#22c55e; background:#f0fdf4; }
        .video-upload-zone.invalid-zone { border-color:#ef4444!important; background:#fef2f2!important; }
        .video-upload-zone .u-icon { font-size:28px; margin-bottom:8px; }
        .video-upload-zone p { font-size:13px; font-weight:600; color:#475569; margin:0; }
        .video-upload-zone small { font-size:11px; color:#94a3b8; margin-top:4px; }

        .video-file-bar {
            display:none; align-items:center; gap:10px; margin-top:10px;
            padding:10px 14px; background:#f0fdf4; border:1.5px solid #86efac; border-radius:10px;
            min-width:0; max-width:100%; overflow:hidden;
        }
        .video-file-bar.show { display:flex; }
        .video-file-bar i { color:#22c55e; font-size:18px; flex-shrink:0; }
        .video-file-name { font-size:12px; font-weight:600; color:#166534; flex:1; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .video-file-size { font-size:11px; color:#4ade80; white-space:nowrap; }
        .video-rm-btn { background:none; border:none; color:#ef4444; cursor:pointer; font-size:15px; padding:0; flex-shrink:0; }

        .existing-video-bar {
            display:flex; align-items:center; gap:10px; margin-bottom:12px;
            padding:10px 14px; background:#eff6ff; border:1.5px solid #bfdbfe; border-radius:10px;
        }
        .existing-video-bar i { color:#3b82f6; font-size:18px; flex-shrink:0; }
        .existing-video-bar .ev-info { flex:1; min-width:0; }
        .existing-video-bar .ev-label { font-size:12px; font-weight:600; color:#1d4ed8; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .existing-video-bar .ev-sub { font-size:11px; color:#3b82f6; }

        /* Video URL */
        .video-hint { font-size:11px; color:#94a3b8; margin-top:5px; }
        .video-preview-wrap { display:none; margin-top:12px; border-radius:12px; overflow:hidden; border:2px solid #e2e8f0; aspect-ratio:16/9; }
        .video-preview-wrap iframe { width:100%; height:100%; border:none; display:block; }

        /* Gallery */
        .gallery-info-bar { display:flex; align-items:center; justify-content:space-between; margin-bottom:10px; }
        .gallery-info-bar span { font-size:12px; color:#64748b; font-weight:600; }
        .gallery-count-pill { font-size:12px; font-weight:700; padding:4px 12px; border-radius:20px; background:#f1f5f9; color:#64748b; transition:0.2s; white-space:nowrap; }
        .gallery-count-pill.good { background:#dcfce7; color:#15803d; }
        .gallery-count-pill.warn { background:#fef9c3; color:#854d0e; }
        .gallery-count-pill.full { background:#fee2e2; color:#b91c1c; }

        .gallery-upload-zone {
            border:2px dashed #cbd5e1; border-radius:14px; padding:20px;
            text-align:center; cursor:pointer; transition:0.2s; background:#f8fafc;
            min-height:100px; display:flex; flex-direction:column; align-items:center; justify-content:center;
        }
        .gallery-upload-zone:hover { border-color:#6366f1; background:#eef2ff; }
        .gallery-upload-zone.invalid-zone { border-color:#ef4444!important; background:#fef2f2!important; }
        .gallery-upload-zone.disabled { opacity:0.5; cursor:not-allowed; pointer-events:none; }
        .gallery-upload-zone .u-icon { font-size:26px; margin-bottom:6px; }
        .gallery-upload-zone p { font-size:13px; font-weight:600; color:#475569; margin:0; }
        .gallery-upload-zone small { font-size:11px; color:#94a3b8; margin-top:3px; }

        .gallery-grid-preview { display:grid; grid-template-columns:repeat(3,1fr); gap:8px; margin-top:12px; }
        .gp-item { position:relative; border-radius:10px; overflow:hidden; border:2px solid #e2e8f0; aspect-ratio:1; }
        .gp-item img { width:100%; height:100%; object-fit:cover; display:block; }
        .gp-item .gp-num { position:absolute; bottom:4px; left:5px; background:rgba(0,0,0,0.5); color:white; font-size:10px; font-weight:700; padding:1px 5px; border-radius:4px; }
        .gp-item .gp-rm { position:absolute; top:4px; right:4px; background:rgba(0,0,0,0.6); color:#fff; border:none; border-radius:50%; width:22px; height:22px; font-size:11px; cursor:pointer; display:flex; align-items:center; justify-content:center; }
        .gp-item .gp-rm:hover { background:#ef4444; }

        .eg-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:8px; margin-bottom:10px; }
        .eg-item { position:relative; border-radius:10px; overflow:hidden; border:2px solid #e2e8f0; aspect-ratio:1; }
        .eg-item img { width:100%; height:100%; object-fit:cover; display:block; }
        .eg-item .eg-rm { position:absolute; top:4px; right:4px; background:rgba(0,0,0,0.6); color:#fff; border:none; border-radius:50%; width:22px; height:22px; font-size:11px; cursor:pointer; display:flex; align-items:center; justify-content:center; }
        .eg-item .eg-rm:hover { background:#ef4444; }
        .eg-item .eg-overlay { position:absolute; inset:0; background:rgba(239,68,68,0.75); display:none; align-items:center; justify-content:center; color:white; font-size:11px; font-weight:700; flex-direction:column; gap:2px; }
        .eg-item.removed .eg-overlay { display:flex; }

        /* Category & status (unchanged) */
        .cat-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:8px; }
        .cat-btn { padding:10px 6px; border-radius:10px; border:2px solid #e2e8f0; background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s; font-family:'Sora',sans-serif; }
        .cat-btn:hover, .cat-btn.selected { border-color:#6366f1; background:#eef2ff; }
        .cat-btn .icon { font-size:20px; display:block; margin-bottom:4px; }
        .cat-btn .label { font-size:10px; font-weight:700; color:#475569; }
        .cat-btn.selected .label { color:#4f46e5; }

        .status-toggle { display:flex; gap:10px; }
        .status-opt { flex:1; padding:12px; border-radius:11px; border:2px solid #e2e8f0; background:#f8fafc; cursor:pointer; text-align:center; transition:0.2s; }
        .status-opt .s-icon { font-size:20px; display:block; margin-bottom:4px; }
        .status-opt .s-label { font-size:12px; font-weight:700; }
        .status-opt .s-desc { font-size:10px; color:#94a3b8; margin-top:2px; }
        .status-opt.sel-draft { border-color:#6b7280; background:#f1f5f9; }
        .status-opt.sel-pending { border-color:#6366f1; background:#eef2ff; }

        .footer-actions { display:flex; gap:12px; margin-top:16px; }
        .btn { padding:13px 24px; border-radius:10px; font-weight:700; cursor:pointer; transition:0.25s; border:none; font-size:14px; font-family:'Sora',sans-serif; }
        .btn-cancel { background:#f1f5f9; color:#475569; text-decoration:none; display:inline-flex; align-items:center; }
        .btn-cancel:hover { background:#e2e8f0; }
        .btn-submit { background:linear-gradient(135deg,#6366f1,#8b5cf6); color:#fff; flex:1; }
        .btn-submit:hover { opacity:0.9; transform:translateY(-1px); }
        .btn-submit:disabled { opacity:0.5; cursor:not-allowed; transform:none; }

        @media(max-width:900px) { .editor-grid { grid-template-columns:1fr; } .main { padding:20px 16px 50px; } }
        
                /* ── Quill RTE overrides ───────────────────────────────── */
        .ql-wrapper {
            border: 1.5px solid #e2e8f0;
            border-radius: 11px;
            overflow: hidden;
            background: #fff;
            transition: 0.2s;
        }
        .ql-wrapper:focus-within {
            border-color: #6366f1;
            box-shadow: 0 0 0 3px rgba(99,102,241,0.08);
        }
        .ql-wrapper.invalid-rte {
            border-color: #ef4444 !important;
            background: #fef2f2 !important;
        }
        /* Toolbar */
        .ql-toolbar.ql-snow {
            border: none;
            border-bottom: 1.5px solid #e2e8f0;
            background: #f8fafc;
            padding: 8px 10px;
            flex-wrap: wrap;
            gap: 4px;
            border-radius: 0;
        }
        .ql-toolbar.ql-snow .ql-formats {
            margin-right: 6px;
        }
        /* Editor area */
        .ql-container.ql-snow {
            border: none;
            font-family: 'Sora', sans-serif;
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
        /* Heading styles inside editor */
        .ql-editor h1 { font-size: 1.9em; font-weight: 800; margin: 12px 0 6px; color: #0f172a; }
        .ql-editor h2 { font-size: 1.5em; font-weight: 700; margin: 10px 0 5px; color: #1e293b; }
        .ql-editor h3 { font-size: 1.2em; font-weight: 700; margin: 8px 0 4px; color: #334155; }
        .ql-editor ul, .ql-editor ol { padding-left: 1.5em; }
        .ql-editor blockquote {
            border-left: 4px solid #6366f1;
            padding: 8px 14px;
            margin: 10px 0;
            color: #475569;
            background: #eef2ff;
            border-radius: 0 8px 8px 0;
        }
        .ql-editor pre {
            background: #1e293b;
            color: #e2e8f0;
            border-radius: 8px;
            padding: 12px 16px;
            font-size: 13px;
        }
        /* Color picker fix */
        .ql-color-picker .ql-picker-options { width: 182px; }
        /* Char counter row */
        .rte-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-top: 6px;
        }
        .rte-char-count { font-size: 11px; color: #94a3b8; }
        .rte-char-count.warn { color: #f59e0b; font-weight: 700; }
        .rte-char-count.over { color: #ef4444; font-weight: 700; }
    </style>
</head>
<body>
<jsp:include page="sidebar.jsp" />

<div class="main">
    <div class="page-header">
        <h1>${not empty blog ? '✏️ Edit Blog' : '📝 Write New Blog'}</h1>
        <p>${not empty blog ? 'Update your blog post.' : 'Post a new blog directly. As admin, your blogs are published immediately.'}</p>
    </div>

    <c:if test="${not empty blog}">
        <div class="edit-banner">✏️ <strong>Edit Mode:</strong> You are editing "<strong>${blog.title}</strong>".</div>
    </c:if>
    <c:if test="${empty blog}">
        <div class="notice notice-info">✅ <strong>Admin Mode:</strong> Your blogs are published immediately without review.</div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="notice" style="background:#fef2f2;border-color:#fecaca;color:#b91c1c;">
            ❌ <strong>Error:</strong> ${param.error}
        </div>
    </c:if>

    <form id="blogForm" action="${pageContext.request.contextPath}/admin/save-blog" method="POST" enctype="multipart/form-data">

        <c:if test="${not empty blog}">
            <input type="hidden" name="id" value="${blog.id}">
            <input type="hidden" name="existingThumbnail" value="${blog.thumbnail}">
            <input type="hidden" name="existingVideoFile" value="${blog.videoFile}">
            <input type="hidden" name="keepGalleryImages" id="keepGalleryImages" value="${blog.galleryImages}">
        </c:if>
        <input type="hidden" name="status"   id="statusField"   value="${not empty blog ? blog.status : 'pending'}">
        <input type="hidden" name="category" id="categoryField" value="${not empty blog ? blog.category : 'Technology'}">

        <div class="editor-grid">

            <!-- ═══ LEFT ═══ -->
            <div>
                <div class="card">
                    <div class="card-title">📝 Blog Details</div>

                    <div class="form-group">
                        <label>Title <span class="req">*</span></label>
                        <input type="text" id="titleInput" name="title"
                               placeholder="e.g. The Future of AI in Healthcare"
                               maxlength="150" value="${not empty blog ? blog.title : ''}"
                               oninput="updateChar('titleInput','titleCount',150); liveValidate()">
                        <div class="char-count"><span id="titleCount">${not empty blog ? fn:length(blog.title) : 0}</span>/150</div>
                        <div class="err-hint" id="titleErr">Title must be at least 5 characters.</div>
                        <div class="ai-row">
                            <input type="text" id="topicInput" placeholder="Enter topic keyword to generate title..."
                                   style="flex:1;padding:9px 12px;font-size:13px;border:1.5px solid #e2e8f0;border-radius:9px;background:#f8fafc;outline:none;font-family:'Sora',sans-serif;">
                            <button type="button" class="btn-ai" id="genTitleBtn" onclick="generateTitle()">
                                <span class="ai-icon">✨</span><span class="spin">↻</span> Generate Title
                            </button>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Content <span class="req">*</span></label>
                         <%-- Hidden input that carries HTML to the server --%>
                        <input type="hidden" id="contentInput" name="content"
                               value="${not empty blog ? blog.content : ''}">

                        <%-- Quill rich-text editor wrapper --%>
                        <div class="ql-wrapper" id="qlWrapper">
                            <div id="quillEditor"></div>
                        </div>

                        <div class="rte-footer">
                            <div class="err-hint" id="contentErr" style="margin-top:0;">
                                Content must be at least 50 characters.
                            </div>
                            <span class="rte-char-count" id="rteCharCount">0 / 10000 chars</span>
                        </div>
                       <%--  <textarea id="contentInput" name="content" rows="10"
                                  placeholder="Write your blog content here..."
                                  maxlength="10000"
                                  oninput="updateChar('contentInput','contentCount',10000); liveValidate()">${not empty blog ? blog.content : ''}</textarea> --%>
                        <div class="char-count"><span id="contentCount">${not empty blog ? fn:length(blog.content) : 0}</span>/10000</div>
                        <div class="err-hint" id="contentErr">Content must be at least 50 characters.</div>
                        <div class="ai-row">
                            <button type="button" class="btn-ai" id="genDescBtn" onclick="generateDescription()">
                                <span class="ai-icon">✨</span><span class="spin">↻</span> AI Generate Content
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Video -->
                <div class="card">
                    <div class="card-title">🎬 Blog Video <span class="req-badge">Required</span></div>

                    <div class="video-tabs">
                        <button type="button" class="video-tab active" id="tabUpload" onclick="switchVideoTab('upload')">📁 Upload File</button>
                        <button type="button" class="video-tab" id="tabUrl" onclick="switchVideoTab('url')">🔗 YouTube / Vimeo URL <span style="font-size:10px;opacity:0.8;">(optional)</span></button>
                    </div>

                    <!-- Upload panel -->
                    <div class="video-panel active" id="panelUpload">
                        <c:if test="${not empty blog.videoFile}">
                            <div class="existing-video-bar">
                                <i class="fa-solid fa-film"></i>
                                <div class="ev-info">
                                    <div class="ev-label">${blog.videoFile}</div>
                                    <div class="ev-sub">Current video · upload a new one to replace it</div>
                                </div>
                            </div>
                        </c:if>
                        <div class="video-upload-zone" id="videoUploadZone" onclick="document.getElementById('videoFileInput').click()">
                            <div class="u-icon">🎥</div>
                            <p>${not empty blog.videoFile ? 'Click to replace video' : 'Click to upload a video'}</p>
                            <small>MP4, WebM, MOV · Max 200MB</small>
                        </div>
                        <div class="video-file-bar" id="videoFileBar">
                            <i class="fa-solid fa-circle-check"></i>
                            <span class="video-file-name" id="videoFileName"></span>
                            <span class="video-file-size" id="videoFileSize"></span>
                            <button type="button" class="video-rm-btn" onclick="removeVideoFile()" title="Remove"><i class="fa-solid fa-xmark"></i></button>
                        </div>
                        <input type="file" id="videoFileInput" name="videoFile" style="display:none;" accept="video/mp4,video/webm,video/quicktime,.mp4,.webm,.mov" onchange="handleVideoFile(this)">
                    </div>

                    <!-- URL panel -->
                    <div class="video-panel" id="panelUrl">
                        <div class="form-group" style="margin-bottom:0;">
                            <label>YouTube or Vimeo URL <span class="opt-badge">(optional)</span></label>
                            <input type="url" id="videoUrlInput" name="videoUrl"
                                   placeholder="https://www.youtube.com/watch?v=..."
                                   value="${not empty blog.videoUrl ? blog.videoUrl : ''}"
                                   oninput="previewVideoUrl(this.value)">
                            <p class="video-hint">Paste a YouTube or Vimeo link — it will be embedded in the blog.</p>
                            <div class="video-preview-wrap" id="videoPreviewWrap">
                                <iframe id="videoPreviewFrame" src="" allowfullscreen></iframe>
                            </div>
                        </div>
                    </div>
                    <div class="err-hint" id="videoErr">A video upload is required (upload a file or add a URL).</div>
                </div>

                <!-- Gallery -->
                <div class="card">
                    <div class="card-title">📸 Photo Gallery <span class="req-badge">Min 5 · Max 10</span></div>

                    <div class="gallery-info-bar">
                        <span>Upload at least <strong>5</strong>, up to <strong>10</strong> photos</span>
                        <span class="gallery-count-pill" id="galleryPill">0 / 10</span>
                    </div>

                    <%-- Existing gallery (edit mode) --%>
                    <c:if test="${not empty blog.galleryImages}">
                        <p style="font-size:12px;font-weight:600;color:#64748b;margin-bottom:8px;">Current photos — click ✕ to remove:</p>
                        <div class="eg-grid" id="egGrid"></div>
                    </c:if>

                    <div class="gallery-upload-zone" id="galleryZone" onclick="document.getElementById('galleryInput').click()">
                        <div class="u-icon">📸</div>
                        <p id="galleryZoneText">Click to add photos</p>
                        <small>JPG, PNG, WEBP · Max 5MB each · Select multiple at once</small>
                    </div>
                    <input type="file" id="galleryInput" name="galleryImages" style="display:none;" accept="image/jpeg,image/png,image/webp" multiple onchange="handleGallery(this)">

                    <div class="gallery-grid-preview" id="gpGrid"></div>
                    <div class="err-hint" id="galleryErr">At least 5 gallery photos are required.</div>
                </div>

            </div>

            <!-- ═══ RIGHT ═══ -->
            <div>

                <!-- Thumbnail -->
                <div class="card">
                    <div class="card-title">🖼️ Thumbnail <span class="req-badge">Required</span></div>
                    <div class="upload-zone" id="thumbZone" onclick="document.getElementById('thumbInput').click()">
                        <c:if test="${not empty blog.thumbnail}">
                            <img id="thumbPreview" class="preview-img show" src="${pageContext.request.contextPath}/${blog.thumbnail}" alt="Thumbnail">
                            <small>Click to change</small>
                        </c:if>
                        <c:if test="${empty blog.thumbnail}">
                            <img id="thumbPreview" class="preview-img" alt="Thumbnail">
                            <div id="thumbPlaceholder">
                                <div class="u-icon">🖼️</div>
                                <p>Click to upload thumbnail</p>
                                <small>JPG, PNG, WEBP · Max 5MB</small>
                            </div>
                        </c:if>
                    </div>
                    <div class="err-hint" id="thumbErr">Thumbnail is required.</div>
                    <input type="file" id="thumbInput" name="thumbnail" style="display:none;" accept="image/jpeg,image/png,image/webp" onchange="handleThumbSelect(this)">
                </div>

                <!-- Category -->
                <div class="card">
                    <div class="card-title">🗂️ Category</div>
                    <div class="cat-grid">
                        <div class="cat-btn ${empty blog || blog.category == 'Technology' ? 'selected' : ''}" data-cat="Technology" onclick="selectCat(this)"><span class="icon">💻</span><span class="label">Technology</span></div>
                        <div class="cat-btn ${blog.category == 'Lifestyle' ? 'selected' : ''}" data-cat="Lifestyle" onclick="selectCat(this)"><span class="icon">🌿</span><span class="label">Lifestyle</span></div>
                        <div class="cat-btn ${blog.category == 'Business' ? 'selected' : ''}" data-cat="Business" onclick="selectCat(this)"><span class="icon">💼</span><span class="label">Business</span></div>
                        <div class="cat-btn ${blog.category == 'Science' ? 'selected' : ''}" data-cat="Science" onclick="selectCat(this)"><span class="icon">🔬</span><span class="label">Science</span></div>
                        <div class="cat-btn ${blog.category == 'Fitness' ? 'selected' : ''}" data-cat="Fitness" onclick="selectCat(this)"><span class="icon">💪</span><span class="label">Fitness</span></div>
                        <div class="cat-btn ${blog.category == 'AI' ? 'selected' : ''}" data-cat="AI" onclick="selectCat(this)"><span class="icon">🤖</span><span class="label">AI</span></div>
                        <div class="cat-btn ${blog.category == 'DevOps' ? 'selected' : ''}" data-cat="DevOps" onclick="selectCat(this)"><span class="icon">⚙️</span><span class="label">DevOps</span></div>
                        <div class="cat-btn ${blog.category == 'Education' ? 'selected' : ''}" data-cat="Education" onclick="selectCat(this)"><span class="icon">🎓</span><span class="label">Education</span></div>
                        <div class="cat-btn ${blog.category == 'Travel' ? 'selected' : ''}" data-cat="Travel" onclick="selectCat(this)"><span class="icon">✈️</span><span class="label">Travel</span></div>
                    </div>
                </div>

                <!-- Status + Submit -->
                <div class="card">
                    <div class="card-title">🚀 Publish Status</div>
                    <div class="status-toggle">
                        <div class="status-opt" id="optDraft" onclick="selectStatus('draft')">
                            <span class="s-icon">📝</span><span class="s-label">Save Draft</span><span class="s-desc">Finish later</span>
                        </div>
                        <div class="status-opt sel-pending" id="optPending" onclick="selectStatus('published')">
                            <span class="s-icon">🌐</span><span class="s-label">Publish Now</span><span class="s-desc">Live immediately</span>
                        </div>
                    </div>
                    <div class="footer-actions">
                        <a href="${pageContext.request.contextPath}/admin/manage-blogs" class="btn btn-cancel">← Cancel</a>
                        <button type="submit" class="btn btn-submit" id="submitBtn">
                            ${not empty blog ? '✏️ Update Blog' : '🌐 Publish Blog'}
                        </button>
                    </div>
                    <p style="font-size:11px;color:#94a3b8;margin-top:10px;font-style:italic;">Admin blogs publish instantly and appear live immediately.</p>
                </div>

            </div>
        </div>
    </form>
</div>

<script>
var CTX              = '${pageContext.request.contextPath}';
var isEditMode       = ${not empty blog ? 'true' : 'false'};
var hasExistingThumb = ${not empty blog.thumbnail ? 'true' : 'false'};
var existingGalleryRaw  = '${not empty blog.galleryImages ? blog.galleryImages : ""}';
var existingPaths    = existingGalleryRaw
    ? existingGalleryRaw.split(',').map(function(s){ return s.trim(); }).filter(Boolean)
    : [];

// ── State ──────────────────────────────────────────────────────
var newGalleryFiles = [];
var removedSet      = new Set();   // paths of existing images marked for removal

// ── Init existing gallery thumbnails ──────────────────────────
(function(){
    if (!existingPaths.length) return;
    var grid = document.getElementById('egGrid');
    if (!grid) return;
    existingPaths.forEach(function(p, i){
        var div = document.createElement('div');
        div.className = 'eg-item';
        div.id = 'egi-' + i;
        div.innerHTML =
            '<img src="' + CTX + '/' + p + '" alt="Photo ' + (i+1) + '" onerror="this.parentElement.style.display=\'none\'">' +
            '<div class="eg-overlay"><i class="fa-solid fa-xmark" style="font-size:18px;"></i><span>Removed</span></div>' +
            '<button type="button" class="eg-rm" onclick="toggleEgRemove(\'' + p + '\',' + i + ')" title="Remove">✕</button>';
        grid.appendChild(div);
    });
    refreshCounter();
})();

function toggleEgRemove(path, idx){
    if (removedSet.has(path)){ removedSet.delete(path); document.getElementById('egi-' + idx).classList.remove('removed'); }
    else { removedSet.add(path); document.getElementById('egi-' + idx).classList.add('removed'); }
    syncKeepField();
    refreshCounter();
}
function syncKeepField(){
    var keep = existingPaths.filter(function(p){ return !removedSet.has(p); });
    var f = document.getElementById('keepGalleryImages');
    if (f) f.value = keep.join(',');
}

// ── Gallery counter helpers ────────────────────────────────────
function totalGallery(){
    var kept = existingPaths.filter(function(p){ return !removedSet.has(p); }).length;
    return kept + newGalleryFiles.length;
}
function refreshCounter(){
    var n   = totalGallery();
    var pill = document.getElementById('galleryPill');
    pill.textContent = n + ' / 10';
    pill.className = 'gallery-count-pill';
    if (n >= 5 && n < 10) pill.classList.add('good');
    else if (n === 10)    pill.classList.add('full');
    else if (n > 0)       pill.classList.add('warn');

    var zone = document.getElementById('galleryZone');
    var txt  = document.getElementById('galleryZoneText');
    if (n >= 10){ zone.classList.add('disabled'); txt.textContent = 'Maximum 10 reached'; }
    else { zone.classList.remove('disabled'); txt.textContent = n === 0 ? 'Click to add photos' : 'Click to add more photos'; }
}

// ── Thumbnail ─────────────────────────────────────────────────
function handleThumbSelect(input){
    if (!input.files[0]) return;
    if (input.files[0].size > 5*1024*1024){ showErr('thumbErr','File too large. Max 5MB.'); input.value=''; return; }
    hideErr('thumbErr');
    var r = new FileReader();
    r.onload = function(e){
        var img = document.getElementById('thumbPreview');
        img.src = e.target.result; img.classList.add('show');
        var ph = document.getElementById('thumbPlaceholder'); if (ph) ph.style.display='none';
        document.getElementById('thumbZone').classList.add('has-file');
    };
    r.readAsDataURL(input.files[0]);
}

// ── Video tab switcher ─────────────────────────────────────────
function switchVideoTab(tab){
    document.getElementById('tabUpload').classList.toggle('active', tab==='upload');
    document.getElementById('tabUrl').classList.toggle('active', tab==='url');
    document.getElementById('panelUpload').classList.toggle('active', tab==='upload');
    document.getElementById('panelUrl').classList.toggle('active', tab==='url');
    // Clear unused tab so only one is submitted
    if (tab==='upload'){
        document.getElementById('videoUrlInput').value = '';
        document.getElementById('videoPreviewWrap').style.display = 'none';
        document.getElementById('videoPreviewFrame').src = '';
    } else {
        removeVideoFile();
    }
}

// ── Video file ────────────────────────────────────────────────
function handleVideoFile(input){
    if (!input.files[0]) return;
    var f = input.files[0];
    if (f.size > 200*1024*1024){ Swal.fire('Too Large','Video must be under 200MB.','warning'); input.value=''; return; }
    document.getElementById('videoFileName').textContent = f.name;
    document.getElementById('videoFileSize').textContent = fmtBytes(f.size);
    document.getElementById('videoFileBar').classList.add('show');
    document.getElementById('videoUploadZone').classList.add('has-file');
    document.getElementById('videoUploadZone').classList.remove('invalid-zone');
    hideErr('videoErr');
}
function removeVideoFile(){
    document.getElementById('videoFileInput').value = '';
    document.getElementById('videoFileBar').classList.remove('show');
    document.getElementById('videoUploadZone').classList.remove('has-file');
}
function fmtBytes(b){ return b < 1048576 ? (b/1024).toFixed(1)+' KB' : (b/1048576).toFixed(1)+' MB'; }

// ── Video URL preview ─────────────────────────────────────────
function previewVideoUrl(url){
    var e = toEmbed(url.trim());
    var w = document.getElementById('videoPreviewWrap');
    var f = document.getElementById('videoPreviewFrame');
    if (e){ f.src=e; w.style.display='block'; } else { f.src=''; w.style.display='none'; }
}
function toEmbed(url){
    if (!url) return null;
    var yt = url.match(/(?:youtube\.com\/(?:watch\?v=|embed\/)|youtu\.be\/)([a-zA-Z0-9_-]{11})/);
    if (yt) return 'https://www.youtube.com/embed/'+yt[1]+'?rel=0';
    var vi = url.match(/vimeo\.com\/(\d+)/);
    if (vi) return 'https://player.vimeo.com/video/'+vi[1];
    return null;
}
// Init URL tab if blog already has videoUrl
(function(){
    var v = document.getElementById('videoUrlInput');
    if (v && v.value){ switchVideoTab('url'); previewVideoUrl(v.value); }
})();

// ── Gallery upload ────────────────────────────────────────────
function handleGallery(input){
    var files = Array.from(input.files);
    hideErr('galleryErr');
    document.getElementById('galleryZone').classList.remove('invalid-zone');
    files.forEach(function(f){
        if (totalGallery() >= 10){ Swal.fire('Limit Reached','Max 10 gallery images.','info'); return; }
        if (f.size > 5*1024*1024){ Swal.fire('Too Large','"'+f.name+'" exceeds 5MB.','warning'); return; }
        newGalleryFiles.push(f);
    });
    input.value = '';
    renderNewPreviews();
    rebuildInput();
    refreshCounter();
}
function renderNewPreviews(){
    var grid = document.getElementById('gpGrid'); grid.innerHTML = '';
    var keptCount = existingPaths.filter(function(p){ return !removedSet.has(p); }).length;
    newGalleryFiles.forEach(function(f, i){
        var num = keptCount + i + 1;
        var r = new FileReader();
        r.onload = function(e){
            var div = document.createElement('div');
            div.className = 'gp-item';
            div.innerHTML =
                '<img src="'+e.target.result+'" alt="'+f.name+'">' +
                '<span class="gp-num">'+num+'</span>' +
                '<button type="button" class="gp-rm" onclick="removeNew('+i+')" title="Remove">✕</button>';
            grid.appendChild(div);
        };
        r.readAsDataURL(f);
    });
}
function removeNew(idx){
    newGalleryFiles.splice(idx,1);
    renderNewPreviews(); rebuildInput(); refreshCounter();
}
function rebuildInput(){
    try {
        var dt = new DataTransfer();
        newGalleryFiles.forEach(function(f){ dt.items.add(f); });
        document.getElementById('galleryInput').files = dt.files;
    } catch(e){}
}

// ── Char counter ──────────────────────────────────────────────
function updateChar(iId, cId, max){ document.getElementById(cId).textContent = document.getElementById(iId).value.length; }

// ── Category & status ─────────────────────────────────────────
function selectCat(el){
    document.querySelectorAll('.cat-btn').forEach(function(b){ b.classList.remove('selected'); });
    el.classList.add('selected');
    document.getElementById('categoryField').value = el.dataset.cat;
}
function selectStatus(s){
    document.getElementById('statusField').value = s;
    document.getElementById('optDraft').className   = 'status-opt' + (s==='draft'   ? ' sel-draft' : '');
    document.getElementById('optPending').className = 'status-opt' + (s==='pending' ? ' sel-pending' : '');
}

// ── Error helpers ─────────────────────────────────────────────
function showErr(id, msg){ var e=document.getElementById(id); if (!e) return; if(msg) e.textContent=msg; e.style.display='block'; }
function hideErr(id){ var e=document.getElementById(id); if(e) e.style.display='none'; }

// ── Live validate ─────────────────────────────────────────────
function liveValidate(){
    var t = document.getElementById('titleInput');
    if (t.value.trim().length>=5){ t.classList.add('valid'); t.classList.remove('invalid'); hideErr('titleErr'); }
    // Quill content live-validated in the text-change handler below
}

// ── AI Title ─────────────────────────────────────────────────
function generateTitle(){
    var topic = document.getElementById('topicInput').value.trim();
    if (!topic){ document.getElementById('topicInput').focus(); Swal.fire('Enter a Topic','Please enter a topic keyword first.','info'); return; }
    var btn = document.getElementById('genTitleBtn'); btn.classList.add('loading'); btn.disabled=true;
    fetch(CTX+'/ai/generate-title',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'topic='+encodeURIComponent(topic)+'&type=blog'})
    .then(function(r){ return r.text(); }).then(function(d){
        btn.classList.remove('loading'); btn.disabled=false;
        if (d && !d.startsWith('error:')){ document.getElementById('titleInput').value=d; updateChar('titleInput','titleCount',150); liveValidate(); }
        else Swal.fire('AI Error','Could not generate title.','warning');
    }).catch(function(){ btn.classList.remove('loading'); btn.disabled=false; });
}

// ── AI Content ────────────────────────────────────────────────
function generateDescription(){
    var title = document.getElementById('titleInput').value.trim();
    if (title.length<5){ Swal.fire('Enter Title First','Please enter or generate a title first.','info'); return; }
    var btn = document.getElementById('genDescBtn'); btn.classList.add('loading'); btn.disabled=true;
    fetch(CTX+'/ai/generate-description',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'title='+encodeURIComponent(title)+'&type=blog'})
    .then(function(r){ return r.text(); }).then(function(d){
        btn.classList.remove('loading'); btn.disabled=false;
        if (d && !d.startsWith('error:')){
            quill.root.innerHTML = d;
            syncRteChar();
            document.getElementById('qlWrapper').classList.remove('invalid-rte');
            hideErr('contentErr');
        }
        else Swal.fire('AI Error','Could not generate content.','warning');
    }).catch(function(){ btn.classList.remove('loading'); btn.disabled=false; });
}

// ── Form submit validation ────────────────────────────────────
document.getElementById('blogForm').addEventListener('submit', function(e){
    var title      = document.getElementById('titleInput');
    var thumbInput = document.getElementById('thumbInput');
    var ok = true; var errs = [];

    // Sync Quill HTML → hidden input before validation
    var htmlVal = quill.root.innerHTML;
    var textVal = quill.getText().trim();
    document.getElementById('contentInput').value = (textVal.length > 0) ? htmlVal : '';

    ['titleErr','contentErr','thumbErr','galleryErr','videoErr'].forEach(function(id){ hideErr(id); });
    title.classList.remove('invalid');
    document.getElementById('qlWrapper').classList.remove('invalid-rte');
    document.getElementById('thumbZone').classList.remove('invalid-zone');
    document.getElementById('galleryZone').classList.remove('invalid-zone');
    document.getElementById('videoUploadZone').classList.remove('invalid-zone');

    if (title.value.trim().length < 5){
        title.classList.add('invalid'); showErr('titleErr'); ok=false; errs.push('Title must be at least 5 characters.');
    }
    if (textVal.length < 50){
        document.getElementById('qlWrapper').classList.add('invalid-rte');
        showErr('contentErr'); ok=false; errs.push('Content must be at least 50 characters.');
    }
    var thumbOk = isEditMode ? (hasExistingThumb || thumbInput.files.length>0) : thumbInput.files.length>0;
    if (!thumbOk){
        showErr('thumbErr','Thumbnail is required.');
        document.getElementById('thumbZone').classList.add('invalid-zone'); ok=false; errs.push('Thumbnail is required.');
    }
    // Video required: must have a file uploaded OR a URL entered OR existing video (edit mode)
    var hasExistingVideo = isEditMode && document.querySelector('.existing-video-bar') !== null;
    var hasVideoFile = document.getElementById('videoFileInput').files.length > 0;
    var hasVideoUrl  = document.getElementById('videoUrlInput').value.trim().length > 0;
    if (!hasExistingVideo && !hasVideoFile && !hasVideoUrl){
        showErr('videoErr','A video is required. Please upload a file or add a YouTube/Vimeo URL.');
        document.getElementById('videoUploadZone').classList.add('invalid-zone'); ok=false; errs.push('Video is required (upload a file or add a URL).');
    }
    var gTotal = totalGallery();
    if (gTotal < 5){
        showErr('galleryErr','At least 5 gallery photos are required (you have '+gTotal+').');
        document.getElementById('galleryZone').classList.add('invalid-zone'); ok=false;
        errs.push('Add at least 5 gallery photos (currently '+gTotal+').');
    }

    if (!ok){
        e.preventDefault();
        Swal.fire({ icon:'warning', title:'Please fix the errors', html: errs.map(function(m){ return '• '+m; }).join('<br>'), confirmButtonColor:'#6366f1' });
        var firstErr = document.querySelector('.invalid, .invalid-zone');
        if (firstErr) setTimeout(function(){ firstErr.scrollIntoView({behavior:'smooth',block:'center'}); }, 300);
    } else {
        document.getElementById('submitBtn').disabled = true;
        document.getElementById('submitBtn').textContent = '⏳ Saving...';
    }
});

// ── Init ──────────────────────────────────────────────────────
selectStatus('${not empty blog ? blog.status : 'pending'}');
var curCat = '${not empty blog ? blog.category : 'Technology'}';
document.querySelectorAll('.cat-btn').forEach(function(b){ b.classList.toggle('selected', b.dataset.cat===curCat); });
refreshCounter();
</script>

<!-- Quill JS (must load after DOM) -->
<script src="https://cdn.quilljs.com/1.3.7/quill.min.js"></script>
<script>
/* ═══════════════════════════════════════════════════════════
   QUILL RICH TEXT EDITOR  — full Word-like toolbar
   ═══════════════════════════════════════════════════════════ */
var quill = new Quill('#quillEditor', {
    theme: 'snow',
    placeholder: 'Write your blog content here… Use the toolbar above to format text.',
    modules: {
        toolbar: {
            container: [
                // Headings & paragraph
                [{ 'header': [1, 2, 3, 4, false] }],
                // Font family
                [{ 'font': ['', 'serif', 'monospace'] }],
                // Font size
                [{ 'size': ['small', false, 'large', 'huge'] }],
                // Bold, italic, underline, strikethrough
                ['bold', 'italic', 'underline', 'strike'],
                // Text & background colour
                [{ 'color': [] }, { 'background': [] }],
                // Lists & indent
                [{ 'list': 'ordered' }, { 'list': 'bullet' }],
                [{ 'indent': '-1' }, { 'indent': '+1' }],
                // Alignment
                [{ 'align': [] }],
                // Special blocks
                ['blockquote', 'code-block'],
                // Links & images & clean
                ['link', 'image', 'clean']
            ]
        }
    }
});

/* ── Load existing content (edit mode) ─────────────────────── */
(function(){
    var hidden = document.getElementById('contentInput');
    if (hidden && hidden.value && hidden.value.trim().length > 0) {
        quill.root.innerHTML = hidden.value;
    }
})();

/* ── Keep char counter in sync ──────────────────────────────── */
function syncRteChar(){
    var txt   = quill.getText().trim();
    var len   = txt.length;
    var span  = document.getElementById('rteCharCount');
    var MAX   = 10000;
    span.textContent = len + ' / ' + MAX + ' chars';
    span.className   = 'rte-char-count' + (len > MAX ? ' over' : len > MAX * 0.85 ? ' warn' : '');
    // Live clear error once enough text typed
    if (len >= 50){
        document.getElementById('qlWrapper').classList.remove('invalid-rte');
        hideErr('contentErr');
    }
}
quill.on('text-change', syncRteChar);
syncRteChar();  // run once on init so counter shows correct value in edit mode

/* ── Sync hidden input on every keystroke (safety net) ─────── */
quill.on('text-change', function(){
    var txt = quill.getText().trim();
    document.getElementById('contentInput').value = txt.length > 0 ? quill.root.innerHTML : '';
});
</script>
</body>
</html>