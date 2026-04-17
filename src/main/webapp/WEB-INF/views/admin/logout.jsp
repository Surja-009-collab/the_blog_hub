<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Invalidate entire session
    session.invalidate();

    // Redirect to login page
    response.sendRedirect(request.getContextPath() + "/visitor/home.jsp");
%>
