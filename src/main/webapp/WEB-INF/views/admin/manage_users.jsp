<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String username = (String) session.getAttribute("username");
    if(username == null){ username = "Admin"; }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Manage Users - Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&family=Merriweather:wght@700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>

    <style>
        /* ── BASE ── */
        *{ margin:0; padding:0; box-sizing:border-box; font-family:'Poppins', sans-serif; }
        body{ display:flex; min-height:100vh; background:#f1f5f9; }

        .main{ flex:1; padding:40px; overflow-y:auto; }

        /* ── HEADER ── */
        .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:24px; flex-wrap:wrap; gap:12px; }
        .header h1{ font-size:30px; color:#0f172a; }
        .header p{ color:#64748b; margin-top:5px; }

        /* ── TOOLBAR (filter + button) ── */
        .toolbar { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; flex-wrap:wrap; gap:12px; }

        .filter-tabs { display:flex; gap:8px; flex-wrap:wrap; }
        .filter-tab {
            padding:8px 18px; border-radius:20px; font-size:13px; font-weight:600;
            border:1.5px solid #e2e8f0; background:#fff; color:#64748b; cursor:pointer; transition:0.2s;
        }
        .filter-tab.active, .filter-tab:hover { background:#334155; color:#fff; border-color:#334155; }

        .add-user-btn {
            background:#334155; color:white; padding:12px 22px;
            border-radius:12px; font-weight:600; border:none; cursor:pointer; transition:0.3s; white-space:nowrap;
        }
        .add-user-btn:hover { background:#1e293b; transform:translateY(-2px); }

        /* ── TABLE CARD ── */
        .table-card{ background:#ffffff; border-radius:18px; border:1px solid #e2e8f0; box-shadow:0 6px 20px rgba(0,0,0,0.05); overflow:hidden; }
        .table-wrapper { overflow-x:auto; }
        table{ width:100%; border-collapse:collapse; min-width:700px; }
        thead{ background:#f8fafc; }
        th, td{ padding:16px 18px; text-align:left; font-size:14px; }
        th{ color:#475569; font-weight:600; }
        tbody tr{ border-top:1px solid #e2e8f0; transition:background 0.15s; }
        tbody tr:hover { background:#f8fafc; }

        /* ── BADGES ── */
        .badge{ padding:5px 13px; border-radius:20px; font-size:12px; font-weight:600; display:inline-block; }
        .badge-author { background:#dbeafe; color:#1e40af; }
        .badge-viewer { background:#fef9c3; color:#854d0e; }
        .badge-admin  { background:#f3e8ff; color:#6b21a8; }
        .badge-active   { background:#dcfce7; color:#15803d; }
        .badge-suspended{ background:#fee2e2; color:#b91c1c; }

        /* ── CONTENT COUNT ── */
        .content-count { font-size:13px; color:#475569; font-weight:500; }
        .content-count span { font-weight:700; color:#0f172a; }

        /* ── ACTION BUTTONS ── */
        .actions{ display:flex; gap:8px; align-items:center; }
        .action-btn{
            width:34px; height:34px; display:flex; align-items:center; justify-content:center;
            border-radius:9px; background:#ffffff; border:1px solid #e2e8f0; cursor:pointer; transition:0.2s;
        }
        .action-btn:hover { border-color:#94a3b8; background:#f8fafc; }
        .action-btn img{ width:16px; height:16px; opacity:0.75; }

        /* ── TOGGLE STATUS BTN ── */
        .toggle-btn {
            padding:5px 12px; border-radius:20px; font-size:11px; font-weight:700;
            border:none; cursor:pointer; transition:0.2s;
        }
        .toggle-btn.suspend { background:#fee2e2; color:#b91c1c; }
        .toggle-btn.suspend:hover { background:#fca5a5; }
        .toggle-btn.activate { background:#dcfce7; color:#15803d; }
        .toggle-btn.activate:hover { background:#86efac; }

        /* ── MODAL ── */
        .modal { display:none; position:fixed; z-index:1000; left:0; top:0; width:100%; height:100%; background:rgba(0,0,0,0.5); align-items:center; justify-content:center; backdrop-filter:blur(4px); }
        .modal.open { display:flex; }
        .modal-content { background:white; padding:35px; border-radius:20px; width:460px; max-width:95vw; box-shadow:0 10px 30px rgba(0,0,0,0.2); max-height:90vh; overflow-y:auto; }
        .modal-title { font-size:20px; font-weight:700; color:#0f172a; margin-bottom:22px; }
        .form-group { margin-bottom:16px; }
        .form-group label { display:block; font-weight:600; font-size:13px; margin-bottom:6px; color:#475569; }
        .form-group input, .form-group select {
            width:100%; padding:11px 14px; border:1.5px solid #e2e8f0;
            border-radius:10px; outline:none; transition:0.3s; font-size:14px;
        }
        .form-group input:focus, .form-group select:focus { border-color:#334155; }
        .form-row { display:grid; grid-template-columns:1fr 1fr; gap:12px; }

        /* ── VALIDATION ── */
        @keyframes shake {
            0%,100%{transform:translateX(0)} 25%{transform:translateX(-5px)} 75%{transform:translateX(5px)}
        }
        .input-error { border-color:#ef4444 !important; background:#fff8f8; animation:shake 0.3s ease-in-out; }
        .error-hint { color:#ef4444; font-size:11px; margin-top:4px; display:none; font-weight:500; }
        .error-hint.visible { display:block; }

        /* ── EMPTY STATE ── */
        .empty-state { text-align:center; padding:50px 20px; color:#94a3b8; }
        .empty-state svg { width:48px; height:48px; margin-bottom:12px; opacity:0.4; }

        /* ── RESPONSIVE ── */
        @media (max-width: 768px) {
            .main { padding:20px 16px; }
            .header h1 { font-size:22px; }
            .form-row { grid-template-columns:1fr; }
            .modal-content { padding:24px 18px; }
        }
        @media (max-width: 480px) {
            .toolbar { flex-direction:column; align-items:flex-start; }
            .add-user-btn { width:100%; text-align:center; }
        }
    </style>
</head>

<body>
    <jsp:include page="sidebar.jsp" />

    <div class="main">
        <div class="header">
            <div>
                <h1>Manage Users</h1>
                <p>Manage all users on the platform</p>
            </div>
        </div>

        <!-- Toolbar: Filters + Add Button -->
        <div class="toolbar">
            <div class="filter-tabs">
                <button class="filter-tab active" data-filter="all">All Users</button>
                <button class="filter-tab" data-filter="author">Authors</button>
                <button class="filter-tab" data-filter="viewer">Viewers</button>
            </div>
            <button class="add-user-btn" onclick="openAddModal()">+ Add New User</button>
        </div>

        <div class="table-card">
            <div class="table-wrapper">
                <table id="usersTable">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Role</th>
                            <th>Content</th>
                            <th>Join Date</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="userTableBody">
                        <c:choose>
                            <c:when test="${empty userList}">
                                <tr>
                                    <td colspan="8">
                                        <div class="empty-state">
                                            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z"/></svg>
                                            <p>No users found.</p>
                                        </div>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="u" items="${userList}" varStatus="loop">
                                    <tr data-role="${u.role}" data-id="${u.id}">
                                        <td style="color:#94a3b8; font-size:13px;">${loop.index + 1}</td>
                                        <td style="font-weight:600; color:#0f172a;">${u.fullName}</td>
                                        <td style="color:#475569;">${u.email}</td>
                                        <td>
                                            <span class="badge
                                                <c:choose>
                                                    <c:when test="${u.role == 'admin'}">badge-admin</c:when>
                                                    <c:when test="${u.role == 'author'}">badge-author</c:when>
                                                    <c:otherwise>badge-viewer</c:otherwise>
                                                </c:choose>
                                            ">${u.role}</span>
                                        </td>
                                        <td class="content-count">
                                            <c:choose>
                                                <c:when test="${u.role == 'author' || u.role == 'admin'}">
                                                    <span>${u.contentCount != null ? u.contentCount : 0}</span> posts
                                                </c:when>
                                                <c:otherwise>
                                                    <span style="color:#94a3b8;">—</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="color:#475569; font-size:13px;">
                                            <c:choose>
                                                <c:when test="${u.createdAt != null}">${u.createdAtFormatted}</c:when>
                                                <c:otherwise>—</c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <span class="badge ${u.isActive == 1 ? 'badge-active' : 'badge-suspended'}">
                                                ${u.isActive == 1 ? 'Active' : 'Suspended'}
                                            </span>
                                        </td>
                                        <td class="actions">
                                            <!-- Edit -->
                                            <button class="action-btn" title="Edit"
                                                onclick="openEditModal(${u.id}, '${u.fullName}', '${u.email}', '${u.role}')">
                                                <img src="${pageContext.request.contextPath}/assets/images/admin/edit.png" alt="edit">
                                            </button>
                                            <!-- Toggle Status -->
                                            <c:choose>
                                                <c:when test="${u.isActive == 1}">
                                                    <button class="toggle-btn suspend" onclick="toggleStatus(${u.id}, 0, this)" title="Suspend User">Suspend</button>
                                                </c:when>
                                                <c:otherwise>
                                                    <button class="toggle-btn activate" onclick="toggleStatus(${u.id}, 1, this)" title="Activate User">Activate</button>
                                                </c:otherwise>
                                            </c:choose>
                                            <!-- Delete -->
                                            <button class="action-btn" title="Delete" onclick="deleteUser(${u.id})">
                                                <img src="${pageContext.request.contextPath}/assets/images/admin/delete.png" alt="delete">
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- ══════════════ ADD USER MODAL ══════════════ -->
    <div id="addModal" class="modal">
        <div class="modal-content">
            <h2 class="modal-title">Register New User</h2>
            <form id="addUserForm" novalidate>
                <div class="form-group">
                    <label>Full Name</label>
                    <input type="text" id="addFullName" name="fullName" placeholder="Enter full name" autocomplete="off">
                    <div id="addNameError" class="error-hint">Please enter a valid name (min 3 characters).</div>
                </div>
                <div class="form-group">
                    <label>Email Address</label>
                    <input type="email" id="addEmail" name="email" placeholder="example@mail.com" autocomplete="off">
                    <div id="addEmailError" class="error-hint">Enter a valid email address.</div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Role</label>
                        <select id="addRole" name="role">
                            <option value="author">Author</option>
                            <option value="viewer">Viewer</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Password</label>
                        <input type="password" id="addPass" name="password" placeholder="Min 6 characters">
                        <div id="addPassError" class="error-hint">Password must be at least 6 characters.</div>
                    </div>
                </div>
                <div style="display:flex; gap:10px; margin-top:22px;">
                    <button type="button" class="add-user-btn"
                        style="flex:1; background:#f1f5f9; color:#475569;" onclick="closeModal('addModal')">Cancel</button>
                    <button type="submit" class="add-user-btn" style="flex:1;">Save User</button>
                </div>
            </form>
        </div>
    </div>

    <!-- ══════════════ EDIT USER MODAL ══════════════ -->
    <div id="editModal" class="modal">
        <div class="modal-content">
            <h2 class="modal-title">Edit User</h2>
            <form id="editUserForm" novalidate>
                <input type="hidden" id="editUserId" name="id">
                <div class="form-group">
                    <label>Full Name</label>
                    <input type="text" id="editFullName" name="fullName" placeholder="Enter full name">
                    <div id="editNameError" class="error-hint">Please enter a valid name (min 3 characters).</div>
                </div>
                <div class="form-group">
                    <label>Email Address</label>
                    <input type="email" id="editEmail" name="email" placeholder="example@mail.com">
                    <div id="editEmailError" class="error-hint">Enter a valid email address.</div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Role</label>
                        <select id="editRole" name="role">
                            <option value="author">Author</option>
                            <option value="viewer">Viewer</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>New Password <span style="color:#94a3b8; font-weight:400;">(optional)</span></label>
                        <input type="password" id="editPass" name="password" placeholder="Leave blank to keep">
                        <div id="editPassError" class="error-hint">If entered, must be at least 6 characters.</div>
                    </div>
                </div>
                <div style="display:flex; gap:10px; margin-top:22px;">
                    <button type="button" class="add-user-btn"
                        style="flex:1; background:#f1f5f9; color:#475569;" onclick="closeModal('editModal')">Cancel</button>
                    <button type="submit" class="add-user-btn" style="flex:1;">Update User</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        const ctx = '${pageContext.request.contextPath}';

        // ─── MODAL HELPERS ───────────────────────────────────────────────
        function openAddModal() {
            $('#addUserForm')[0].reset();
            clearErrors('add');
            $('#addModal').addClass('open');
        }

        function openEditModal(id, name, email, role) {
            $('#editUserId').val(id);
            $('#editFullName').val(name);
            $('#editEmail').val(email);
            $('#editRole').val(role === 'admin' ? 'author' : role); // admin can't be set from here
            $('#editPass').val('');
            clearErrors('edit');
            $('#editModal').addClass('open');
        }

        function closeModal(id) {
            $('#' + id).removeClass('open');
        }

        // Close modal on backdrop click
        $('.modal').on('click', function(e) {
            if ($(e.target).hasClass('modal')) closeModal(this.id);
        });

        // ─── VALIDATION HELPERS ──────────────────────────────────────────
        function showErr(inputId, errorId) {
            $('#' + inputId).addClass('input-error');
            $('#' + errorId).addClass('visible');
        }
        function hideErr(inputId, errorId) {
            $('#' + inputId).removeClass('input-error');
            $('#' + errorId).removeClass('visible');
        }
        function clearErrors(prefix) {
            hideErr(prefix+'FullName', prefix+'NameError');
            hideErr(prefix+'Email',    prefix+'EmailError');
            hideErr(prefix+'Pass',     prefix+'PassError');
        }

        // Live validation
        $('#addFullName').on('input', function() { if(this.value.length >= 3) hideErr('addFullName','addNameError'); });
        $('#addEmail').on('input', function()    { if(/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(this.value)) hideErr('addEmail','addEmailError'); });
        $('#addPass').on('input', function()     { if(this.value.length >= 6) hideErr('addPass','addPassError'); });

        $('#editFullName').on('input', function() { if(this.value.length >= 3) hideErr('editFullName','editNameError'); });
        $('#editEmail').on('input', function()    { if(/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(this.value)) hideErr('editEmail','editEmailError'); });
        $('#editPass').on('input', function()     { if(this.value === '' || this.value.length >= 6) hideErr('editPass','editPassError'); });

        function validateEmail(v) { return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v); }

        // ─── ADD USER ────────────────────────────────────────────────────
        $('#addUserForm').on('submit', function(e) {
            e.preventDefault();
            const name  = $.trim($('#addFullName').val());
            const email = $.trim($('#addEmail').val());
            const pass  = $('#addPass').val();
            const role  = $('#addRole').val();
            let ok = true;

            if (name.length < 3)      { showErr('addFullName','addNameError');  ok = false; }
            if (!validateEmail(email)) { showErr('addEmail','addEmailError');    ok = false; }
            if (pass.length < 6)       { showErr('addPass','addPassError');      ok = false; }
            if (!ok) return;

            Swal.fire({ title:'Registering...', didOpen:()=>Swal.showLoading() });

            $.ajax({
                url: ctx + '/admin/add-user',
                method: 'POST',
                data: { fullName:name, email:email, password:pass, role:role },
                success: function(res) {
                    if (res === 'success') {
                        Swal.fire('Success!', 'User registered successfully.', 'success').then(()=>location.reload());
                    } else if (res === 'duplicate') {
                        Swal.fire('Error', 'This email is already registered.', 'error');
                    } else {
                        Swal.fire('Error', 'Failed to register user. Try again.', 'error');
                    }
                },
                error: () => Swal.fire('Error', 'Server error. Try again.', 'error')
            });
        });

        // ─── EDIT USER ───────────────────────────────────────────────────
        $('#editUserForm').on('submit', function(e) {
            e.preventDefault();
            const id    = $('#editUserId').val();
            const name  = $.trim($('#editFullName').val());
            const email = $.trim($('#editEmail').val());
            const pass  = $('#editPass').val();
            const role  = $('#editRole').val();
            let ok = true;

            if (name.length < 3)             { showErr('editFullName','editNameError');  ok = false; }
            if (!validateEmail(email))        { showErr('editEmail','editEmailError');    ok = false; }
            if (pass !== '' && pass.length < 6) { showErr('editPass','editPassError');   ok = false; }
            if (!ok) return;

            Swal.fire({ title:'Updating...', didOpen:()=>Swal.showLoading() });

            $.ajax({
                url: ctx + '/admin/edit-user',
                method: 'POST',
                data: { id:id, fullName:name, email:email, password:pass, role:role },
                success: function(res) {
                    if (res === 'success') {
                        Swal.fire('Updated!', 'User updated successfully.', 'success').then(()=>location.reload());
                    } else if (res === 'duplicate') {
                        Swal.fire('Error', 'This email is already taken.', 'error');
                    } else {
                        Swal.fire('Error', 'Failed to update user.', 'error');
                    }
                },
                error: () => Swal.fire('Error', 'Server error. Try again.', 'error')
            });
        });

        // ─── DELETE USER ─────────────────────────────────────────────────
        function deleteUser(id) {
            Swal.fire({
                title: 'Delete User?',
                text: 'This action cannot be undone.',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#ef4444',
                confirmButtonText: 'Yes, Delete',
                cancelButtonText: 'Cancel'
            }).then(result => {
                if (!result.isConfirmed) return;
                Swal.fire({ title:'Deleting...', didOpen:()=>Swal.showLoading() });
                $.ajax({
                    url: ctx + '/admin/delete-user',
                    method: 'POST',
                    data: { id:id },
                    success: function(res) {
                        if (res === 'success') {
                            Swal.fire('Deleted!', 'User removed.', 'success').then(()=>location.reload());
                        } else {
                            Swal.fire('Error', 'Could not delete user.', 'error');
                        }
                    },
                    error: () => Swal.fire('Error', 'Server error.', 'error')
                });
            });
        }

        // ─── TOGGLE STATUS ───────────────────────────────────────────────
        function toggleStatus(id, newStatus, btn) {
            const action = newStatus === 0 ? 'suspend' : 'activate';
            Swal.fire({
                title: (newStatus === 0 ? 'Suspend User?' : 'Activate User?'),
                text: newStatus === 0 ? 'The user will lose access to the platform.' : 'The user will regain access.',
                icon: 'question',
                showCancelButton: true,
                confirmButtonColor: newStatus === 0 ? '#ef4444' : '#22c55e',
                confirmButtonText: newStatus === 0 ? 'Yes, Suspend' : 'Yes, Activate'
            }).then(result => {
                if (!result.isConfirmed) return;
                $.ajax({
                    url: ctx + '/admin/toggle-user-status',
                    method: 'POST',
                    data: { id:id, isActive:newStatus },
                    success: function(res) {
                        if (res === 'success') {
                            const row = $(btn).closest('tr');
                            const badge = row.find('.badge.badge-active, .badge.badge-suspended');
                            if (newStatus === 0) {
                                badge.removeClass('badge-active').addClass('badge-suspended').text('Suspended');
                                $(btn).removeClass('suspend').addClass('activate').text('Activate')
                                     .attr('onclick', 'toggleStatus('+id+', 1, this)');
                            } else {
                                badge.removeClass('badge-suspended').addClass('badge-active').text('Active');
                                $(btn).removeClass('activate').addClass('suspend').text('Suspend')
                                     .attr('onclick', 'toggleStatus('+id+', 0, this)');
                            }
                            Swal.fire('Done!', 'User status updated.', 'success');
                        } else {
                            Swal.fire('Error', 'Could not update status.', 'error');
                        }
                    },
                    error: () => Swal.fire('Error', 'Server error.', 'error')
                });
            });
        }

        // ─── FILTER TABS ─────────────────────────────────────────────────
        $('.filter-tab').on('click', function() {
            $('.filter-tab').removeClass('active');
            $(this).addClass('active');
            const filter = $(this).data('filter');
            $('#userTableBody tr[data-role]').each(function() {
                if (filter === 'all' || $(this).data('role') === filter) {
                    $(this).show();
                } else {
                    $(this).hide();
                }
            });
        });
    </script>
</body>
</html>
