<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    com.thebloghub.model.User user = 
        (com.thebloghub.model.User) request.getAttribute("user");

    String email = (String) session.getAttribute("userEmail");

    if(user == null){
        user = new com.thebloghub.model.User();
    }
%>

<!DOCTYPE html>
<html>
<head>
<title>Edit Profile - The Blog Hub</title>
</head>

<body>

<h2>Edit Profile</h2>

<form action="<%= request.getContextPath() %>/admin/update-profile" method="post">

    <label>Full Name:</label><br>
    <input type="text" name="fullName" 
        value="<%= user.getFullName() != null ? user.getFullName() : "" %>"><br><br>

    <label>Email:</label><br>
    <input type="email" value="<%= email %>" disabled><br><br>

    <label>Bio:</label><br>
    <textarea name="bio"><%= user.getBio() != null ? user.getBio() : "" %></textarea><br><br>

    <label>Website:</label><br>
    <input type="text" name="website" 
        value="<%= user.getWebsite() != null ? user.getWebsite() : "" %>"><br><br>

    <label>Instagram:</label><br>
    <input type="text" name="instagram" 
        value="<%= user.getInstagram() != null ? user.getInstagram() : "" %>"><br><br>

    <button type="submit">Save</button>

</form>

</body>
</html>