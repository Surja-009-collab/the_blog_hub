<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html>
<head>
    <title>Profile Settings - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    
    <style>
        /* Base Design */
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins', sans-serif; }
        body { display:flex; height:100vh; background:#f1f5f9; color: #1e293b; }
        .main { flex:1; padding:40px; overflow-y:auto; }
        .header { margin-bottom:30px; }
        .header h1 { font-size:28px; color:#0f172a; font-weight: 700; }

        .profile-container { display:grid; grid-template-columns:320px 1fr; gap:30px; max-width: 1200px; }
        .card { background:#ffffff; padding:30px; border-radius:20px; border:1px solid #e2e8f0; box-shadow:0 4px 20px rgba(0,0,0,0.04); }
        
        /* Avatar & Buttons */
        .avatar { width:140px; height:140px; border-radius:50%; margin:0 auto 20px; overflow:hidden; border:4px solid #3b82f6; }
        .avatar img { width:100%; height:100%; object-fit:cover; }
        .btn { padding:10px 22px; border-radius:10px; border:none; cursor:pointer; font-weight: 600; font-size: 14px; transition: 0.3s; }
        .btn-dark { background:#334155; color:white; }
        .btn-danger { background:#ef4444; color:white; }

        /* Form Layout */
        .form-grid { display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-top: 20px; }
        .form-group { display:flex; flex-direction:column; margin-bottom: 5px; min-height: 85px; }
        .form-group label { margin-bottom:8px; font-weight:600; font-size: 13px; color: #475569; }
        
        input, textarea { 
            padding:12px; border-radius:10px; border:1px solid #e2e8f0; 
            font-size:14px; outline: none; background: #f8fafc; transition: 0.2s;
        }

        /* 🔥 REDLINE VALIDATION STYLES */
        input.invalid, textarea.invalid { border: 1.5px solid #ef4444 !important; background: #fef2f2; }
        .error-msg { color: #ef4444; font-size: 11px; margin-top: 5px; font-weight: 500; display: none; }
        
        .readonly-field { background: #f1f5f9; color: #94a3b8; cursor: not-allowed; }
        .alert-success { background: #dcfce7; color: #15803d; padding: 12px; border-radius: 12px; display: none; align-items: center; gap: 10px; margin-bottom: 20px; }
    </style>
</head>

<body>
    <jsp:include page="slidebar.jsp" />

    <div class="main">
        <div class="header">
            <h1>Your Profile</h1>
            <p>Welcome back, <strong>${sessionScope.user.fullName}</strong>!</p>
            <div id="successAlert" class="alert-success"><strong>✓ Success!</strong> Profile updated.</div>
        </div>

        <div class="profile-container">
            <div class="card" style="text-align:center;">
                <div class="avatar" style="width:140px; height:140px; border-radius:50%; border:3px solid #3b82f6; overflow:hidden; margin: 0 auto;">
    <c:choose>
        <c:when test="${not empty sessionScope.user.profilePhoto}">
            <img src="${pageContext.request.contextPath}/${sessionScope.user.profilePhoto}" id="profilePreview" style="width:100%; height:100%; object-fit:cover;">
        </c:when>
        <c:otherwise>
            <%-- Default image agar photo nahi hai --%>
            <img src="${pageContext.request.contextPath}/assets/images/default-user.png" id="profilePreview" style="width:100%; height:100%; object-fit:cover;">
        </c:otherwise>
    </c:choose>
</div>
                <h2>${sessionScope.user.fullName}</h2>
                <p style="color:#64748b; font-size: 13px; margin-bottom:20px;">${sessionScope.userEmail}</p>
                <label for="photoInput" class="btn btn-dark" style="cursor:pointer;">Change Photo</label>
                
            </div>

            <div>
                <div class="card">
                    <form id="profileForm" action="${pageContext.request.contextPath}/author/update-profile" method="POST" enctype="multipart/form-data">
                    <input type="file" id="photoInput" name="profilePhoto" style="display: none;" onchange="previewImage(this)">
                        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
                            <h2>Personal Information</h2>
                            <button type="submit" class="btn btn-dark">Save Changes</button>
                        </div>

                        <div class="form-grid">
                            <div class="form-group">
    <label>Full Name</label>
    <%-- 🔥 Direct session object se name uthao --%>
    <input type="text" id="fullName" name="fullName" 
           value="${sessionScope.user.fullName}" 
           placeholder="Loading name from DB...">
    <span class="error-msg" id="nameError">Name must be 3-30 letters.</span>
</div>
                            <div class="form-group">
                                <label>Email (Account ID)</label>
                                <input type="email" value="${sessionScope.userEmail}" class="readonly-field" disabled>
                            </div>
                            <div class="form-group" style="grid-column: 1/3;">
                                <label>Bio</label>
                                <textarea id="bio" name="bio" rows="3">${sessionScope.user.bio}</textarea>
                                <span class="error-msg" id="bioError">Bio is too short (min 10 chars).</span>
                            </div>
                            <div class="form-group">
                                <label>Instagram Username</label>
                                <input type="text" id="instagram" name="instagram" value="${sessionScope.user.instagram}" placeholder="@username">
                                <span class="error-msg" id="instaError">Enter a valid username (start with @).</span>
                            </div>
                            <div class="form-group">
                                <label>Website/Portfolio</label>
                                <input type="text" id="website" name="website" value="${sessionScope.user.website}" placeholder="https://">
                                <span class="error-msg" id="webError">Enter a valid URL (e.g. https://link.com).</span>
                            </div>
                        </div>
                    </form>
                </div>

                <div class="card" style="margin-top: 30px;">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
                        <h2>Security Settings</h2>
                        <button type="button" class="btn btn-danger" onclick="changePassword()">Update Password</button>
                    </div>
                    <form id="passwordForm">
                        <div class="form-grid">
                            <div class="form-group">
                                <label>Current Password</label>
                                <input type="password" id="currentPass">
                                <span class="error-msg" id="currPassError">Required field.</span>
                            </div>
                            <div class="form-group"></div>
                            <div class="form-group">
                                <label>New Password</label>
                                <input type="password" id="newPass">
                                <span class="error-msg" id="newPassError">Min 6 characters required.</span>
                            </div>
                            <div class="form-group">
                                <label>Confirm New Password</label>
                                <input type="password" id="confirmPass">
                                <span class="error-msg" id="confPassError">Passwords do not match.</span>
                            </div>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script>
    // Helper to show/hide redline
    function toggleError(input, errorId, show, message) {
        const errorEl = document.getElementById(errorId);
        if (show) {
            input.classList.add('invalid');
            if(message) errorEl.innerText = message;
            errorEl.style.display = 'block';
        } else {
            input.classList.remove('invalid');
            errorEl.style.display = 'none';
        }
    }

    // 1. Image Preview
    function previewImage(input) {
        if (input.files && input.files[0]) {
            if (input.files[0].size > 2*1024*1024) { Swal.fire('Error', 'Max 2MB!', 'error'); return; }
            var reader = new FileReader();
            reader.onload = function(e) { document.getElementById('profilePreview').src = e.target.result; }
            reader.readAsDataURL(input.files[0]);
        }
    }

    // 2. Profile Submit with Redline
    document.getElementById('profileForm').onsubmit = function(e) {
        e.preventDefault();
        let isValid = true;

        const name = document.getElementById('fullName');
        const bio = document.getElementById('bio');
        const insta = document.getElementById('instagram');
        const web = document.getElementById('website');

        if (!/^[a-zA-Z\s]{3,30}$/.test(name.value)) { toggleError(name, 'nameError', true); isValid = false; }
        else toggleError(name, 'nameError', false);

        if (bio.value.length > 0 && bio.value.length < 10) { toggleError(bio, 'bioError', true); isValid = false; }
        else toggleError(bio, 'bioError', false);

        if (insta.value !== "" && !insta.value.startsWith("@")) { toggleError(insta, 'instaError', true); isValid = false; }
        else toggleError(insta, 'instaError', false);

        if (web.value !== "" && !web.value.startsWith("http")) { toggleError(web, 'webError', true); isValid = false; }
        else toggleError(web, 'webError', false);

        if (!isValid) return;

        fetch(this.action, { method: 'POST', body: new FormData(this) })
     // FIND THIS in both profile pages:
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

    // 3. Password Submit with Redline
    function changePassword() {
        const curr = document.getElementById('currentPass');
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

        fetch('${pageContext.request.contextPath}/author/change-password', { method: 'POST', body: params })
        .then(res => res.text()).then(data => {
            if(data === "success") {
                Swal.fire('Updated!', 'Security settings saved.', 'success');
                document.getElementById('passwordForm').reset();
            } else {
                toggleError(curr, 'currPassError', true, 'Incorrect current password.');
            }
        });
    }
    </script>
</body>
</html>