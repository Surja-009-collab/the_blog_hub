<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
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
    <title>Edit Podcast — The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700&family=Lora:wght@600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
     <link href="https://cdn.quilljs.com/1.3.7/quill.snow.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *,*::before,*::after{margin:0;padding:0;box-sizing:border-box;}
        body{display:flex;min-height:100vh;background:#f8fafc;color:#1e293b;font-family:'Sora',sans-serif;}
        .main{flex:1;padding:36px 40px 60px;overflow-y:auto;}
        .page-header{margin-bottom:24px;}
        .page-header h1{font-family:'Lora',serif;font-size:28px;color:#0f172a;display:flex;align-items:center;gap:10px;}
        .page-header p{color:#64748b;margin-top:6px;font-size:14px;}

        .edit-banner{background:#fefce8;border:1px solid #fde68a;padding:13px 20px;border-radius:12px;margin-bottom:22px;font-size:13px;font-weight:600;color:#92400e;display:flex;align-items:center;gap:10px;}

        .result-banner{display:none;padding:15px 22px;border-radius:14px;margin-bottom:22px;font-size:14px;font-weight:600;align-items:center;gap:12px;}
        .result-banner.show{display:flex;}
        .banner-success{background:#dcfce7;border:1px solid #bbf7d0;color:#15803d;}
        .banner-error{background:#fee2e2;border:1px solid #fecaca;color:#b91c1c;}
        .banner-actions{margin-left:auto;}
        .banner-link{padding:8px 16px;background:rgba(0,0,0,0.08);border-radius:8px;text-decoration:none;color:inherit;font-size:13px;font-weight:700;}

        .editor-grid{display:grid;grid-template-columns:1.5fr 1fr;gap:24px;max-width:1200px;}

        .card{background:#fff;padding:26px 28px;border-radius:18px;border:1px solid #e2e8f0;box-shadow:0 2px 10px rgba(0,0,0,0.04);margin-bottom:20px;}
        .card-title{font-size:14px;font-weight:700;color:#0f172a;margin-bottom:18px;display:flex;align-items:center;gap:8px;}

        .form-group{margin-bottom:20px;}
        .form-group label{display:block;font-weight:700;font-size:13px;margin-bottom:8px;color:#1e293b;}
        .req{color:#ef4444;}
        .char-count{font-size:11px;color:#94a3b8;text-align:right;margin-top:3px;}
        .err-hint{color:#ef4444;font-size:11px;margin-top:4px;display:none;font-weight:600;}

        input[type="text"],textarea{width:100%;padding:13px 15px;border-radius:11px;border:1.5px solid #e2e8f0;background:#f8fafc;font-size:14px;font-family:'Sora',sans-serif;outline:none;transition:0.2s;color:#1e293b;}
        input:focus,textarea:focus{border-color:#3b82f6;background:#fff;box-shadow:0 0 0 3px rgba(59,130,246,0.08);}
        input.invalid,textarea.invalid{border-color:#ef4444!important;background:#fef2f2!important;}

        .ai-row{display:flex;gap:8px;margin-top:8px;flex-wrap:wrap;}
        .btn-ai{display:inline-flex;align-items:center;gap:6px;padding:8px 14px;background:#eff6ff;color:#3b82f6;border:1px solid #bfdbfe;border-radius:9px;font-size:12px;font-weight:700;cursor:pointer;transition:0.2s;font-family:'Sora',sans-serif;}
        .btn-ai:hover{background:#dbeafe;}
        .btn-ai:disabled{opacity:0.5;cursor:not-allowed;}
        .spin{animation:spin 1s linear infinite;display:none;}
        .btn-ai.loading .spin{display:inline;}
        .btn-ai.loading .ai-icon{display:none;}
        @keyframes spin{to{transform:rotate(360deg);}}

        /* ── Audio info box ── */
        .audio-info{background:#f8fafc;border:1.5px solid #e2e8f0;border-radius:11px;padding:13px 16px;display:flex;align-items:center;gap:12px;font-size:13px;color:#475569;}
        .audio-info a{color:#3b82f6;font-weight:600;text-decoration:none;word-break:break-all;}
        .audio-info a:hover{text-decoration:underline;}

        /* ── Audio upload zone ── */
        .upload-zone{border:2px dashed #cbd5e1;border-radius:14px;padding:24px;text-align:center;cursor:pointer;transition:0.2s;background:#f8fafc;min-height:110px;display:flex;flex-direction:column;align-items:center;justify-content:center;}
        .upload-zone:hover{border-color:#3b82f6;background:#eff6ff;}
        .upload-zone.has-file{border-color:#22c55e;background:#f0fdf4;}
        .upload-zone .u-icon{font-size:26px;margin-bottom:6px;}
        .upload-zone p{font-size:13px;font-weight:600;color:#475569;margin:0;}
        .upload-zone small{font-size:11px;color:#94a3b8;margin-top:3px;}

        /* ── Category grid ── */
        .cat-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:10px;}
        .cat-btn{padding:12px 8px;border-radius:12px;border:2px solid #e2e8f0;background:#f8fafc;cursor:pointer;text-align:center;transition:0.2s;font-family:'Sora',sans-serif;}
        .cat-btn:hover,.cat-btn.selected{border-color:#3b82f6;background:#eff6ff;}
        .cat-btn .icon{font-size:22px;display:block;margin-bottom:4px;}
        .cat-btn .label{font-size:11px;font-weight:700;color:#475569;}
        .cat-btn.selected .label{color:#2563eb;}

        /* ── Cover zone ── */
        .cover-zone{position:relative;border:2px dashed #cbd5e1;border-radius:14px;overflow:hidden;cursor:pointer;transition:0.2s;background:#f8fafc;min-height:160px;display:flex;align-items:center;justify-content:center;}
        .cover-zone:hover{border-color:#3b82f6;}
        .cover-zone.has-file{border-color:#22c55e;border-style:solid;}
        .cover-existing-img{width:100%;height:160px;object-fit:cover;display:block;border-radius:12px;}
        .cover-overlay-label{position:absolute;inset:0;background:rgba(0,0,0,0.5);display:flex;flex-direction:column;align-items:center;justify-content:center;gap:6px;opacity:0;transition:0.2s;}
        .cover-zone:hover .cover-overlay-label{opacity:1;}
        .cover-overlay-label i{font-size:24px;color:white;}
        .cover-overlay-label span{font-size:12px;color:white;font-weight:600;}
        .cover-placeholder{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:6px;padding:30px;text-align:center;}
        .cover-placeholder .u-icon{font-size:30px;}
        .cover-placeholder p{font-size:13px;font-weight:600;color:#475569;}
        .cover-placeholder small{font-size:11px;color:#94a3b8;}
        .new-cover-preview{width:100%;height:160px;object-fit:cover;display:none;border-radius:12px;}
        .new-cover-preview.show{display:block;}

        /* ── Status toggle ── */
        .status-toggle{display:flex;gap:10px;}
        .status-opt{flex:1;padding:12px;border-radius:11px;border:2px solid #e2e8f0;background:#f8fafc;cursor:pointer;text-align:center;transition:0.2s;}
        .status-opt .s-icon{font-size:20px;display:block;margin-bottom:4px;}
        .status-opt .s-label{font-size:12px;font-weight:700;}
        .status-opt .s-desc{font-size:10px;color:#94a3b8;margin-top:2px;}
        .status-opt.selected-draft{border-color:#6b7280;background:#f1f5f9;}
        .status-opt.selected-pending{border-color:#3b82f6;background:#eff6ff;}

        /* ── Footer ── */
        .footer-actions{display:flex;gap:12px;margin-top:16px;}
        .btn{padding:13px 24px;border-radius:10px;font-weight:700;cursor:pointer;transition:0.25s;border:none;font-size:14px;font-family:'Sora',sans-serif;}
        .btn-cancel{background:#f1f5f9;color:#475569;text-decoration:none;display:inline-flex;align-items:center;}
        .btn-cancel:hover{background:#e2e8f0;}
        .btn-submit{background:linear-gradient(135deg,#3b82f6,#6366f1);color:#fff;flex:1;}
        .btn-submit:hover{opacity:0.9;}
        .btn-submit:disabled{opacity:0.6;cursor:not-allowed;}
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

        @media(max-width:900px){
            .editor-grid{grid-template-columns:1fr;}
            .main{padding:20px 16px 50px;}
        }
    </style>
</head>
<body>
<jsp:include page="slidebar.jsp" />

<div class="main">
    <div class="page-header">
        <h1>✏️ Edit Podcast</h1>
        <p>Update your podcast details. Admin will re-review on submission.</p>
    </div>

    <div class="edit-banner">
        ✏️ <strong>Edit Mode:</strong>&nbsp;You are editing "<strong>${podcast.title}</strong>".
    </div>

    <div class="result-banner banner-success" id="bannerSuccess">
        <span>✅ Podcast updated successfully! Admin will review your changes.</span>
        <div class="banner-actions">
            <a href="${pageContext.request.contextPath}/author/my-podcasts" class="banner-link">← Back to My Podcasts</a>
        </div>
    </div>
    <div class="result-banner banner-error" id="bannerError">
        <span id="bannerErrorText">❌ Failed to update podcast.</span>
    </div>

    <form id="editForm" enctype="multipart/form-data">
        <input type="hidden" name="id"            value="${podcast.id}">
        <input type="hidden" name="existingCover" id="existingCover" value="${podcast.coverImage}">
        <input type="hidden" name="existingAudio" id="existingAudio" value="${podcast.filePath}">
        <input type="hidden" name="category"      id="categoryField" value="${podcast.category}">
        <input type="hidden" name="status"        id="statusField"   value="${podcast.status}">

        <div class="editor-grid">

            <!-- ════ LEFT COLUMN ════ -->
            <div>

                <!-- Podcast Details -->
                <div class="card">
                    <div class="card-title">🎧 Podcast Details</div>

                    <div class="form-group">
                        <label>Title <span class="req">*</span></label>
                        <input type="text" id="titleInput" name="title"
                               value="${podcast.title}" maxlength="150"
                               oninput="updateChar('titleInput','titleCount',150)">
                        <div class="char-count"><span id="titleCount">${fn:length(podcast.title)}</span>/150</div>
                        <div class="err-hint" id="titleErr">Title must be at least 5 characters.</div>
                        <div class="ai-row">
                            <input type="text" id="topicInput" placeholder="Enter topic to regenerate title..."
                                   style="flex:1;padding:9px 12px;font-size:13px;border:1.5px solid #e2e8f0;border-radius:9px;background:#f8fafc;outline:none;font-family:'Sora',sans-serif;">
                            <button type="button" class="btn-ai" id="genTitleBtn" onclick="generateTitle()">
                                <span class="ai-icon">✨</span><span class="spin">↻</span> Regenerate
                            </button>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Description <span class="req">*</span></label>
                         <span class="hint">(min 20 characters)</span>
                        </label>
                        <input type="hidden" id="descHidden" name="description" value="" data-existing="${podcast.description}">
                        <div class="ql-wrapper" id="qlWrapper">
                            <div id="quillEditor"></div>
                        </div>
                        <div class="rte-footer">
                            <span class="rte-err" id="descErr">Description must be at least 20 characters.</span>
                            <span class="rte-count" id="rteCount">0 chars (min 20)</span>
                        </div>
                </div>
                <!-- END Podcast Details card -->

                                <!-- Media File — Audio or Video depending on mediaType -->
                <div class="card">
                    <c:choose>
                        <c:when test="${podcast.mediaType eq 'video'}">
                            <div class="card-title">🎬 Video File</div>
                            <p style="font-size:13px;color:#64748b;margin-bottom:12px;">
                                Current video shown below. You may replace it by uploading a new video file.
                            </p>
                            <video controls style="width:100%;border-radius:11px;margin-bottom:14px;max-height:220px;background:#000;">
                                <source src="${pageContext.request.contextPath}/${podcast.filePath}" type="video/mp4">
                                Your browser does not support the video element.
                            </video>
                        </c:when>
                        <c:otherwise>
                            <div class="card-title">🎵 Audio File</div>
                            <p style="font-size:13px;color:#64748b;margin-bottom:12px;">
                                Current file shown below. You may replace it by uploading a new audio file.
                            </p>
                            <div class="audio-file-info" style="margin-bottom:14px;">
                                <i class="fa-solid fa-music" style="color:#6366f1;font-size:18px;flex-shrink:0;"></i>
                                <span>Current: <a href="${pageContext.request.contextPath}/${podcast.filePath}"
                                      target="_blank">${podcast.filePath}</a></span>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <input type="hidden" name="existingAudio" value="${podcast.filePath}">
                    <input type="hidden" name="mediaType"     value="${podcast.mediaType}">

                    <div class="cover-zone" id="audioZone"
                         onclick="document.getElementById('audioInput').click()"
                         style="min-height:100px;">
                        <div class="cover-placeholder" id="audioPlaceholder">
                            <c:choose>
                                <c:when test="${podcast.mediaType eq 'video'}">
                                    <span class="u-icon">🎬</span>
                                    <p>Click to replace video</p>
                                    <small>MP4, WEBM, MOV · Max 200MB</small>
                                </c:when>
                                <c:otherwise>
                                    <span class="u-icon">🎵</span>
                                    <p>Click to replace audio</p>
                                    <small>MP3, WAV, OGG · Max 50MB</small>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    <div class="err-hint" id="audioErr">
                        <c:choose>
                            <c:when test="${podcast.mediaType eq 'video'}">File too large. Max 200MB.</c:when>
                            <c:otherwise>File too large. Max 50MB.</c:otherwise>
                        </c:choose>
                    </div>
                    <c:choose>
                        <c:when test="${podcast.mediaType eq 'video'}">
                            <input type="file" id="audioInput" name="audioFile" style="display:none;"
                                   accept="video/mp4,video/webm,video/quicktime"
                                   onchange="handleAudioSelect(this)">
                        </c:when>
                        <c:otherwise>
                            <input type="file" id="audioInput" name="audioFile" style="display:none;"
                                   accept="audio/mpeg,audio/wav,audio/ogg,audio/mp4"
                                   onchange="handleAudioSelect(this)">
                        </c:otherwise>
                    </c:choose>
                    <p id="audioChangeNote" style="display:none;font-size:11px;color:#22c55e;margin-top:6px;font-weight:600;">
                        <c:choose>
                            <c:when test="${podcast.mediaType eq 'video'}">✅ New video selected — will replace existing on save.</c:when>
                            <c:otherwise>✅ New audio selected — will replace existing on save.</c:otherwise>
                        </c:choose>
                    </p>
                </div>
            </div>
                <!-- END Audio File card -->

            </div>
            <!-- ════ END LEFT COLUMN ════ -->

            <!-- ════ RIGHT COLUMN ════ -->
            <div>

                <!-- Category -->
                <div class="card">
                    <div class="card-title">🗂️ Category</div>
                    <div class="cat-grid">
                        <div class="cat-btn ${podcast.category == 'AI' ? 'selected' : ''}"         data-cat="AI"         onclick="selectCat(this)"><span class="icon">🤖</span><span class="label">AI</span></div>
                        <div class="cat-btn ${podcast.category == 'Technology' ? 'selected' : ''}" data-cat="Technology" onclick="selectCat(this)"><span class="icon">💻</span><span class="label">Technology</span></div>
                        <div class="cat-btn ${podcast.category == 'Startup' ? 'selected' : ''}"    data-cat="Startup"    onclick="selectCat(this)"><span class="icon">🚀</span><span class="label">Startup</span></div>
                        <div class="cat-btn ${podcast.category == 'Business' ? 'selected' : ''}"   data-cat="Business"   onclick="selectCat(this)"><span class="icon">💼</span><span class="label">Business</span></div>
                        <div class="cat-btn ${podcast.category == 'Science' ? 'selected' : ''}"    data-cat="Science"    onclick="selectCat(this)"><span class="icon">🔬</span><span class="label">Science</span></div>
                        <div class="cat-btn ${podcast.category == 'Education' ? 'selected' : ''}"  data-cat="Education"  onclick="selectCat(this)"><span class="icon">🎓</span><span class="label">Education</span></div>
                    </div>
                </div>

                <!-- Cover Image -->
                <div class="card">
                    <div class="card-title">🖼️ Cover Image</div>
                    <p style="font-size:12px;color:#64748b;margin-bottom:10px;">Click to replace cover image.</p>

                    <div class="cover-zone" id="coverZone"
                         onclick="document.getElementById('coverInput').click()">
                        <c:choose>
                            <c:when test="${not empty podcast.coverImage}">
                                <img src="${pageContext.request.contextPath}/${podcast.coverImage}"
                                     class="cover-existing-img" id="existingCoverImg"
                                     alt="Cover"
                                     onerror="this.style.display='none';document.getElementById('coverPlaceholderEl').style.display='flex'">
                                <div class="cover-overlay-label">
                                    <i class="fa-solid fa-camera"></i>
                                    <span>Click to change</span>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="cover-placeholder" id="coverPlaceholderEl">
                                    <span class="u-icon">🖼️</span>
                                    <p>Click to upload cover</p>
                                    <small>JPG, PNG, WEBP · Max 2MB</small>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        <img id="newCoverPreview" class="new-cover-preview" alt="New cover">
                    </div>

                    <div class="err-hint" id="coverErr">Image too large. Max 2MB.</div>
                    <input type="file" id="coverInput" name="coverImage" style="display:none;"
                           accept="image/jpeg,image/png,image/webp"
                           onchange="handleCoverSelect(this)">
                    <p id="coverChangeNote" style="display:none;font-size:11px;color:#22c55e;margin-top:6px;font-weight:600;">
                        ✅ New cover selected.
                    </p>
                </div>

                <!-- Status + Submit -->
                <div class="card">
                    <div class="card-title">📋 Submit Status</div>
                    <div class="status-toggle">
                        <div class="status-opt" id="optDraft" onclick="selectStatus('draft')">
                            <span class="s-icon">📝</span>
                            <span class="s-label">Save Draft</span>
                            <span class="s-desc">Finish later</span>
                        </div>
                        <div class="status-opt" id="optPending" onclick="selectStatus('pending')">
                            <span class="s-icon">🚀</span>
                            <span class="s-label">Submit</span>
                            <span class="s-desc">For admin review</span>
                        </div>
                    </div>
                    <div class="footer-actions">
                        <a href="${pageContext.request.contextPath}/author/my-podcasts" class="btn btn-cancel">← Cancel</a>
                        <button type="button" class="btn btn-submit" id="submitBtn" onclick="updatePodcast()">
                            💾 Save Changes
                        </button>
                    </div>
                    <p style="font-size:11px;color:#94a3b8;margin-top:10px;font-style:italic;">
                        Admin will re-review any submitted changes.
                    </p>
                </div>

            </div>
            <!-- ════ END RIGHT COLUMN ════ -->

        </div>
        <!-- END editor-grid -->

    </form>
</div>

<script>
    const CTX = '${pageContext.request.contextPath}';

    function updateChar(inputId, countId, max) {
        document.getElementById(countId).textContent = document.getElementById(inputId).value.length;
    }

    function selectCat(el) {
        document.querySelectorAll('.cat-btn').forEach(b => b.classList.remove('selected'));
        el.classList.add('selected');
        document.getElementById('categoryField').value = el.dataset.cat;
    }

    function handleCoverSelect(input) {
        if (!input.files[0]) return;
        if (input.files[0].size > 2*1024*1024) {
            document.getElementById('coverErr').style.display='block'; input.value=''; return;
        }
        document.getElementById('coverErr').style.display='none';
        const reader = new FileReader();
        reader.onload = e => {
            const newPrev = document.getElementById('newCoverPreview');
            const existImg = document.getElementById('existingCoverImg');
            if (existImg) existImg.style.display='none';
            const placeholder = document.getElementById('coverPlaceholderEl');
            if (placeholder) placeholder.style.display='none';
            newPrev.src=e.target.result; newPrev.classList.add('show');
            document.getElementById('coverZone').classList.add('has-file');
            document.getElementById('coverChangeNote').style.display='block';
        };
        reader.readAsDataURL(input.files[0]);
    }

    function handleAudioSelect(input) {
        if (!input.files[0]) return;
        const isVideo = ('${podcast.mediaType}' === 'video');
        const maxBytes = isVideo ? 200 * 1024 * 1024 : 50 * 1024 * 1024;
        if (input.files[0].size > maxBytes) {
            document.getElementById('audioErr').style.display = 'block';
            input.value = '';
            return;
        }
        document.getElementById('audioErr').style.display = 'none';
        const zone = document.getElementById('audioZone');
        zone.classList.add('has-file');
        document.getElementById('audioPlaceholder').innerHTML =
            '<span class="u-icon">' + (isVideo ? '🎬' : '✅') + '</span><p style="word-break:break-all;font-size:12px;">'
            + input.files[0].name + '</p>';
        document.getElementById('audioChangeNote').style.display = 'block';
    }

    function updatePodcast() {
        const title = document.getElementById('titleInput');
        let ok = true;

        document.getElementById('titleErr').style.display = 'none';
        document.getElementById('descErr').style.display  = 'none';
        title.classList.remove('invalid');
        document.getElementById('qlWrapper').classList.remove('invalid-rte');

        // Sync quill content before validation
        var quillTxt = window._quill ? window._quill.getText().trim() : '';
        document.getElementById('descHidden').value = (quillTxt.length > 0 && window._quill) ? window._quill.root.innerHTML : '';

        if (title.value.trim().length < 5) { title.classList.add('invalid'); document.getElementById('titleErr').style.display='block'; ok=false; }
        if (quillTxt.length < 20) { document.getElementById('qlWrapper').classList.add('invalid-rte'); document.getElementById('descErr').style.display='block'; ok=false; }
        if (!ok) return;

        const submitBtn = document.getElementById('submitBtn');
        submitBtn.disabled=true; submitBtn.textContent='⏳ Saving...';

        fetch(CTX + '/admin/update-podcast', { method:'POST', body: new FormData(document.getElementById('editForm')) })
        .then(r => r.text())
        .then(res => {
            submitBtn.disabled=false; submitBtn.textContent='🚀 Update Podcast';
            if (res === 'success') {
                document.getElementById('bannerSuccess').classList.add('show');
                document.getElementById('bannerError').classList.remove('show');
                window.scrollTo({top:0,behavior:'smooth'});
            } else {
                const msg = res.startsWith('error:') ? res.replace('error:','Error: ') : 'Failed to update. Please try again.';
                document.getElementById('bannerErrorText').textContent = '❌ ' + msg;
                document.getElementById('bannerError').classList.add('show');
                document.getElementById('bannerSuccess').classList.remove('show');
                window.scrollTo({top:0,behavior:'smooth'});
            }
        })
        .catch(() => {
            submitBtn.disabled=false; submitBtn.textContent='🚀 Update Podcast';
            document.getElementById('bannerErrorText').textContent = '❌ Network error. Please try again.';
            document.getElementById('bannerError').classList.add('show');
        });
    }

    function generateTitle() {
        const topic=document.getElementById('topicInput').value.trim();
        if(!topic){Swal.fire('Enter a Topic','Please enter a topic keyword first.','info');return;}
        const btn=document.getElementById('genTitleBtn');
        btn.classList.add('loading');btn.disabled=true;
        fetch(CTX+'/ai/generate-title',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'topic='+encodeURIComponent(topic)+'&type=podcast'})
        .then(r=>r.text()).then(data=>{
            btn.classList.remove('loading');btn.disabled=false;
            if(data&&!data.startsWith('error:')){document.getElementById('titleInput').value=data;updateChar('titleInput','titleCount',150);}
            else Swal.fire('AI Error','Could not generate title.','warning');
        }).catch(()=>{btn.classList.remove('loading');btn.disabled=false;});
    }

    function generateDescription() {
        const title=document.getElementById('titleInput').value.trim();
        if(title.length<5){Swal.fire('Enter Title First','Please enter or generate a title first.','info');return;}
        const btn=document.getElementById('genDescBtn');
        btn.classList.add('loading');btn.disabled=true;
        fetch(CTX+'/ai/generate-description',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'title='+encodeURIComponent(title)+'&type=podcast'})
        .then(r=>r.text()).then(data=>{
            btn.classList.remove('loading');btn.disabled=false;
            if(data&&!data.startsWith('error:')){window._quill.root.innerHTML=data;window._quill.update();}
            else Swal.fire('AI Error','Could not generate description.','warning');
        }).catch(()=>{btn.classList.remove('loading');btn.disabled=false;});
    }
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
