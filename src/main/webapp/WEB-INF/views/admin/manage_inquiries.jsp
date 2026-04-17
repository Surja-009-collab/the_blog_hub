<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%
    if (session.getAttribute("userEmail") == null || 
        !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/auth/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Inquiries — Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700&family=Lora:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        *,*::before,*::after{margin:0;padding:0;box-sizing:border-box;}
        body{display:flex;min-height:100vh;background:#f8fafc;color:#1e293b; font-family:'Sora',sans-serif;}
        .main{flex:1;padding:36px 40px 60px;overflow-y:auto;min-width:0;}

        .page-header{margin-bottom:28px;}
        .page-header h1{font-size:26px;font-weight:700;color:#0f172a;display:flex;align-items:center;gap:10px;}
        .page-header p{color:#64748b;margin-top:5px;font-size:14px;}

        /* Stats row */
        .stats-row{display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin-bottom:28px;}
        .stat-card{background:#fff;border:1px solid #e2e8f0;border-radius:14px;padding:20px 24px;display:flex;align-items:center;gap:16px;}
        .stat-icon{width:44px;height:44px;border-radius:12px;display:flex;align-items:center;justify-content:center;font-size:20px;flex-shrink:0;}
        .stat-icon.total{background:#eef2ff;color:#6366f1;}
        .stat-icon.new{background:#fef3c7;color:#d97706;}
        .stat-icon.replied{background:#dcfce7;color:#16a34a;}
        .stat-label{font-size:12px;color:#64748b;font-weight:600;}
        .stat-value{font-size:24px;font-weight:700;color:#0f172a;}

        /* Table card */
        .table-card{background:#fff;border:1px solid #e2e8f0;border-radius:18px;overflow:hidden;box-shadow:0 2px 10px rgba(0,0,0,0.04);}
        .table-header{padding:20px 24px;border-bottom:1px solid #f1f5f9;display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:12px;}
        .table-title{font-size:15px;font-weight:700;color:#0f172a;}
        .search-box{display:flex;align-items:center;gap:8px;background:#f8fafc;border:1.5px solid #e2e8f0;border-radius:10px;padding:8px 14px;min-width:220px;}
        .search-box input{border:none;background:transparent;outline:none;font-size:13px;color:#1e293b;width:100%;}
        .search-box i{color:#94a3b8;font-size:14px;}

        .table-wrapper{width:100%;overflow-x:auto;}
        table{width:100%;border-collapse:collapse;min-width:700px;}
        th{background:#f8fafc;padding:14px 18px;text-align:left;font-size:12px;font-weight:700;color:#475569;text-transform:uppercase;letter-spacing:0.5px;border-bottom:1px solid #f1f5f9;}
        td{padding:16px 18px;font-size:14px;color:#334155;border-bottom:1px solid #f8fafc;vertical-align:middle;}
        tbody tr:hover{background:#fafbfc;}
        tbody tr:last-child td{border-bottom:none;}

        /* Sender avatar */
        .sender-cell{display:flex;align-items:center;gap:10px;}
        .avatar{width:36px;height:36px;border-radius:50%;background:linear-gradient(135deg,#6366f1,#8b5cf6);display:flex;align-items:center;justify-content:center;color:white;font-weight:700;font-size:14px;flex-shrink:0;}
        .sender-name{font-weight:600;font-size:14px;color:#0f172a;}
        .sender-email{font-size:12px;color:#94a3b8;margin-top:2px;}

        .subject-text{font-weight:500;color:#1e293b;max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
        .date-text{font-size:13px;color:#64748b;white-space:nowrap;}

        /* Status badges */
        .badge{display:inline-flex;align-items:center;gap:5px;padding:5px 12px;border-radius:20px;font-size:12px;font-weight:700;white-space:nowrap;}
        .badge-new{background:#fef3c7;color:#b45309;}
        .badge-replied{background:#dcfce7;color:#15803d;}
        .badge-read{background:#f1f5f9;color:#475569;}

        /* Action buttons */
        .actions{display:flex;gap:8px;flex-wrap:nowrap;}
        .btn-view{background:#eef2ff;color:#4f46e5;border:none;padding:7px 14px;border-radius:8px;font-size:12px;font-weight:700;cursor:pointer;transition:0.2s;white-space:nowrap;}
        .btn-view:hover{background:#e0e7ff;}
        .btn-delete{background:#fee2e2;color:#dc2626;border:none;padding:7px 14px;border-radius:8px;font-size:12px;font-weight:700;cursor:pointer;transition:0.2s;white-space:nowrap;}
        .btn-delete:hover{background:#fecaca;}

        /* Empty state */
        .empty-state{padding:60px 20px;text-align:center;}
        .empty-state .empty-icon{font-size:48px;margin-bottom:16px;}
        .empty-state p{color:#94a3b8;font-size:15px;}

        /* MODAL OVERLAY */
        .modal-overlay{display:none;position:fixed;inset:0;background:rgba(15,23,42,0.5);z-index:1000;align-items:center;justify-content:center;padding:20px;backdrop-filter:blur(4px);}
        .modal-overlay.open{display:flex;}
        .modal-box{background:#fff;border-radius:20px;width:100%;max-width:560px;max-height:90vh;overflow-y:auto;box-shadow:0 20px 60px rgba(0,0,0,0.15);animation:slideUp 0.25s ease;}
        @keyframes slideUp{from{transform:translateY(20px);opacity:0;}to{transform:translateY(0);opacity:1;}}

        .modal-head{padding:24px 28px 0;display:flex;align-items:flex-start;justify-content:space-between;gap:12px;}
        .modal-head-left{display:flex;align-items:center;gap:12px;}
        .modal-avatar{width:48px;height:48px;border-radius:50%;background:linear-gradient(135deg,#6366f1,#8b5cf6);display:flex;align-items:center;justify-content:center;color:white;font-weight:700;font-size:18px;flex-shrink:0;}
        .modal-sender-name{font-weight:700;font-size:16px;color:#0f172a;}
        .modal-sender-email{font-size:13px;color:#94a3b8;}
        .modal-close{width:36px;height:36px;border-radius:10px;border:none;background:#f1f5f9;color:#64748b;cursor:pointer;display:flex;align-items:center;justify-content:center;font-size:18px;flex-shrink:0;transition:0.2s;}
        .modal-close:hover{background:#e2e8f0;}

        .modal-body{padding:20px 28px 28px;}
        .modal-subject{background:#f8fafc;border-radius:10px;padding:12px 16px;margin-bottom:16px;}
        .modal-subject-label{font-size:11px;font-weight:700;color:#94a3b8;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:4px;}
        .modal-subject-text{font-size:15px;font-weight:600;color:#1e293b;}

        .modal-msg-label{font-size:11px;font-weight:700;color:#94a3b8;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:8px;}
        .modal-msg-box{background:#f8fafc;border-radius:12px;padding:16px;font-size:14px;line-height:1.7;color:#334155;max-height:180px;overflow-y:auto;word-break:break-word;margin-bottom:20px;white-space:pre-wrap;}

        /* Existing reply display */
        .existing-reply{background:#f0fdf4;border:1px solid #bbf7d0;border-radius:12px;padding:14px 16px;margin-bottom:20px;}
        .existing-reply-label{font-size:11px;font-weight:700;color:#16a34a;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:6px;display:flex;align-items:center;gap:6px;}
        .existing-reply-text{font-size:14px;color:#15803d;line-height:1.6;word-break:break-word;white-space:pre-wrap;}

        .reply-label{font-size:13px;font-weight:700;color:#1e293b;margin-bottom:8px;display:flex;align-items:center;gap:6px;}
        .reply-textarea{width:100%;padding:13px 15px;border:1.5px solid #e2e8f0;border-radius:12px;font-size:14px;font-family:'Sora',sans-serif;outline:none;resize:vertical;min-height:110px;background:#f8fafc;color:#1e293b;transition:0.2s;}
        .reply-textarea:focus{border-color:#6366f1;background:#fff;box-shadow:0 0 0 3px rgba(99,102,241,0.08);}

        .email-note{display:flex;align-items:center;gap:6px;font-size:12px;color:#6366f1;background:#eef2ff;border-radius:8px;padding:8px 12px;margin-top:10px;font-weight:600;}
        .modal-actions{display:flex;gap:10px;margin-top:16px;}
        .btn-send-reply{flex:1;background:linear-gradient(135deg,#6366f1,#8b5cf6);color:#fff;border:none;padding:13px;border-radius:11px;font-weight:700;font-size:14px;cursor:pointer;transition:0.2s;font-family:'Sora',sans-serif;}
        .btn-send-reply:hover{opacity:0.9;}
        .btn-send-reply:disabled{opacity:0.6;cursor:not-allowed;}
        .btn-cancel-modal{background:#f1f5f9;color:#475569;border:none;padding:13px 20px;border-radius:11px;font-weight:700;font-size:14px;cursor:pointer;transition:0.2s;font-family:'Sora',sans-serif;}
        .btn-cancel-modal:hover{background:#e2e8f0;}

        @media(max-width:768px){
            .main{padding:20px 16px 50px;}
            .stats-row{grid-template-columns:1fr;}
            .table-header{flex-direction:column;align-items:flex-start;}
            .search-box{width:100%;}
            .modal-box{border-radius:16px;}
            .modal-head,.modal-body{padding-left:18px;padding-right:18px;}
        }
    </style>
</head>
<body>
<jsp:include page="sidebar.jsp"/>

<div class="main">
    <div class="page-header">
        <h1>✉️ Contact Inquiries</h1>
        <p>Manage and reply to all user inquiries. Replies are sent via email automatically.</p>
    </div>

    <!-- Stats -->
    <div class="stats-row">
        <div class="stat-card">
            <div class="stat-icon total"><i class="fa-solid fa-envelope"></i></div>
            <div>
                <div class="stat-label">Total Inquiries</div>
                <div class="stat-value">${inquiries.size()}</div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon new"><i class="fa-solid fa-circle-exclamation"></i></div>
            <div>
                <div class="stat-label">New / Unread</div>
                <div class="stat-value">
                    <c:set var="newCount" value="0"/>
                    <c:forEach var="i" items="${inquiries}">
                        <c:if test="${i.status == 'New'}"><c:set var="newCount" value="${newCount + 1}"/></c:if>
                    </c:forEach>
                    ${newCount}
                </div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon replied"><i class="fa-solid fa-reply"></i></div>
            <div>
                <div class="stat-label">Replied</div>
                <div class="stat-value">
                    <c:set var="repCount" value="0"/>
                    <c:forEach var="i" items="${inquiries}">
                        <c:if test="${i.status == 'Replied'}"><c:set var="repCount" value="${repCount + 1}"/></c:if>
                    </c:forEach>
                    ${repCount}
                </div>
            </div>
        </div>
    </div>

    <!-- Table -->
    <div class="table-card">
        <div class="table-header">
            <span class="table-title">All Inquiries</span>
            <div class="search-box">
                <i class="fa-solid fa-magnifying-glass"></i>
                <input type="text" id="searchInput" placeholder="Search by sender or subject..."
                       oninput="filterTable()">
            </div>
        </div>
        <div class="table-wrapper">
            <table id="inquiryTable">
                <thead>
                    <tr>
                        <th>Sender</th>
                        <th>Subject</th>
                        <th>Date</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty inquiries}">
                        <tr><td colspan="5">
                            <div class="empty-state">
                                <div class="empty-icon">📭</div>
                                <p>No inquiries yet.</p>
                            </div>
                        </td></tr>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="inq" items="${inquiries}">
                            <tr class="inquiry-row">
                                <td>
                                    <div class="sender-cell">
                                        <div class="avatar">${fn:substring(inq.name,0,1)}</div>
                                        <div>
                                            <div class="sender-name">${inq.name}</div>
                                            <div class="sender-email">${inq.email}</div>
                                        </div>
                                    </div>
                                </td>
                                <td><div class="subject-text" title="${inq.subject}">${inq.subject}</div></td>
                                <td><div class="date-text">${inq.createdAt}</div></td>
                                <td>
                                    <span class="badge ${inq.status == 'New' ? 'badge-new' : inq.status == 'Replied' ? 'badge-replied' : 'badge-read'}">
                                        ${inq.status == 'New' ? '🔔' : inq.status == 'Replied' ? '✅' : '👁'} ${inq.status}
                                    </span>
                                </td>
                                <td>
                                    <div class="actions">
                                        <button class="btn-view" onclick="openModal(
                                            '${inq.id}',
                                            '${fn:escapeXml(inq.name)}',
                                            '${fn:escapeXml(inq.email)}',
                                            '${fn:escapeXml(inq.subject)}',
                                            '${fn:escapeXml(inq.message)}',
                                            '${fn:escapeXml(inq.reply)}'
                                        )">
                                            <i class="fa-solid fa-eye"></i> View
                                        </button>
                                        <button class="btn-delete" onclick="deleteInquiry(${inq.id}, this)">
                                            <i class="fa-solid fa-trash"></i> Delete
                                        </button>
                                    </div>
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

<!-- MODAL -->
<div class="modal-overlay" id="modalOverlay" onclick="closeModalOnBg(event)">
    <div class="modal-box" id="modalBox">
        <div class="modal-head">
            <div class="modal-head-left">
                <div class="modal-avatar" id="modalAvatar"></div>
                <div>
                    <div class="modal-sender-name" id="modalName"></div>
                    <div class="modal-sender-email" id="modalEmail"></div>
                </div>
            </div>
            <button class="modal-close" onclick="closeModal()">✕</button>
        </div>
        <div class="modal-body">
            <div class="modal-subject">
                <div class="modal-subject-label">Subject</div>
                <div class="modal-subject-text" id="modalSubject"></div>
            </div>
            <div class="modal-msg-label">Message</div>
            <div class="modal-msg-box" id="modalMessage"></div>

            <!-- Existing reply (shown if already replied) -->
            <div class="existing-reply" id="existingReplyBox" style="display:none;">
                <div class="existing-reply-label">✅ Previous Reply Sent</div>
                <div class="existing-reply-text" id="existingReplyText"></div>
            </div>

            <div class="reply-label">✏️ <span id="replyLabelText">Write Reply</span></div>
            <textarea class="reply-textarea" id="replyTextarea" 
                      placeholder="Type your reply here... It will be sent to the user via email."></textarea>
            <div class="email-note">
                <i class="fa-solid fa-paper-plane"></i>
                Reply will be delivered to the user's email automatically.
            </div>
            <div class="modal-actions">
                <button class="btn-cancel-modal" onclick="closeModal()">Cancel</button>
                <button class="btn-send-reply" id="sendReplyBtn" onclick="sendReply()">
                    📧 Send Reply via Email
                </button>
            </div>
        </div>
    </div>
</div>

<script>
    let currentId = 0;

    function openModal(id, name, email, subject, message, existingReply) {
        currentId = id;
        document.getElementById('modalAvatar').textContent = name.charAt(0).toUpperCase();
        document.getElementById('modalName').textContent = name;
        document.getElementById('modalEmail').textContent = email;
        document.getElementById('modalSubject').textContent = subject;
        document.getElementById('modalMessage').textContent = message;

        const replyBox = document.getElementById('existingReplyBox');
        if (existingReply && existingReply.trim() !== '') {
            document.getElementById('existingReplyText').textContent = existingReply;
            replyBox.style.display = 'block';
            document.getElementById('replyLabelText').textContent = 'Update Reply';
            document.getElementById('replyTextarea').value = existingReply;
        } else {
            replyBox.style.display = 'none';
            document.getElementById('replyLabelText').textContent = 'Write Reply';
            document.getElementById('replyTextarea').value = '';
        }

        document.getElementById('modalOverlay').classList.add('open');
        document.body.style.overflow = 'hidden';
    }

    function closeModal() {
        document.getElementById('modalOverlay').classList.remove('open');
        document.body.style.overflow = '';
    }

    function closeModalOnBg(e) {
        if (e.target === document.getElementById('modalOverlay')) closeModal();
    }

    function sendReply() {
        const reply = document.getElementById('replyTextarea').value.trim();
        if (!reply) {
            Swal.fire('Empty Reply', 'Please write a reply before sending.', 'warning');
            return;
        }
        const btn = document.getElementById('sendReplyBtn');
        btn.disabled = true;
        btn.textContent = '⏳ Sending...';

        fetch('${pageContext.request.contextPath}/admin/reply-inquiry', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'id=' + currentId + '&reply=' + encodeURIComponent(reply)
        })
        .then(r => r.text())
        .then(res => {
            btn.disabled = false;
            btn.textContent = '📧 Send Reply via Email';
            if (res === 'success') {
                Swal.fire({
                    icon: 'success', title: 'Reply Sent!',
                    text: 'Your reply has been saved and emailed to the user.',
                    timer: 2000, showConfirmButton: false
                }).then(() => { closeModal(); location.reload(); });
            } else {
                Swal.fire('Error', 'Failed to send reply. Please try again.', 'error');
            }
        })
        .catch(() => {
            btn.disabled = false;
            btn.textContent = '📧 Send Reply via Email';
            Swal.fire('Network Error', 'Could not connect. Please try again.', 'error');
        });
    }

    function deleteInquiry(id, btn) {
        Swal.fire({
            title: 'Delete Inquiry?',
            text: 'This action cannot be undone.',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#ef4444',
            confirmButtonText: 'Yes, Delete'
        }).then(result => {
            if (result.isConfirmed) {
                fetch('${pageContext.request.contextPath}/admin/delete-inquiry', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: 'id=' + id
                })
                .then(r => r.text())
                .then(res => {
                    if (res === 'success') {
                        btn.closest('tr').remove();
                        Swal.fire({ icon: 'success', title: 'Deleted!', timer: 1500, showConfirmButton: false });
                    } else {
                        Swal.fire('Error', 'Could not delete.', 'error');
                    }
                });
            }
        });
    }

    function filterTable() {
        const q = document.getElementById('searchInput').value.toLowerCase();
        document.querySelectorAll('.inquiry-row').forEach(row => {
            const text = row.textContent.toLowerCase();
            row.style.display = text.includes(q) ? '' : 'none';
        });
    }
</script>
</body>
</html>