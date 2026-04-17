<%@ page contentType="text/html;charset=UTF-8" %>
<%-- 
    index.jsp — Place in: src/main/webapp/index.jsp
    Redirects root URL to Spring MVC landing page
--%>
<%
    response.sendRedirect(request.getContextPath() + "/auth/landing");
%>
