<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Edit About Page - Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
        body { display:flex; min-height:100vh; background:#f0f4f8; }
        .main { flex:1; padding:40px; overflow-y:auto; }

        .header { margin-bottom:28px; }
        .header h1 { font-size:26px; color:#0f172a; font-weight:700; }
        .header p { color:#64748b; font-size:14px; margin-top:4px; }

        .admin-card {
            background:white; padding:28px; border-radius:16px;
            border:1px solid #e2e8f0; margin-bottom:20px;
            box-shadow:0 2px 10px rgba(0,0,0,0.04);
        }
        .admin-card h2 {
            font-size:15px; font-weight:700; color:#334155;
            margin-bottom:18px; padding-bottom:10px;
            border-bottom:2px solid #f1f5f9;
        }
        .form-grid { display:grid; grid-template-columns:1fr 1fr; gap:16px; }
        .form-group { display:flex; flex-direction:column; gap:6px; }
        .full-width { grid-column:1 / -1; }
        label { font-size:12px; font-weight:600; color:#64748b; text-transform:uppercase; letter-spacing:0.4px; }
        input, textarea {
            padding:11px 14px; border-radius:10px; border:1px solid #e2e8f0;
            background:#f8fafc; font-size:13px; font-family:'Poppins',sans-serif;
            outline:none; transition:border 0.2s;
        }
        input:focus, textarea:focus { border-color:#3b82f6; background:white; }
        textarea { resize:vertical; min-height:80px; }

        .btn-row { display:flex; gap:12px; margin-top:10px; flex-wrap:wrap; }
        .save-btn {
            background:#1e40af; color:white; padding:13px 36px;
            border-radius:12px; border:none; font-weight:700; font-size:14px;
            cursor:pointer; transition:0.2s; display:inline-flex; align-items:center; gap:8px;
        }
        .save-btn:hover { background:#1e3a8a; }
        .preview-btn {
            background:white; color:#3b82f6; border:1.5px solid #3b82f6;
            padding:13px 26px; border-radius:12px; font-weight:600; font-size:14px;
            cursor:pointer; transition:0.2s;
        }
        .preview-btn:hover { background:#eff6ff; }

        @media(max-width:768px){
            .main{ padding:20px 14px; }
            .header h1{ font-size:22px; }
            .form-grid{ grid-template-columns:1fr; }
            .full-width{ grid-column:1; }
            .save-btn, .preview-btn{ width:100%; justify-content:center; }
        }
    </style>
</head>
<body>
    <jsp:include page="sidebar.jsp" />

    <div class="main">
        <div class="header">
            <h1>✏️ Edit About Page</h1>
            <p>Changes save to database and reflect live on the public About page instantly.</p>
        </div>

        <form id="aboutForm" method="post" action="${pageContext.request.contextPath}/admin/save-about-full">

            <!-- HERO -->
            <div class="admin-card">
                <h2>🎯 Hero Section</h2>
                <div class="form-grid">
                    <div class="form-group full-width">
                        <label>Main Headline</label>
                        <input type="text" name="heroTitle" value="${about.heroTitle}" placeholder="e.g. Empowering Curious Minds" required>
                    </div>
                    <div class="form-group full-width">
                        <label>Sub Headline</label>
                        <textarea name="heroSubtitle" rows="2">${about.heroSubtitle}</textarea>
                    </div>
                </div>
            </div>

            <!-- OUR STORY -->
            <div class="admin-card">
                <h2>📖 Our Story</h2>
                <div class="form-grid">
                    <div class="form-group full-width"><label>Story Paragraph 1</label><textarea name="story1" rows="3">${about.story1}</textarea></div>
                    <div class="form-group full-width"><label>Story Paragraph 2</label><textarea name="story2" rows="3">${about.story2}</textarea></div>
                    <div class="form-group full-width"><label>Story Paragraph 3</label><textarea name="story3" rows="3">${about.story3}</textarea></div>
                </div>
            </div>

            <!-- TIMELINE -->
            <div class="admin-card">
                <h2>📅 Timeline — Milestone 1</h2>
                <div class="form-grid">
                    <div class="form-group"><label>Year</label><input type="text" name="year1" value="${about.year1}" placeholder="e.g. 2019"></div>
                    <div class="form-group"><label>Event Title</label><input type="text" name="title1" value="${about.title1}" placeholder="e.g. The Blog Hub Founded"></div>
                    <div class="form-group full-width"><label>Description</label><input type="text" name="desc1" value="${about.desc1}"></div>
                </div>
            </div>

            <div class="admin-card">
                <h2>📅 Timeline — Milestone 2</h2>
                <div class="form-grid">
                    <div class="form-group"><label>Year</label><input type="text" name="year2" value="${about.year2}" placeholder="e.g. 2021"></div>
                    <div class="form-group"><label>Event Title</label><input type="text" name="title2" value="${about.title2}" placeholder="e.g. Growing Community"></div>
                    <div class="form-group full-width"><label>Description</label><input type="text" name="desc2" value="${about.desc2}"></div>
                </div>
            </div>

            <div class="admin-card">
                <h2>📅 Timeline — Milestone 3</h2>
                <div class="form-grid">
                    <div class="form-group"><label>Year</label><input type="text" name="year3" value="${about.year3}" placeholder="e.g. 2023"></div>
                    <div class="form-group"><label>Event Title</label><input type="text" name="title3" value="${about.title3}" placeholder="e.g. Platform Expansion"></div>
                    <div class="form-group full-width"><label>Description</label><input type="text" name="desc3" value="${about.desc3}"></div>
                </div>
            </div>

            <!-- TEAM -->
            <div class="admin-card">
                <h2>👤 Team Member 1</h2>
                <div class="form-grid">
                    <div class="form-group"><label>Full Name</label><input type="text" name="teamName1" value="${about.teamName1}"></div>
                    <div class="form-group"><label>Role / Title</label><input type="text" name="teamRole1" value="${about.teamRole1}"></div>
                    <div class="form-group full-width"><label>Bio</label><textarea name="teamBio1" rows="2">${about.teamBio1}</textarea></div>
                </div>
            </div>

            <div class="admin-card">
                <h2>👤 Team Member 2</h2>
                <div class="form-grid">
                    <div class="form-group"><label>Full Name</label><input type="text" name="teamName2" value="${about.teamName2}"></div>
                    <div class="form-group"><label>Role / Title</label><input type="text" name="teamRole2" value="${about.teamRole2}"></div>
                    <div class="form-group full-width"><label>Bio</label><textarea name="teamBio2" rows="2">${about.teamBio2}</textarea></div>
                </div>
            </div>

            <div class="admin-card">
                <h2>👤 Team Member 3</h2>
                <div class="form-grid">
                    <div class="form-group"><label>Full Name</label><input type="text" name="teamName3" value="${about.teamName3}"></div>
                    <div class="form-group"><label>Role / Title</label><input type="text" name="teamRole3" value="${about.teamRole3}"></div>
                    <div class="form-group full-width"><label>Bio</label><textarea name="teamBio3" rows="2">${about.teamBio3}</textarea></div>
                </div>
            </div>

            <div class="btn-row">
                <button type="submit" class="save-btn" id="submitBtn">✓ Save & Publish All Changes</button>
                <button type="button" class="preview-btn"
                    onclick="window.open('${pageContext.request.contextPath}/about','_blank')">
                    👁 Preview Live Page
                </button>
            </div>
        </form>
    </div>

    <script>
        document.getElementById('aboutForm').onsubmit = async function(e) {
            e.preventDefault();
            const btn = document.getElementById('submitBtn');
            btn.textContent = '⏳ Saving...';
            btn.disabled = true;
            try {
                const response = await fetch(this.action, {
                    method: 'POST',
                    body: new URLSearchParams(new FormData(this))
                });
                const text = await response.text();
                if (text.trim() === 'success') {
                    Swal.fire({ title:'✅ Published!', text:'About page updated successfully.', icon:'success', confirmButtonColor:'#1e40af' });
                } else {
                    Swal.fire({ title:'Error', text:'Update failed. Please try again.', icon:'error' });
                }
            } catch(err) {
                Swal.fire({ title:'Network Error', text:err.message, icon:'error' });
            }
            btn.textContent = '✓ Save & Publish All Changes';
            btn.disabled = false;
        };
    </script>
</body>
</html>
