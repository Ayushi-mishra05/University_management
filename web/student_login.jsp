<%@ page import="java.sql.*" %>
<%
    String studentid = request.getParameter("studentid");
    String password = request.getParameter("password");
    
    if(studentid == null || password == null){
        out.println("No data received from form!");
    } else {
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/silicon_university",
                "root",
                "Root@1234"
            );
            
            String sql = "SELECT * FROM student_registration WHERE studentid = ? AND password = ?";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, studentid);
            stmt.setString(2, password);
            
            rs = stmt.executeQuery();
            
            if(rs.next()){
                // Store student info in session
                session.setAttribute("studentid", rs.getString("studentid"));
                session.setAttribute("fullname", rs.getString("fullname"));
                session.setAttribute("email", rs.getString("email"));
                session.setAttribute("program", rs.getString("program"));
                session.setAttribute("semester", rs.getString("semester"));
                
                // Redirect to dashboard after success
                response.sendRedirect("student_profile.jsp");
                return;
            } else {
                out.println("<h2 style='color:red;'>Invalid Student ID or Password!</h2>");
                out.println("<a href='student_login.html'>Try Again</a>");
            }
        } catch(Exception e){
            out.println("Error: " + e.getMessage());
        } finally {
            try { if(rs != null) rs.close(); } catch(Exception ignored){}
            try { if(stmt != null) stmt.close(); } catch(Exception ignored){}
            try { if(conn != null) conn.close(); } catch(Exception ignored){}
        }
    }
%>