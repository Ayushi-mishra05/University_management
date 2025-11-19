<%@ page import="java.sql.*" %>
<%
    String teacherid = request.getParameter("teacherid");
    String password = request.getParameter("password");
    
    if(teacherid == null || password == null){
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
            
            String sql = "SELECT * FROM teacher_registration WHERE teacher_id = ? AND password = ?";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, teacherid);
            stmt.setString(2, password);
            
            rs = stmt.executeQuery();
            
            if(rs.next()){
                // Store teacher info in session
                session.setAttribute("teacher_id", rs.getString("teacher_id"));
                session.setAttribute("fullname", rs.getString("fullname"));
                session.setAttribute("email", rs.getString("email"));
                session.setAttribute("department", rs.getString("department"));
                
                // Redirect to dashboard after success
                response.sendRedirect("teacher_profile.jsp");
                return;
            } else {
                out.println("<h2 style='color:red;'>Invalid Teacher ID or Password!</h2>");
                out.println("<a href='teacher_login.html'>Try Again</a>");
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