<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Contact Us - The Blog Hub</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<style>
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }
body { background:#f5f7fb; color:#1e293b; }

.contact-hero {
    text-align:center;
    padding:80px 20px 60px;
    background:#eef2fb;
}
.contact-hero h1 {
    font-size:32px; font-weight:700;
    margin-bottom:12px; color:#1e293b;
}
.contact-hero p {
    color:#64748b; font-size:15px;
    max-width:520px; margin:0 auto; line-height:1.7;
}

.contact-section {
    display:flex; gap:40px;
    padding:60px 10%; max-width:1400px; margin:0 auto;
}

.contact-info {
    flex:1; background:white; padding:36px;
    border-radius:16px; box-shadow:0 4px 20px rgba(0,0,0,0.06);
    border:1px solid #e2e8f0;
}
.contact-info h2 {
    color:#3b82f6; margin-bottom:28px;
    font-size:18px; font-weight:700;
}
.info-item {
    display:flex; gap:14px;
    align-items:flex-start; margin-bottom:22px;
}
.info-item img { width:22px; height:22px; margin-top:2px; object-fit:contain; }
.info-item h4 { font-size:13px; font-weight:600; color:#1e293b; margin-bottom:3px; }
.info-item p  { color:#64748b; font-size:13px; }

.social-links { margin-top:28px; display:flex; gap:12px; }
.social-links img { width:26px; height:26px; transition:0.3s; }
.social-links img:hover { transform:scale(1.1); }

.contact-form {
    flex:1.2; background:white; padding:36px;
    border-radius:16px; box-shadow:0 4px 20px rgba(0,0,0,0.06);
    border:1px solid #e2e8f0;
}
.contact-form h2 {
    color:#3b82f6; margin-bottom:24px;
    font-size:18px; font-weight:700;
}
.success-banner {
    background:#dcfce7; color:#15803d;
    padding:12px 16px; border-radius:10px;
    margin-bottom:20px; font-weight:600; font-size:13px;
}
.form-group { margin-bottom:16px; }
.form-group input,
.form-group textarea {
    width:100%; padding:12px 14px;
    border:1px solid #e2e8f0; border-radius:10px;
    font-size:13px; font-family:'Poppins',sans-serif;
    color:#1e293b; transition:0.2s; box-sizing:border-box;
}
.form-group input:focus,
.form-group textarea:focus {
    border-color:#3b82f6; outline:none;
    box-shadow:0 0 0 3px rgba(59,130,246,0.1);
}
.form-group input[readonly] {
    background:#f8fafc; color:#64748b; cursor:not-allowed;
}
.form-group textarea { resize:vertical; min-height:130px; }
.primary-btn {
    width:100%; padding:12px; background:#3b82f6;
    color:white; border:none; border-radius:10px;
    font-size:14px; font-weight:600; cursor:pointer;
    transition:0.2s; font-family:'Poppins',sans-serif; margin-top:4px;
}
.primary-btn:hover { background:#2563eb; }
.error-text { color:#ef4444; font-size:11px; margin-top:4px; display:block; }

.faq-section { padding:60px 10%; background:#f8fafc; }
.faq-container { display:flex; gap:60px; max-width:1400px; margin:0 auto; }
.faq-left { flex:1; }
.faq-left h2 { color:#3b82f6; margin-bottom:14px; font-size:20px; font-weight:700; }
.faq-left p  { color:#555; font-size:14px; margin-bottom:22px; line-height:1.7; }
.ask-btn {
    display:inline-block; padding:10px 22px;
    border:1.5px solid #3b82f6; border-radius:25px;
    color:#3b82f6; text-decoration:none;
    font-weight:600; font-size:13px; transition:0.3s;
}
.ask-btn:hover { background:#3b82f6; color:white; }

.faq-right { flex:1.5; }
.faq-item {
    background:white; border-radius:12px; margin-bottom:12px;
    box-shadow:0 4px 14px rgba(0,0,0,0.05);
    border:1px solid #e2e8f0; overflow:hidden;
}
.faq-question {
    padding:16px 20px; font-weight:600; font-size:14px;
    cursor:pointer; display:flex; justify-content:space-between;
    align-items:center; color:#1e293b; transition:0.2s;
}
.faq-question:hover { color:#3b82f6; }
.faq-answer {
    padding:0 20px 16px; color:#64748b;
    display:none; line-height:1.7; font-size:13px;
}
.faq-item.active .faq-answer { display:block; }
.faq-item.active .faq-question { color:#3b82f6; }
.icon { font-style:normal; font-size:18px; color:#94a3b8; }
.faq-item.active .icon { color:#3b82f6; }

@media(max-width:960px){
    .contact-section, .faq-section { padding:40px 20px; }
    .contact-section, .faq-container { flex-direction:column; }
}
</style>
</head>
<body>

<jsp:include page="navbar.jsp" />

<!-- HERO -->
<section class="contact-hero">
    <h1>${not empty contact.heroTitle ? contact.heroTitle : 'Get in Touch'}</h1>
    <p>${not empty contact.heroSubtitle ? contact.heroSubtitle : 'Have questions, feedback, or ideas? We\'d love to hear from you.'}</p>
</section>

<!-- CONTACT MAIN -->
<section class="contact-section">

    <div class="contact-info">
        <h2>Contact Information</h2>

        <div class="info-item">
            <img src="${pageContext.request.contextPath}/assets/images/location.png" alt="">
            <div>
                <h4>Address</h4>
                <p>${not empty contact.address ? contact.address : 'Rajkot, India'}</p>
            </div>
        </div>

        <div class="info-item">
            <img src="${pageContext.request.contextPath}/assets/images/email.png" alt="">
            <div>
                <h4>Email</h4>
                <p>${not empty contact.email ? contact.email : 'support@thebloghub.com'}</p>
            </div>
        </div>

        <div class="info-item">
            <img src="${pageContext.request.contextPath}/assets/images/phone.png" alt="">
            <div>
                <h4>Phone</h4>
                <p>${not empty contact.phone ? contact.phone : '+91 98765 43210'}</p>
            </div>
        </div>

        <div class="info-item">
            <img src="${pageContext.request.contextPath}/assets/images/clock.png" alt="">
            <div>
                <h4>Working Hours</h4>
                <p>${not empty contact.workingHours ? contact.workingHours : 'Mon - Fri : 9AM - 6PM'}</p>
            </div>
        </div>

        <div class="social-links">
            <a href="#"><img src="${pageContext.request.contextPath}/assets/images/twitter.png" alt="Twitter"></a>
            <a href="#"><img src="${pageContext.request.contextPath}/assets/images/facebook.png" alt="Facebook"></a>
            <a href="#"><img src="${pageContext.request.contextPath}/assets/images/instagram.png" alt="Instagram"></a>
        </div>
    </div>

    <div class="contact-form">
        <h2>Send Us a Message</h2>

        <c:if test="${param.success eq 'true'}">
            <div class="success-banner">
                ✓ Your message has been sent! We'll get back to you soon.
            </div>
        </c:if>

        <form id="contactForm"
              action="${pageContext.request.contextPath}/inquiry/send"
              method="post" novalidate>

            <div class="form-group">
                <input type="text" name="name"
                       value="${sessionScope.user.fullName}"
                       readonly placeholder="Your Name">
            </div>
            <div class="form-group">
                <input type="email" name="email"
                       value="${sessionScope.userEmail}"
                       readonly placeholder="Email Address">
            </div>
            <div class="form-group">
                <input type="text" name="subject" placeholder="Subject">
            </div>
            <div class="form-group">
                <textarea name="message" placeholder="Your Message"></textarea>
            </div>
            <button type="submit" class="primary-btn">Send Message</button>
        </form>
    </div>

</section>

<!-- FAQ -->
<section class="faq-section">
    <div class="faq-container">

        <div class="faq-left">
            <h2>Asked Questions</h2>
            <p>If your question isn't listed here, feel free to contact us.
               We're always happy to help and resolve your doubts.</p>
            <a href="#" class="ask-btn">Ask Question ↗</a>
        </div>

        <div class="faq-right">

            <div class="faq-item active">
                <div class="faq-question">
                    <span>${not empty contact.faq1Question ? contact.faq1Question : 'What is The Blog Hub?'}</span>
                    <span class="icon">−</span>
                </div>
                <div class="faq-answer">
                    ${not empty contact.faq1Answer ? contact.faq1Answer : ''}
                </div>
            </div>

            <div class="faq-item">
                <div class="faq-question">
                    <span>${not empty contact.faq2Question ? contact.faq2Question : 'How can I publish my own blog?'}</span>
                    <span class="icon">+</span>
                </div>
                <div class="faq-answer">
                    ${not empty contact.faq2Answer ? contact.faq2Answer : ''}
                </div>
            </div>

            <div class="faq-item">
                <div class="faq-question">
                    <span>${not empty contact.faq3Question ? contact.faq3Question : 'Are articles free to read?'}</span>
                    <span class="icon">+</span>
                </div>
                <div class="faq-answer">
                    ${not empty contact.faq3Answer ? contact.faq3Answer : ''}
                </div>
            </div>

            <div class="faq-item">
                <div class="faq-question">
                    <span>${not empty contact.faq4Question ? contact.faq4Question : 'How often is new content published?'}</span>
                    <span class="icon">+</span>
                </div>
                <div class="faq-answer">
                    ${not empty contact.faq4Answer ? contact.faq4Answer : ''}
                </div>
            </div>

        </div>
    </div>
</section>

<jsp:include page="footer.jsp" />

<script>
document.querySelectorAll(".faq-question").forEach(item => {
    item.addEventListener("click", () => {
        const parent = item.parentElement;
        document.querySelectorAll(".faq-item").forEach(f => {
            if (f !== parent) {
                f.classList.remove("active");
                f.querySelector(".icon").textContent = "+";
            }
        });
        parent.classList.toggle("active");
        item.querySelector(".icon").textContent =
            parent.classList.contains("active") ? "−" : "+";
    });
});

$(document).ready(function() {
    $("#contactForm").on("submit", function(e) {
        $(".error-text").remove();
        let isValid = true;
        const subject = $("input[name='subject']").val().trim();
        const message = $("textarea[name='message']").val().trim();
        if (subject === "") {
            $("input[name='subject']").after("<span class='error-text'>Please enter a subject</span>");
            isValid = false;
        }
        if (message === "") {
            $("textarea[name='message']").after("<span class='error-text'>Please enter your message</span>");
            isValid = false;
        }
        if (!isValid) e.preventDefault();
    });
});
</script>
</body>
</html>