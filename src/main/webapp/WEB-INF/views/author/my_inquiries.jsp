<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%
    if (session.getAttribute("userEmail") == null) {
        response.sendRedirect(request.getContextPath() + "/auth/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>My Inquiries</title>
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700&display=swap" rel="stylesheet">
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
    table{width:100%;border-collapse:collapse;min-width:640px;}
    th{background:#f8fafc;padding:14px 18px;text-align:left;font-size:12px;font-weight:700;color:#475569;text-transform:uppercase;letter-spacing:0.5px;border-bottom:1px solid #f1f5f9;}
    td{padding:16px 18px;font-size:14px;color:#334155;border-bottom:1px solid #f8fafc;vertical-align:middle;}
    tbody tr:hover{background:#fafbfc;}
    tbody tr:last-child td{border-bottom:none;}

    .subject-text{font-weight:600;color:#1e293b;max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}
    .date-text{font-size:13px;color:#64748b;white-space:nowrap;}

    /* Badges */
    .badge{display:inline-flex;align-items:center;gap:5px;padding:5px 12px;border-radius:20px;font-size:12px;font-weight:700;white-space:nowrap;}
    .badge-new{background:#fef3c7;color:#b45309;}
    .badge-replied{background:#dcfce7;color:#15803d;}
    .badge-read{background:#f1f5f9;color:#475569;}

    /* Action button */
    .btn-view{background:#eef2ff;color:#4f46e5;border:none;padding:7px 16px;border-radius:8px;font-size:12px;font-weight:700;cursor:pointer;transition:0.2s;white-space:nowrap;}
    .btn-view:hover{background:#e0e7ff;}

    /* Empty state */
    .empty-state{padding:60px 20px;text-align:center;}
    .empty-state .empty-icon{font-size:48px;margin-bottom:16px;}
    .empty-state p{color:#94a3b8;font-size:15px;}

    /* MODAL */
    .modal-overlay{display:none;position:fixed;inset:0;background:rgba(15,23,42,0.5);z-index:1000;align-items:center;justify-content:center;padding:20px;backdrop-filter:blur(4px);}
    .modal-overlay.open{display:flex;}
    .modal-box{background:#fff;border-radius:20px;width:100%;max-width:540px;max-height:90vh;overflow-y:auto;box-shadow:0 20px 60px rgba(0,0,0,0.15);animation:slideUp 0.25s ease;}
    @keyframes slideUp{from{transform:translateY(20px);opacity:0;}to{transform:translateY(0);opacity:1;}}

    .modal-head{padding:24px 28px 0;display:flex;align-items:flex-start;justify-content:space-between;gap:12px;}
    .modal-title{font-size:18px;font-weight:700;color:#0f172a;}
    .modal-close{width:36px;height:36px;border-radius:10px;border:none;background:#f1f5f9;color:#64748b;cursor:pointer;display:flex;align-items:center;justify-content:center;font-size:18px;flex-shrink:0;transition:0.2s;}
    .modal-close:hover{background:#e2e8f0;}

    .modal-body{padding:20px 28px 28px;}
    .modal-subject{background:#f8fafc;border-radius:10px;padding:12px 16px;margin-bottom:16px;}
    .modal-subject-label{font-size:11px;font-weight:700;color:#94a3b8;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:4px;}
    .modal-subject-text{font-size:15px;font-weight:600;color:#1e293b;}

    .modal-msg-label{font-size:11px;font-weight:700;color:#94a3b8;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:8px;}
    .modal-msg-box{background:#f8fafc;border-radius:12px;padding:16px;font-size:14px;line-height:1.7;color:#334155;max-height:180px;overflow-y:auto;word-break:break-word;margin-bottom:20px;white-space:pre-wrap;}

    .existing-reply{background:#f0fdf4;border:1px solid #bbf7d0;border-radius:12px;padding:14px 16px;margin-bottom:8px;}
    .existing-reply-label{font-size:11px;font-weight:700;color:#16a34a;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:6px;display:flex;align-items:center;gap:6px;}
    .existing-reply-text{font-size:14px;color:#15803d;line-height:1.6;word-break:break-word;white-space:pre-wrap;}

    .no-reply-note{display:flex;align-items:center;gap:8px;background:#fef3c7;border-radius:10px;padding:12px 16px;font-size:13px;color:#92400e;font-weight:600;}

    .btn-close-modal{width:100%;margin-top:20px;background:#f1f5f9;color:#475569;border:none;padding:13px;border-radius:11px;font-weight:700;font-size:14px;cursor:pointer;transition:0.2s;font-family:'Sora',sans-serif;}
    .btn-close-modal:hover{background:#e2e8f0;}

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
<jsp:include page="slidebar.jsp"/>

<div class="main">
    <div class="page-header">
        <h1>📬 My Inquiries</h1>
        <p>Track your submitted messages and admin replies.</p>
    </div>

    <%-- Compute counts for stats --%>
    <c:set var="totalCount"   value="${fn:length(inquiries)}" />
    <c:set var="newCount"     value="0" />
    <c:set var="repliedCount" value="0" />
    <c:forEach var="i" items="${inquiries}">
        <c:if test="${i.status == 'New'}">    <c:set var="newCount"     value="${newCount + 1}" /></c:if>
        <c:if test="${i.status == 'Replied'}"><c:set var="repliedCount" value="${repliedCount + 1}" /></c:if>
    </c:forEach>

    <!-- Stats -->
    <div class="stats-row">
        <div class="stat-card">
            <div class="stat-icon total"><i class="fa-solid fa-envelope"></i></div>
            <div>
                <div class="stat-label">Total Inquiries</div>
                <div class="stat-value">${totalCount}</div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon new"><i class="fa-solid fa-bell"></i></div>
            <div>
                <div class="stat-label">New / Unread</div>
                <div class="stat-value">${newCount}</div>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon replied"><i class="fa-solid fa-check-double"></i></div>
            <div>
                <div class="stat-label">Replied</div>
                <div class="stat-value">${repliedCount}</div>
            </div>
        </div>
    </div>

    <!-- Table -->
    <div class="table-card">
        <div class="table-header">
            <span class="table-title">All Inquiries</span>
            <div class="search-box">
                <i class="fa-solid fa-magnifying-glass"></i>
                <input type="text" id="searchInput" placeholder="Search by subject..." oninput="filterTable()">
            </div>
        </div>

        <c:choose>
            <c:when test="${empty inquiries}">
                <div class="empty-state">
                    <div class="empty-icon">📭</div>
                    <p>You haven't submitted any inquiries yet.<br>Use the Contact page to get in touch with admin.</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="table-wrapper">
                    <table>
                        <thead>
                            <tr>
                                <th>Subject</th>
                                <th>Message</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="inquiryTableBody">
                            <c:forEach var="i" items="${inquiries}">
                                <tr class="inquiry-row">
                                    <td>
                                        <div class="subject-text" title="${fn:escapeXml(i.subject)}">
                                            ${fn:escapeXml(i.subject)}
                                        </div>
                                    </td>
                                    <td>
                                        <div class="subject-text" style="font-weight:400;color:#64748b;" title="${fn:escapeXml(i.message)}">
                                            ${fn:escapeXml(i.message)}
                                        </div>
                                    </td>
                                    <td>
                                        <span class="badge ${i.status == 'New' ? 'badge-new' : i.status == 'Replied' ? 'badge-replied' : 'badge-read'}">
                                            ${i.status == 'New' ? '🔔 New' : i.status == 'Replied' ? '✅ Replied' : '👁 Read'}
                                        </span>
                                    </td>
                                    <td>
                                        <button class="btn-view" onclick="openModal(
                                            '${fn:escapeXml(i.subject)}',
                                            '${fn:escapeXml(i.message)}',
                                            '${fn:escapeXml(i.reply)}',
                                            '${i.status}'
                                        )">
                                            <i class="fa-regular fa-eye"></i> View
                                        </button>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<!-- View Modal -->
<div class="modal-overlay" id="modalOverlay" onclick="closeModalOnBg(event)">
    <div class="modal-box">
        <div class="modal-head">
            <div class="modal-title">📩 Inquiry Details</div>
            <button class="modal-close" onclick="closeModal()"><i class="fa-solid fa-xmark"></i></button>
        </div>
        <div class="modal-body">
            <div class="modal-subject">
                <div class="modal-subject-label">Subject</div>
                <div class="modal-subject-text" id="modalSubject"></div>
            </div>
            <div class="modal-msg-label">Your Message</div>
            <div class="modal-msg-box" id="modalMessage"></div>

            <!-- Reply section -->
            <div id="existingReplyBox" class="existing-reply" style="display:none;">
                <div class="existing-reply-label"><i class="fa-solid fa-reply"></i> Admin Reply</div>
                <div class="existing-reply-text" id="existingReplyText"></div>
            </div>
            <div id="noReplyBox" class="no-reply-note" style="display:none;">
                <i class="fa-regular fa-hourglass-half"></i> Awaiting admin reply...
            </div>

            <button class="btn-close-modal" onclick="closeModal()">Close</button>
        </div>
    </div>
</div>

<script>
    function openModal(subject, message, reply, status) {
        document.getElementById('modalSubject').textContent = subject;
        document.getElementById('modalMessage').textContent = message;

        const replyBox  = document.getElementById('existingReplyBox');
        const noReply   = document.getElementById('noReplyBox');

        if (reply && reply.trim() !== '') {
            document.getElementById('existingReplyText').textContent = reply;
            replyBox.style.display = 'block';
            noReply.style.display  = 'none';
        } else {
            replyBox.style.display = 'none';
            noReply.style.display  = 'flex';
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

    function filterTable() {
        const q = document.getElementById('searchInput').value.toLowerCase();
        document.querySelectorAll('.inquiry-row').forEach(row => {
            row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
        });
    }
</script>
</body>
</html>
