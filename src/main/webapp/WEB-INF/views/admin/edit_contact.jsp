<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<title>Edit Contact Page - Admin</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<style>
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
body { display:flex; background:#f5f7fb; color:#1e293b; }
.main { flex:1; padding:40px; overflow-y:auto; }
h1 { font-size:22px; font-weight:700; margin-bottom:6px; color:#1e293b; }
.subtitle { color:#64748b; font-size:13px; margin-bottom:32px; }

.section-card {
    background:white; border-radius:16px; padding:32px;
    box-shadow:0 2px 12px rgba(0,0,0,0.06); margin-bottom:28px;
}
.section-card h2 {
    font-size:15px; font-weight:700; color:#3b82f6;
    margin-bottom:22px; padding-bottom:10px;
    border-bottom:1px solid #e2e8f0; text-transform:uppercase;
    letter-spacing:0.5px;
}
.form-row { display:flex; gap:20px; margin-bottom:18px; flex-wrap:wrap; }
.form-group { flex:1; min-width:220px; }
.form-group label { display:block; font-size:12px; font-weight:600; color:#475569; margin-bottom:6px; text-transform:uppercase; letter-spacing:0.4px; }
.form-group input, .form-group textarea {
    width:100%; padding:10px 14px; border:1px solid #e2e8f0;
    border-radius:10px; font-size:13px; font-family:'Poppins',sans-serif;
    color:#1e293b; transition:0.2s; box-sizing:border-box;
}
.form-group input:focus, .form-group textarea:focus {
    border-color:#3b82f6; outline:none;
    box-shadow:0 0 0 3px rgba(59,130,246,0.1);
}
.form-group textarea { resize:vertical; min-height:80px; }
.faq-grid { display:grid; grid-template-columns:1fr 1fr; gap:20px; }
.faq-block { background:#f8fafc; border-radius:12px; padding:20px; border:1px solid #e2e8f0; }
.faq-block h3 { font-size:12px; font-weight:700; color:#64748b; margin-bottom:14px; text-transform:uppercase; }
.save-bar {
    position:sticky; bottom:0; background:white;
    padding:16px 40px; box-shadow:0 -4px 20px rgba(0,0,0,0.08);
    display:flex; justify-content:flex-end; gap:12px;
}
.btn-save {
    padding:11px 32px; background:#3b82f6; color:white;
    border:none; border-radius:25px; font-weight:600;
    font-size:13px; cursor:pointer; transition:0.2s;
}
.btn-save:hover { background:#2563eb; }
.btn-preview {
    padding:11px 24px; background:#f1f5f9; color:#475569;
    border:none; border-radius:25px; font-weight:600;
    font-size:13px; cursor:pointer; transition:0.2s; text-decoration:none;
}
</style>
</head>
<body>

<jsp:include page="sidebar.jsp" />

<div class="main">
    <h1>Edit Contact Page</h1>
    <p class="subtitle">Changes here will reflect live on all contact pages (visitor, viewer, author).</p>

    <form id="contactEditForm">

        <!-- HERO SECTION -->
        <div class="section-card">
            <h2>Hero Section</h2>
            <div class="form-row">
                <div class="form-group">
                    <label>Hero Title</label>
                    <input type="text" name="heroTitle" value="${contact.heroTitle}">
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Hero Subtitle</label>
                    <textarea name="heroSubtitle">${contact.heroSubtitle}</textarea>
                </div>
            </div>
        </div>

        <!-- CONTACT DETAILS -->
        <div class="section-card">
            <h2>Contact Details</h2>
            <div class="form-row">
                <div class="form-group">
                    <label>Address</label>
                    <input type="text" name="address" value="${contact.address}">
                </div>
                <div class="form-group">
                    <label>Email</label>
                    <input type="text" name="email" value="${contact.email}">
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Phone</label>
                    <input type="text" name="phone" value="${contact.phone}">
                </div>
                <div class="form-group">
                    <label>Working Hours</label>
                    <input type="text" name="workingHours" value="${contact.workingHours}">
                </div>
            </div>
        </div>

        <!-- FAQ SECTION -->
        <div class="section-card">
            <h2>FAQ Section</h2>
            <div class="faq-grid">

                <div class="faq-block">
                    <h3>FAQ 1</h3>
                    <div class="form-group" style="margin-bottom:12px">
                        <label>Question</label>
                        <input type="text" name="faq1Question" value="${contact.faq1Question}">
                    </div>
                    <div class="form-group">
                        <label>Answer</label>
                        <textarea name="faq1Answer">${contact.faq1Answer}</textarea>
                    </div>
                </div>

                <div class="faq-block">
                    <h3>FAQ 2</h3>
                    <div class="form-group" style="margin-bottom:12px">
                        <label>Question</label>
                        <input type="text" name="faq2Question" value="${contact.faq2Question}">
                    </div>
                    <div class="form-group">
                        <label>Answer</label>
                        <textarea name="faq2Answer">${contact.faq2Answer}</textarea>
                    </div>
                </div>

                <div class="faq-block">
                    <h3>FAQ 3</h3>
                    <div class="form-group" style="margin-bottom:12px">
                        <label>Question</label>
                        <input type="text" name="faq3Question" value="${contact.faq3Question}">
                    </div>
                    <div class="form-group">
                        <label>Answer</label>
                        <textarea name="faq3Answer">${contact.faq3Answer}</textarea>
                    </div>
                </div>

                <div class="faq-block">
                    <h3>FAQ 4</h3>
                    <div class="form-group" style="margin-bottom:12px">
                        <label>Question</label>
                        <input type="text" name="faq4Question" value="${contact.faq4Question}">
                    </div>
                    <div class="form-group">
                        <label>Answer</label>
                        <textarea name="faq4Answer">${contact.faq4Answer}</textarea>
                    </div>
                </div>

            </div>
        </div>

    </form>
    </form>

    <!-- SAVE BAR -->
    <div style="
        display:flex;
        gap:16px;
        align-items:center;
        padding:28px 0px;
        background:#f1f5f9;
        border-top:1px solid #e2e8f0;
        margin-top:10px;
    ">
        <button onclick="saveContact()" style="
            display:flex;
            align-items:center;
            gap:10px;
            padding:14px 32px;
            background:linear-gradient(135deg, #1e3a8a, #2563eb);
            color:white;
            border:none;
            border-radius:14px;
            font-size:14px;
            font-weight:700;
            cursor:pointer;
            font-family:'Poppins',sans-serif;
            box-shadow:0 4px 15px rgba(37,99,235,0.35);
            transition:0.2s;
            letter-spacing:0.3px;
        "
        onmouseover="this.style.transform='translateY(-1px)';this.style.boxShadow='0 6px 20px rgba(37,99,235,0.45)'"
        onmouseout="this.style.transform='translateY(0)';this.style.boxShadow='0 4px 15px rgba(37,99,235,0.35)'">
            ✓ Save &amp; Publish All Changes
        </button>

        <a href="${pageContext.request.contextPath}/contact"
           target="_blank"
           style="
            display:flex;
            align-items:center;
            gap:8px;
            padding:14px 28px;
            background:white;
            color:#2563eb;
            border:2px solid #bfdbfe;
            border-radius:14px;
            font-size:14px;
            font-weight:600;
            text-decoration:none;
            font-family:'Poppins',sans-serif;
            transition:0.2s;
            letter-spacing:0.3px;
        "
        onmouseover="this.style.background='#eff6ff';this.style.borderColor='#93c5fd'"
        onmouseout="this.style.background='white';this.style.borderColor='#bfdbfe'">
            &#128065; Preview Live Page
        </a>
    </div>

</div><%-- END .main --%>

<script>
function saveContact() {
    const form = document.getElementById('contactEditForm');
    const data = new FormData(form);
    const params = new URLSearchParams();
    for (const [key, val] of data.entries()) params.append(key, val);

    fetch('${pageContext.request.contextPath}/admin/save-contact', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: params.toString()
    })
    .then(r => r.text())
    .then(res => {
        if (res === 'success') {
            Swal.fire({ icon:'success', title:'Saved!',
                text:'Contact page updated successfully.', confirmButtonColor:'#3b82f6' });
        } else {
            Swal.fire({ icon:'error', title:'Failed', text:'Could not save. Try again.' });
        }
    })
    .catch(() => Swal.fire({ icon:'error', title:'Error', text:'Network error.' }));
}
</script>
</body>
</html>