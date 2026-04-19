<%@ page contentType="text/html;charset=UTF-8" %>
    <%-- index.jsp — MUST be at: src/main/webapp/index.jsp (NOT inside WEB-INF) Tomcat serves welcome-files from the
        webapp root only. This redirects the root URL to Spring MVC landing page. --%>
        <% response.sendRedirect(request.getContextPath() + "/auth/landing" ); %>