<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Profile - The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script src="https://cdn.jsdelivr.net/npm/jquery@3.7.1/dist/jquery.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/jquery-validation@1.20.0/dist/jquery.validate.min.js"></script>
    <style>
        *{ margin:0; padding:0; box-sizing:border-box; font-family:'Poppins', sans-serif; }
        body{ display:flex; min-height:100vh; background:#f1f5f9; }
        .main{ flex:1; padding:40px; overflow-y:auto; }

        .page-title h1{ font-size:28px; color:#0f172a; font-weight:700; }
        .page-title p{ color:#64748b; margin-bottom:28px; font-size:14px; }

        .profile-wrapper{ display:flex; gap:28px; flex-wrap:wrap; }

        /* ── Left card ── */
        .profile-left{
            width:280px; flex-shrink:0;
            background:white; border-radius:20px; padding:32px 24px;
            border:1px solid #e2e8f0; text-align:center;
            box-shadow:0 4px 16px rgba(0,0,0,0.04);
        }
        .avatar-wrap{ position:relative; display:inline-block; margin-bottom:16px; }
        .avatar-wrap img{
            width:120px; height:120px; border-radius:50%;
            border:4px solid #3b82f6; object-fit:cover;
        }
        .avatar-overlay{
            position:absolute; bottom:4px; right:4px;
            background:#334155; border-radius:50%; width:32px; height:32px;
            display:flex; align-items:center; justify-content:center;
            cursor:pointer; border:2px solid white;
        }
        .avatar-overlay svg{ width:15px; height:15px; fill:white; }
        .profile-left h2{ font-size:17px; font-weight:700; color:#0f172a; margin-bottom:4px; }
        .profile-left .role-tag{
            display:inline-block; padding:4px 14px; border-radius:20px;
            background:#f3e8ff; color:#6b21a8; font-size:11px; font-weight:700;
            margin-bottom:14px; text-transform:uppercase;
        }
        .profile-left p{ font-size:13px; color:#64748b; line-height:1.6; }
        .photo-hint{ font-size:11px; color:#94a3b8; margin-top:10px; }

        /* ── Right card ── */
        .profile-right{
            flex:1; min-width:280px;
            background:white; border-radius:20px; padding:32px;
            border:1px solid #e2e8f0;
            box-shadow:0 4px 16px rgba(0,0,0,0.04);
        }
        .card-header{
            display:flex; justify-content:space-between; align-items:center;
            margin-bottom:26px;
            padding-bottom:16px; border-bottom:1px solid #f1f5f9;
        }
        .card-header h2{ font-size:17px; font-weight:700; color:#0f172a; }
        .edit-btn{
            background:#f1f5f9; color:#334155;
            padding:9px 20px; border:1px solid #e2e8f0;
            border-radius:10px; cursor:pointer; font-weight:600;
            font-size:13px; transition:0.2s;
        }
        .edit-btn:hover{ background:#334155; color:white; }

        /* ── Form grid ── */
        .form-grid{ display:grid; grid-template-columns:1fr 1fr; gap:18px; }
        .form-group{ display:flex; flex-direction:column; gap:4px; }
        .form-group.full{ grid-column:1/-1; }

        /* Field labels — only the top <label> (not error labels) */
        .form-group > label:first-child{
            font-size:12px; font-weight:700; color:#64748b;
            text-transform:uppercase; letter-spacing:0.4px;
        }

        .form-group input,
        .form-group textarea{
            padding:11px 14px; border-radius:10px;
            border:1.5px solid #e2e8f0; background:#f8fafc;
            font-size:13px; font-family:'Poppins',sans-serif;
            outline:none; transition:border-color 0.2s, background 0.2s;
            color:#0f172a;
        }
        .form-group input:focus,
        .form-group textarea:focus{ border-color:#3b82f6; background:white; }
        .form-group input:disabled,
        .form-group textarea:disabled{ background:#f8fafc; color:#94a3b8; cursor:default; }
        .form-group textarea{ resize:none; min-height:90px; }

        /* ── Validation states ── */
        .form-group input.error,
        .form-group textarea.error{
            border-color:#ef4444 !important;
            background:#fff5f5 !important;
        }
        .form-group input.valid,
        .form-group textarea.valid{
            border-color:#22c55e !important;
            background:#f0fdf4 !important;
        }
        /* Error message label injected by jQuery Validation */
        label.error{
            display:block;
            color:#ef4444;
            font-size:11px;
            font-weight:600;
            text-transform:none;
            letter-spacing:0;
            margin-top:3px;
            padding-left:2px;
        }
        label.error::before{
            content:'⚠ ';
            font-size:10px;
        }

        /* ── Password strength ── */
        .pw-strength-wrap{ margin-top:5px; }
        .pw-strength-bar{
            height:4px; border-radius:4px;
            background:#e2e8f0; overflow:hidden;
        }
        .pw-strength-fill{
            height:100%; width:0%; border-radius:4px;
            transition:width 0.3s, background 0.3s;
        }
        .pw-strength-label{
            font-size:11px; font-weight:600; margin-top:3px; color:#94a3b8;
        }

        /* ── Char counter ── */
        .char-counter{
            font-size:11px; color:#94a3b8;
            text-align:right; margin-top:2px;
        }
        .char-counter.near{ color:#f59e0b; }
        .char-counter.over{ color:#ef4444; }

        /* ── Save row ── */
        .save-row{
            margin-top:24px; padding-top:20px;
            border-top:1px solid #f1f5f9;
            display:none; gap:12px;
        }
        .btn-save{
            background:#334155; color:white; padding:11px 28px;
            border-radius:10px; border:none; font-weight:700;
            font-size:14px; cursor:pointer; transition:0.2s;
        }
        .btn-save:hover{ background:#1e293b; }
        .btn-cancel{
            background:#f1f5f9; color:#475569; padding:11px 22px;
            border-radius:10px; border:1px solid #e2e8f0;
            font-weight:600; font-size:14px; cursor:pointer;
        }

        /* ── Password card ── */
        .password-card{
            margin-top:24px; background:white; border-radius:20px;
            padding:32px; border:1px solid #e2e8f0;
            box-shadow:0 4px 16px rgba(0,0,0,0.04);
        }
        .password-card h2{ font-size:17px; font-weight:700; color:#0f172a; margin-bottom:22px; }
        .pw-grid{ display:grid; grid-template-columns:1fr 1fr 1fr; gap:16px; }
        .btn-change-pw{
            margin-top:20px; background:#ef4444; color:white;
            padding:11px 26px; border-radius:10px; border:none;
            font-weight:700; font-size:13px; cursor:pointer; transition:0.2s;
        }
        .btn-change-pw:hover{ background:#dc2626; }

        @media(max-width:768px){
            .main{ padding:20px 16px; }
            .profile-wrapper{ flex-direction:column; }
            .profile-left{ width:100%; }
            .form-grid, .pw-grid{ grid-template-columns:1fr; }
        }
    </style>
</head>
<body>
    <jsp:include page="sidebar.jsp" />

    <div class="main">
        <div class="page-title">
            <h1>My Profile</h1>
            <p>Manage your admin account details and profile photo.</p>
        </div>

        <div class="profile-wrapper">

            <!-- LEFT: Avatar -->
            <div class="profile-left">
                <div class="avatar-wrap">
                    <img id="avatarPreview"
                         src="${not empty user.profilePhoto
                                ? pageContext.request.contextPath.concat('/').concat(user.profilePhoto)
                                : pageContext.request.contextPath.concat('/assets/images/admin/admin.jpg')}"
                         alt="Profile Photo"
                         onerror="this.src='${pageContext.request.contextPath}/assets/images/admin/admin.jpg'">
                    <div class="avatar-overlay" onclick="$('#photoInput').click()" title="Change photo">
                        <svg viewBox="0 0 24 24">
                            <path d="M3 17.25V21h3.75l11.06-11.06-3.75-3.75L3 17.25zm17.71-10.21a1 1 0 000-1.41l-2.34-2.34a1 1 0 00-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/>
                        </svg>
                    </div>
                </div>
                <h2>${not empty user.fullName ? user.fullName : 'Admin'}</h2>
                <span class="role-tag">Admin</span>
                <p>${not empty user.bio ? user.bio : 'No bio added yet.'}</p>
                <div class="photo-hint">JPG, PNG · Max 5MB</div>
            </div>

            <!-- RIGHT -->
            <div style="flex:1; min-width:280px;">

                <div class="profile-right">
                    <div class="card-header">
                        <h2>Personal Details</h2>
                        <button type="button" class="edit-btn" id="toggleEditBtn">✏️ Edit</button>
                    </div>

                    <!-- Hidden file input -->
                    <input type="file" id="photoInput" name="profilePhoto"
                           style="display:none;" accept="image/jpeg,image/png,image/webp"
                           onchange="handlePhotoSelect(this)">

                    <form id="profileForm" novalidate>
                        <div class="form-grid">

                            <div class="form-group">
                                <label for="f_fullName">Full Name</label>
                                <input type="text" id="f_fullName" name="fullName"
                                       value="${user.fullName}" disabled>
                            </div>

                            <div class="form-group">
                                <label>Email Address</label>
                                <input type="email" value="${user.email}" disabled>
                            </div>

                            <div class="form-group full">
                                <label for="f_bio">Bio</label>
                                <textarea id="f_bio" name="bio" disabled>${user.bio}</textarea>
                                <div class="char-counter" id="bioCounter">0 / 300</div>
                                <!-- jQuery Validation injects error label here automatically -->
                            </div>

                            <div class="form-group">
                                <label for="f_website">Website</label>
                                <input type="text" id="f_website" name="website"
                                       value="${user.website}" disabled>
                            </div>

                            <div class="form-group">
                                <label for="f_instagram">Instagram</label>
                                <input type="text" id="f_instagram" name="instagram"
                                       value="${user.instagram}" disabled>
                            </div>

                        </div>

                        <div class="save-row" id="saveRow">
                            <button type="button" class="btn-save" id="saveBtn">💾 Save Changes</button>
                            <button type="button" class="btn-cancel" onclick="cancelEdit()">Cancel</button>
                        </div>
                    </form>
                </div>

                <!-- Password card -->
                <div class="password-card">
                    <h2>🔒 Change Password</h2>
                    <form id="passwordForm" novalidate>
                        <div class="pw-grid">

                            <div class="form-group">
                                <label for="oldPass">Current Password</label>
                                <input type="password" id="oldPass" name="oldPassword"
                                       placeholder="••••••••">
                            </div>

                            <div class="form-group">
                                <label for="newPass">New Password</label>
                                <input type="password" id="newPass" name="newPassword"
                                       placeholder="Min 6 characters">
                                <div class="pw-strength-wrap">
                                    <div class="pw-strength-bar">
                                        <div class="pw-strength-fill" id="strengthFill"></div>
                                    </div>
                                    <div class="pw-strength-label" id="strengthLabel"></div>
                                </div>
                            </div>

                            <div class="form-group">
                                <label for="confirmPass">Confirm New Password</label>
                                <input type="password" id="confirmPass" name="confirmPassword"
                                       placeholder="Repeat new password">
                            </div>

                        </div>
                        <button type="submit" class="btn-change-pw">Update Password</button>
                    </form>
                </div>

            </div>
        </div>
    </div>

    <script>
    $(function () {

        const CTX = '${pageContext.request.contextPath}';
        let isEditing      = false;
        let pendingPhotoFile = null;
        let originalValues = {};
        const editableFields = ['f_fullName', 'f_bio', 'f_website', 'f_instagram'];
        const BIO_MAX = 300;

        // ── Custom rules ──────────────────────────────────────────
        $.validator.addMethod('validUrl', function (val) {
            if (!val) return true;
            return /^(https?:\/\/)?([\w-]+(\.[\w-]+)+)(\/[\w\-.~:/?#[\]@!$&'()*+,;=%]*)?$/.test(val);
        }, 'Please enter a valid URL (e.g. https://yoursite.com)');

        $.validator.addMethod('noSpaces', function (val) {
            return !/\s/.test(val);
        }, 'Instagram handle cannot contain spaces');

        // ── Edit mode ─────────────────────────────────────────────
        $('#toggleEditBtn').on('click', function () {
            if (!isEditing) enterEditMode(); else cancelEdit();
        });

        function enterEditMode() {
            isEditing = true;
            editableFields.forEach(id => $('#' + id).prop('disabled', false));
            $('#saveRow').css('display', 'flex');
            $('#toggleEditBtn').text('✕ Cancel');
            updateBioCounter();
            // Clear any leftover validation marks
            $('#profileForm').validate().resetForm();
            $('#profileForm input, #profileForm textarea').removeClass('error valid');
            // Snapshot values for change-detection
            originalValues = {
                fullName:  $('#f_fullName').val().trim(),
                bio:       $('#f_bio').val().trim(),
                website:   $('#f_website').val().trim(),
                instagram: $('#f_instagram').val().trim().replace(/^@/, '')
            };
        }

        window.cancelEdit = function () {
            isEditing = false;
            editableFields.forEach(id => $('#' + id).prop('disabled', true));
            $('#saveRow').css('display', 'none');
            $('#toggleEditBtn').text('✏️ Edit');
            pendingPhotoFile = null;
            originalValues  = {};
            $('#profileForm').validate().resetForm();
            $('#profileForm input, #profileForm textarea').removeClass('error valid');
        };

        // ── Bio counter ───────────────────────────────────────────
        function updateBioCounter() {
            const len = $('#f_bio').val().length;
            const $c  = $('#bioCounter');
            $c.text(len + ' / ' + BIO_MAX).removeClass('near over');
            if      (len >= BIO_MAX)          $c.addClass('over');
            else if (len >= BIO_MAX * 0.85)   $c.addClass('near');
        }
        $('#f_bio').on('input', updateBioCounter);
        updateBioCounter();

        // ── Password strength ─────────────────────────────────────
        $('#newPass').on('input', function () {
            const val = $(this).val();
            let score = 0;
            if (val.length >= 6)                              score++;
            if (val.length >= 10)                             score++;
            if (/[A-Z]/.test(val) && /[a-z]/.test(val))      score++;
            if (/\d/.test(val))                               score++;
            if (/[^A-Za-z0-9]/.test(val))                     score++;
            const lvls = [
                { pct:  0, color:'#e2e8f0', label:'' },
                { pct: 25, color:'#ef4444', label:'Weak' },
                { pct: 50, color:'#f59e0b', label:'Fair' },
                { pct: 75, color:'#3b82f6', label:'Good' },
                { pct:100, color:'#22c55e', label:'Strong' }
            ];
            const lvl = lvls[Math.min(score, 4)];
            $('#strengthFill').css({ width: lvl.pct + '%', background: lvl.color });
            $('#strengthLabel').text(lvl.label).css('color', lvl.color);
        });

        // ── Profile form validation ───────────────────────────────
        $('#profileForm').validate({
            ignore: ':disabled',
            errorElement: 'label',
            errorClass:   'error',
            validClass:   'valid',
            onkeyup:      false,
            onclick:      false,
            onfocusout:   false,
            highlight: function (el) {
                $(el).addClass('error').removeClass('valid');
            },
            unhighlight: function (el) {
                const $el = $(el);
                if ($el.val().trim() !== '') {
                    $el.removeClass('error').addClass('valid');
                } else {
                    $el.removeClass('error valid');
                }
            },
            errorPlacement: function (error, element) {
                // Place error label right after the input/textarea
                if (element.attr('name') === 'bio') {
                    error.insertAfter('#bioCounter');
                } else {
                    error.insertAfter(element);
                }
            },
            rules: {
                fullName:  { required: true, minlength: 2, maxlength: 60 },
                bio:       { maxlength: BIO_MAX },
                website:   { validUrl: true, maxlength: 200 },
                instagram: { noSpaces: true,  maxlength: 60 }
            },
            messages: {
                fullName: {
                    required:  'Full name is required.',
                    minlength: 'Must be at least 2 characters.',
                    maxlength: 'Cannot exceed 60 characters.'
                },
                bio:       { maxlength: 'Bio cannot exceed 300 characters.' },
                website:   { maxlength: 'URL is too long.' },
                instagram: { maxlength: 'Instagram handle is too long.' }
            },
            submitHandler: function () {
                doSaveProfile();
            }
        });

        // ── Save button: change-check first, then validate ────────
        $('#saveBtn').on('click', function () {
            const current = {
                fullName:  $('#f_fullName').val().trim(),
                bio:       $('#f_bio').val().trim(),
                website:   $('#f_website').val().trim(),
                instagram: $('#f_instagram').val().trim().replace(/^@/, '')
            };
            const fieldsChanged = Object.keys(current).some(k => current[k] !== originalValues[k]);
            const photoChanged  = !!pendingPhotoFile;

            if (!fieldsChanged && !photoChanged) {
                Swal.fire({
                    icon: 'info',
                    title: 'No Changes',
                    text: 'You have not made any changes to save.',
                    confirmButtonColor: '#334155'
                });
                return;   // bail before validation runs → no green/red flicker
            }
            $('#profileForm').submit();
        });

        // ── AJAX save profile ─────────────────────────────────────
        function doSaveProfile() {
            const fd = new FormData();
            fd.append('fullName',  $('#f_fullName').val().trim());
            fd.append('bio',       $('#f_bio').val().trim());
            fd.append('website',   $('#f_website').val().trim());
            fd.append('instagram', $('#f_instagram').val().trim().replace(/^@/, ''));
            if (pendingPhotoFile) fd.append('profilePhoto', pendingPhotoFile);

            Swal.fire({ title: 'Saving...', didOpen: () => Swal.showLoading() });

            fetch(CTX + '/admin/update-profile', { method: 'POST', body: fd })
                .then(r => r.text())
                .then(res => {
                    if (res === 'success' || res.includes('redirect')) {
                        Swal.fire({ icon:'success', title:'Profile Updated!', timer:2000, showConfirmButton:false });
                        cancelEdit();
                        pendingPhotoFile = null;
                    } else {
                        Swal.fire('Error', 'Update failed. Please try again.', 'error');
                    }
                })
                .catch(() => Swal.fire('Error', 'Network error. Please try again.', 'error'));
        }

        // ── Photo select & validate ───────────────────────────────
        window.handlePhotoSelect = function (input) {
            if (!input.files || !input.files[0]) return;
            const file    = input.files[0];
            const allowed = ['image/jpeg', 'image/png', 'image/webp'];
            if (!allowed.includes(file.type)) {
                Swal.fire('Invalid File', 'Only JPG, PNG, or WEBP images are allowed.', 'warning');
                input.value = ''; return;
            }
            if (file.size > 5 * 1024 * 1024) {
                Swal.fire('File Too Large', 'Photo must be under 5 MB.', 'warning');
                input.value = ''; return;
            }
            pendingPhotoFile = file;
            const reader = new FileReader();
            reader.onload = e => $('#avatarPreview').attr('src', e.target.result);
            reader.readAsDataURL(file);
            enterEditMode();
        };

        // ── Password form validation ──────────────────────────────
        $('#passwordForm').validate({
            errorElement: 'label',
            errorClass:   'error',
            validClass:   'valid',
            onkeyup:      false,
            onclick:      false,
            onfocusout:   false,
            highlight: function (el) {
                $(el).addClass('error').removeClass('valid');
            },
            unhighlight: function (el) {
                const $el = $(el);
                if ($el.val().trim() !== '') {
                    $el.removeClass('error').addClass('valid');
                } else {
                    $el.removeClass('error valid');
                }
            },
            errorPlacement: function (error, element) {
                // Place after the strength bar for newPassword, otherwise after the input
                if (element.attr('name') === 'newPassword') {
                    error.insertAfter('.pw-strength-wrap');
                } else {
                    error.insertAfter(element);
                }
            },
            rules: {
                oldPassword:     { required: true },
                newPassword:     { required: true, minlength: 6, maxlength: 100 },
                confirmPassword: { required: true, equalTo: '#newPass' }
            },
            messages: {
                oldPassword: { required: 'Please enter your current password.' },
                newPassword: {
                    required:  'New password is required.',
                    minlength: 'Password must be at least 6 characters.',
                    maxlength: 'Password is too long.'
                },
                confirmPassword: {
                    required: 'Please confirm your new password.',
                    equalTo:  'Passwords do not match.'
                }
            },
            submitHandler: function () {
                doChangePassword();
            }
        });

        // ── AJAX change password ──────────────────────────────────
        function doChangePassword() {
            Swal.fire({ title: 'Updating...', didOpen: () => Swal.showLoading() });

            fetch(CTX + '/author/change-password', {
                method:  'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body:    'oldPassword=' + encodeURIComponent($('#oldPass').val())
                       + '&newPassword=' + encodeURIComponent($('#newPass').val())
            })
            .then(r => r.text())
            .then(res => {
                if (res === 'success') {
                    Swal.fire({ icon:'success', title:'Password Changed!', timer:2000, showConfirmButton:false });
                    $('#passwordForm')[0].reset();
                    $('#passwordForm').validate().resetForm();
                    $('#passwordForm input').removeClass('error valid');
                    $('#strengthFill').css({ width:'0%' });
                    $('#strengthLabel').text('');
                } else {
                    Swal.fire('Error', 'Current password is incorrect.', 'error');
                }
            })
            .catch(() => Swal.fire('Error', 'Network error. Please try again.', 'error'));
        }

    }); // end document ready
    </script>
</body>
</html>