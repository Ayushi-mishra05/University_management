<%
    // Clear all session data
    session.invalidate();
    
    // Redirect to login page
    response.sendRedirect("index.html");
%>