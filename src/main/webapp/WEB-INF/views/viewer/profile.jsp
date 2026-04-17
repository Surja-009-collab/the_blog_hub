<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>My Profile - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
        body { background:#f1f5f9; color:#1e293b; min-height:100vh; display:flex; flex-direction:column; }

        /* ── TOP BAR ── */
        .top-bar {
            background:white;
            border-bottom:1px solid #e2e8f0;
            padding:14px 40px;
            display:flex;
            align-items:center;
            justify-content:space-between;
            position:sticky;
            top:0;
            z-index:100;
            box-shadow:0 2px 8px rgba(0,0,0,0.04);
        }
        .top-bar-left { display:flex; align-items:center; gap:16px; }
        .back-btn {
            display:flex; align-items:center; gap:8px;
            padding:8px 18px; background:#f1f5f9; color:#475569;
            border-radius:10px; text-decoration:none;
            font-size:13px; font-weight:600;
            border:1px solid #e2e8f0; transition:0.2s;
        }
        .back-btn:hover { background:#3b82f6; color:white; border-color:#3b82f6; }
        .page-title { font-size:18px; font-weight:700; color:#0f172a; }
        .logout-btn {
            display:flex; align-items:center; gap:8px;
            padding:8px 18px; background:#fef2f2; color:#ef4444;
            border-radius:10px; text-decoration:none;
            font-size:13px; font-weight:600;
            border:1px solid #fecaca; transition:0.2s;
        }
        .logout-btn:hover { background:#ef4444; color:white; border-color:#ef4444; }

        /* ── PAGE CONTENT ── */
        .page-wrapper {
            padding:36px 40px;
            max-width:960px;
            margin:0 auto;
            width:100%;
            flex:1;
        }

        /* ── SUCCESS ALERT ── */
        .alert-success {
            background:#dcfce7; color:#15803d;
            padding:12px 18px; border-radius:12px;
            display:none; align-items:center; gap:10px;
            margin-bottom:24px; font-size:14px; font-weight:600;
            border:1px solid #bbf7d0;
        }

        /* ── PROFILE BANNER ── */
        .profile-banner {
            background:linear-gradient(135deg,#1e40af 0%,#3b82f6 60%,#60a5fa 100%);
            border-radius:20px;
            padding:36px 40px;
            display:flex;
            align-items:center;
            gap:28px;
            margin-bottom:24px;
            position:relative;
            overflow:hidden;
        }
        .profile-banner::before {
            content:''; position:absolute; right:-40px; top:-40px;
            width:180px; height:180px;
            background:rgba(255,255,255,0.06); border-radius:50%;
        }
        /* Avatar wrapper — clicking this opens file picker */
        .avatar-wrapper {
            position:relative;
            width:90px; height:90px;
            flex-shrink:0;
            cursor:pointer;
        }
        .avatar-wrapper img {
            width:90px; height:90px;
            border-radius:50%;
            border:3px solid rgba(255,255,255,0.8);
            object-fit:cover;
            display:block;
        }
        /* Camera overlay appears on hover */
        .avatar-overlay {
            position:absolute; inset:0;
            border-radius:50%;
            background:rgba(0,0,0,0.45);
            display:flex; flex-direction:column;
            align-items:center; justify-content:center;
            opacity:0; transition:0.2s;
            color:white; font-size:11px; font-weight:600; gap:4px;
        }
        .avatar-overlay i { font-size:18px; }
        .avatar-wrapper:hover .avatar-overlay { opacity:1; }

        .banner-info { flex:1; }
        .banner-info h2 { font-size:24px; font-weight:700; color:white; margin-bottom:4px; }
        .banner-info p { color:rgba(255,255,255,0.8); font-size:13px; margin-bottom:10px; }
        .viewer-badge {
            display:inline-flex; align-items:center; gap:6px;
            background:rgba(255,255,255,0.2); color:white;
            padding:4px 14px; border-radius:20px;
            font-size:12px; font-weight:600;
            border:1px solid rgba(255,255,255,0.3);
        }

        /* ── CARD ── */
        .card {
            background:white; border-radius:16px;
            border:1px solid #e2e8f0;
            box-shadow:0 2px 12px rgba(0,0,0,0.04);
            margin-bottom:24px;
            overflow:hidden;
        }
        .card-header {
            padding:18px 24px;
            border-bottom:1px solid #f1f5f9;
            display:flex; align-items:center; justify-content:space-between;
        }
        .card-header h3 {
            font-size:15px; font-weight:700; color:#0f172a;
            display:flex; align-items:center; gap:8px;
        }
        .card-header h3 i { color:#3b82f6; font-size:14px; }
        .card-body { padding:24px; }

        /* ── FORM ── */
        .form-grid { display:grid; grid-template-columns:1fr 1fr; gap:18px; }
        .form-group { display:flex; flex-direction:column; }
        .form-group.full { grid-column:1 / -1; }
        .form-group label {
            font-size:11px; font-weight:600; color:#64748b;
            margin-bottom:6px; text-transform:uppercase; letter-spacing:0.4px;
        }
        .form-group input,
        .form-group textarea {
            padding:11px 14px; border-radius:10px;
            border:1.5px solid #e2e8f0;
            font-size:14px; font-family:'Poppins',sans-serif;
            background:#f8fafc; color:#1e293b;
            transition:0.2s; outline:none;
        }
        .form-group input:focus,
        .form-group textarea:focus {
            border-color:#3b82f6; background:white;
            box-shadow:0 0 0 3px rgba(59,130,246,0.1);
        }
        .form-group input.readonly-field {
            background:#f1f5f9; color:#94a3b8; cursor:not-allowed;
        }
        .form-group input.invalid,
        .form-group textarea.invalid {
            border-color:#ef4444; background:#fef2f2;
        }
        .error-msg {
            color:#ef4444; font-size:11px;
            margin-top:4px; font-weight:500; display:none;
        }

        /* ── BUTTONS ── */
        .save-btn {
            padding:9px 22px; background:#3b82f6; color:white;
            border:none; border-radius:10px; font-size:13px;
            font-weight:600; cursor:pointer; font-family:'Poppins',sans-serif;
            transition:0.2s; display:flex; align-items:center; gap:7px;
        }
        .save-btn:hover { background:#2563eb; }
        .update-pass-btn {
            padding:9px 22px; background:#fef2f2; color:#ef4444;
            border:1.5px solid #fecaca; border-radius:10px;
            font-size:13px; font-weight:600; cursor:pointer;
            font-family:'Poppins',sans-serif; transition:0.2s;
            display:flex; align-items:center; gap:7px;
        }
        .update-pass-btn:hover { background:#ef4444; color:white; border-color:#ef4444; }

        /* ── FOOTER ── */
        .profile-footer {
            background:white;
            border-top:1px solid #e2e8f0;
            text-align:center;
            padding:18px 40px;
            font-size:13px;
            color:#94a3b8;
            margin-top:auto;
        }
        .profile-footer a {
            color:#3b82f6; text-decoration:none; font-weight:600;
        }
        .profile-footer a:hover { text-decoration:underline; }
    </style>
</head>
<body>

    <%-- ── TOP BAR ── --%>
    <div class="top-bar">
        <div class="top-bar-left">
            <a href="${pageContext.request.contextPath}/viewer/home" class="back-btn">
                <i class="fa-solid fa-arrow-left"></i> Back to Home
            </a>
            <span class="page-title">My Profile</span>
        </div>
        <a href="${pageContext.request.contextPath}/auth/logout" class="logout-btn">
            <i class="fa-solid fa-right-from-bracket"></i> Logout
        </a>
    </div>

    <div class="page-wrapper">

        <%-- ── SUCCESS ALERT ── --%>
        <div id="successAlert" class="alert-success">
            <i class="fa-solid fa-circle-check"></i>
            <strong>Profile updated successfully!</strong>
        </div>

        <%-- ── PROFILE BANNER ── --%>
        <%--
            HOW PHOTO UPLOAD WORKS:
            - The avatar-wrapper div has onclick="document.getElementById('photoInput').click()"
            - This opens the file picker when the user clicks anywhere on the avatar
            - A camera overlay appears on hover so the user knows it is clickable
            - The hidden file input is INSIDE the profileForm so it submits with the form
        --%>
        <div class="profile-banner">
            <div class="avatar-wrapper" onclick="document.getElementById('photoInput').click()"
                 title="Click to change photo">
                <c:choose>
                    <c:when test="${not empty sessionScope.user.profilePhoto}">
                        <img src="${pageContext.request.contextPath}/${sessionScope.user.profilePhoto}"
                             id="profilePreview"
                             onerror="this.src='${pageContext.request.contextPath}/assets/images/default-user.png'">
                    </c:when>
                    <c:otherwise>
                        <img src="${pageContext.request.contextPath}/assets/images/default-user.png"
                             id="profilePreview">
                    </c:otherwise>
                </c:choose>
                <div class="avatar-overlay">
                    <i class="fa-solid fa-camera"></i>
                    Change
                </div>
            </div>

            <div class="banner-info">
                <h2>${sessionScope.user.fullName}</h2>
                <p>${sessionScope.userEmail}</p>
                <span class="viewer-badge">
                    <i class="fa-solid fa-eye"></i> Viewer
                </span>
            </div>
        </div>

        <%-- ── PERSONAL INFORMATION CARD ── --%>
        <div class="card">
            <div class="card-header">
                <h3><i class="fa-solid fa-user"></i> Personal Information</h3>
                <button type="button" class="save-btn"
                        onclick="document.getElementById('profileForm').requestSubmit()">
                    <i class="fa-solid fa-floppy-disk"></i> Save Changes
                </button>
            </div>
            <div class="card-body">
                <%--
                    FORM:
                    - action points to /viewer/update-profile (POST, @ResponseBody returns "success"/"fail")
                    - enctype="multipart/form-data" is required for photo upload to work
                    - The hidden photoInput file input is inside this form
                      so when Save Changes is clicked, the selected photo is sent with the form data
                --%>
                <form id="profileForm"
                      action="${pageContext.request.contextPath}/viewer/update-profile"
                      method="POST"
                      enctype="multipart/form-data">

                    <%-- Hidden file input — triggered by clicking avatar --%>
                    <input type="file" id="photoInput" name="profilePhoto"
                           style="display:none;" onchange="previewImage(this)">

                    <div class="form-grid">
                        <div class="form-group">
                            <label>Full Name</label>
                            <input type="text" id="fullName" name="fullName"
                                   value="${sessionScope.user.fullName}"
                                   placeholder="Your full name">
                            <span class="error-msg" id="nameError">Name must be 3–30 letters.</span>
                        </div>

                        <div class="form-group">
                            <label>Email (Account ID)</label>
                            <input type="email"
                                   value="${sessionScope.userEmail}"
                                   class="readonly-field" disabled>
                        </div>

                        <div class="form-group full">
                            <label>Bio</label>
                            <textarea id="bio" name="bio" rows="3"
                                      placeholder="Tell us a little about yourself...">${sessionScope.user.bio}</textarea>
                            <span class="error-msg" id="bioError">Bio must be at least 10 characters.</span>
                        </div>

                        <div class="form-group">
                            <label>Instagram Username</label>
                            <input type="text" id="instagram" name="instagram"
                                   value="${sessionScope.user.instagram}"
                                   placeholder="@username">
                            <span class="error-msg" id="instaError">Must start with @</span>
                        </div>

                        <div class="form-group">
                            <label>Website / Portfolio</label>
                            <input type="text" id="website" name="website"
                                   value="${sessionScope.user.website}"
                                   placeholder="https://yoursite.com">
                            <span class="error-msg" id="webError">Must start with http</span>
                        </div>
                    </div>
                </form>
            </div>
        </div>

        <%-- ── SECURITY SETTINGS CARD ── --%>
        <div class="card">
            <div class="card-header">
                <h3><i class="fa-solid fa-lock"></i> Security Settings</h3>
                <button type="button" class="update-pass-btn" onclick="changePassword()">
                    <i class="fa-solid fa-key"></i> Update Password
                </button>
            </div>
            <div class="card-body">
                <form id="passwordForm">
                    <div class="form-grid">
                        <div class="form-group">
                            <label>Current Password</label>
                            <input type="password" id="currentPass"
                                   placeholder="Enter current password">
                            <span class="error-msg" id="currPassError">Required field.</span>
                        </div>
                        <%-- empty column to keep layout aligned --%>
                        <div class="form-group"></div>

                        <div class="form-group">
                            <label>New Password</label>
                            <input type="password" id="newPass"
                                   placeholder="Min 6 characters">
                            <span class="error-msg" id="newPassError">Min 6 characters required.</span>
                        </div>

                        <div class="form-group">
                            <label>Confirm New Password</label>
                            <input type="password" id="confirmPass"
                                   placeholder="Re-enter new password">
                            <span class="error-msg" id="confPassError">Passwords do not match.</span>
                        </div>
                    </div>
                </form>
            </div>
        </div>

    </div><%-- end page-wrapper --%>

    <%-- ── FOOTER ── --%>
    <div class="profile-footer">
        © 2026 The Blog Hub &nbsp;•&nbsp;
        <a href="${pageContext.request.contextPath}/viewer/home">Home</a> &nbsp;•&nbsp;
        <a href="${pageContext.request.contextPath}/viewer/blogs">Explore</a> &nbsp;•&nbsp;
        <a href="${pageContext.request.contextPath}/viewer/contact">Contact</a>
    </div>

    <script>
    // ── Helper: show/hide redline validation ──────────────────────
    function toggleError(input, errorId, show, message) {
        const el = document.getElementById(errorId);
        if (show) {
            input.classList.add('invalid');
            if (message) el.innerText = message;
            el.style.display = 'block';
        } else {
            input.classList.remove('invalid');
            el.style.display = 'none';
        }
    }

    // ── 1. Photo preview ─────────────────────────────────────────
    // When user selects a file, show it instantly on the avatar
    // The file input is inside the form so it submits automatically
    function previewImage(input) {
        if (input.files && input.files[0]) {
            if (input.files[0].size > 2 * 1024 * 1024) {
                Swal.fire('Too large', 'Maximum photo size is 2MB', 'error');
                input.value = ''; // clear selection
                return;
            }
            const reader = new FileReader();
            reader.onload = function(e) {
                document.getElementById('profilePreview').src = e.target.result;
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    // ── 2. Profile form submit ────────────────────────────────────
    document.getElementById('profileForm').onsubmit = function(e) {
        e.preventDefault();
        let isValid = true;

        const name  = document.getElementById('fullName');
        const bio   = document.getElementById('bio');
        const insta = document.getElementById('instagram');
        const web   = document.getElementById('website');

        if (!/^[a-zA-Z\s]{3,30}$/.test(name.value.trim())) {
            toggleError(name, 'nameError', true); isValid = false;
        } else toggleError(name, 'nameError', false);

        if (bio.value.length > 0 && bio.value.length < 10) {
            toggleError(bio, 'bioError', true); isValid = false;
        } else toggleError(bio, 'bioError', false);

        if (insta.value !== '' && !insta.value.startsWith('@')) {
            toggleError(insta, 'instaError', true); isValid = false;
        } else toggleError(insta, 'instaError', false);

        if (web.value !== '' && !web.value.startsWith('http')) {
            toggleError(web, 'webError', true); isValid = false;
        } else toggleError(web, 'webError', false);

        if (!isValid) return;

        fetch(this.action, { method: 'POST', body: new FormData(this) })
        .then(r => r.text())
        .then(data => {
            if(data === "success") {
                document.getElementById('successAlert').style.display = 'flex';
                window.scrollTo({ top: 0, behavior: 'smooth' });
                setTimeout(() => {
                    document.getElementById('successAlert').style.display = 'none';
                    // Reload page after 4 seconds so navbar icon updates with new photo
                    location.reload();
                }, 4000);
            }
        });
    };

    // ── 3. Password change ────────────────────────────────────────
    function changePassword() {
        const curr  = document.getElementById('currentPass');
        const nPass = document.getElementById('newPass');
        const cPass = document.getElementById('confirmPass');
        let isValid = true;

        if (!curr.value) { toggleError(curr, 'currPassError', true); isValid = false; }
        else toggleError(curr, 'currPassError', false);

        if (nPass.value.length < 6) { toggleError(nPass, 'newPassError', true); isValid = false; }
        else toggleError(nPass, 'newPassError', false);

        if (cPass.value !== nPass.value) { toggleError(cPass, 'confPassError', true); isValid = false; }
        else toggleError(cPass, 'confPassError', false);

        if (!isValid) return;

        const params = new URLSearchParams();
        params.append('oldPassword', curr.value);
        params.append('newPassword', nPass.value);

        fetch('${pageContext.request.contextPath}/viewer/change-password', {
            method: 'POST', body: params
        })
        .then(r => r.text())
        .then(data => {
            if (data === 'success') {
                Swal.fire('Done!', 'Password updated successfully.', 'success');
                document.getElementById('passwordForm').reset();
            } else {
                toggleError(curr, 'currPassError', true, 'Incorrect current password.');
            }
        });
    }
    </script>
</body>
</html>
