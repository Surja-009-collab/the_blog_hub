<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<style>

/* ===== FOOTER ===== */

.footer{
    background:linear-gradient(135deg, #eef4ff, #dbeafe);
    padding:70px 80px 40px;
    margin-top:80px;
    border-top:1px solid #c7d2fe;
}



.footer-container{
    display:flex;
    justify-content:space-between;
    flex-wrap:wrap;
    gap:40px;
}

.footer-col{
    width:22%;
    min-width:200px;
}

/* Logo Section */

.footer-logo{
    display:flex;
    align-items:center;
    gap:10px;
    margin-bottom:15px;
}

.footer-logo img{
    width:32px;
    height:32px;
}

.footer-logo h3{
    font-family:'Merriweather', serif;
    font-size:20px;
    color:#3B82F6;
    font-weight:700;
}

.footer-col p{
    font-size:14px;
    color:#64748b;
    line-height:1.6;
    margin-bottom:10px;
}

/* Headings */

.footer-col h4{
    margin-bottom:18px;
    color:#0f172a;
    font-size:16px;
    font-weight:600;
}

/* Links */

.footer-col a{
    display:block;
    text-decoration:none;
    color:#475569;
    margin-bottom:10px;
    font-size:14px;
    transition:0.3s;
}

.footer-col a:hover{
    color:#2563eb;
    transform:translateX(4px);
}

/* Social Icons */
.socials{
    display:flex;
    gap:14px;
    margin-top:10px;
}

.social-box{
    width:38px;
    height:38px;
    display:flex;
    align-items:center;
    justify-content:center;
    background:#ffffff;
    border-radius:50%;
    box-shadow:0 3px 8px rgba(0,0,0,0.08);
    transition:0.25s ease;
    cursor:pointer;
}

.social-box img{
    width:18px;
    height:18px;
}

.social-box:hover{
    transform:translateY(-3px);
    background:#2563eb;
}

.social-box:hover img{
    filter:brightness(0) invert(1);
}


/* Bottom Line */

.footer-bottom{
    text-align:center;
    margin-top:60px;
    padding-top:25px;
    font-size:13px;
    color:#475569;
    position:relative;
}

/* Visible Bottom Line */
.footer-bottom::before{
    content:"";
    position:absolute;
    top:0;
    left:50%;
    transform:translateX(-50%);
    width:85%;
    height:2px;
    background:linear-gradient(to right, transparent, #94a3b8, transparent);
}


@media(max-width:900px){
    .footer-container{
        flex-direction:column;
    }
    .footer-col{
        width:100%;
    }
}

</style>

<footer class="footer">

    <div class="footer-container">

        <!-- Column 1 -->
        <div class="footer-col">

            <div class="footer-logo">
                <img src="<%= request.getContextPath() %>/assets/images/logo.png" alt="Logo">
                <h3>The Blog Hub</h3>
            </div>

            <p>
                Discover insightful articles on technology, design, 
                productivity and modern lifestyle.
            </p>

        </div>

        <!-- Column 2 -->
        <div class="footer-col">
            <h4>Quick Links</h4>
            <a href="${pageContext.request.contextPath}/home">Home</a>
            <a href="${pageContext.request.contextPath}/blogs">Blogs</a>
           <a href="${pageContext.request.contextPath}/about">About Us</a>
            <a href="${pageContext.request.contextPath}/contact">Contact</a>
        </div>

        <!-- Column 3 -->
        <div class="footer-col">
            <h4>Categories</h4>
            <a href="#">Technology</a>
            <a href="#">AI and ML</a>
            <a href="#">Design</a>
            <a href="#">Productivity</a>
            <a href="#">Business</a>
        </div>

        <!-- Column 4 -->
       <div class="socials">

    <div class="social-box">
        <img src="<%= request.getContextPath() %>/assets/images/twitter.png">
    </div>

    <div class="social-box">
        <img src="<%= request.getContextPath() %>/assets/images/facebook.png">
    </div>

    <div class="social-box">
        <img src="<%= request.getContextPath() %>/assets/images/instagram.png">
    </div>

</div>


    </div>

    <div class="footer-bottom">
        © 2026 BlogVista. All rights reserved.
    </div>

</footer>

</body>
</html>
