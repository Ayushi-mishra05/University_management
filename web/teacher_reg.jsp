<%@ page import="java.sql.*" %>
<%
    // Get form inputs
    String teacher_id = request.getParameter("teacherid");
    String fullname = request.getParameter("fullname");
    String email = request.getParameter("email");
    String phone = request.getParameter("phone");
    String department = request.getParameter("department");
    String designation = request.getParameter("designation");
    String qualification = request.getParameter("qualification");
    String experience = request.getParameter("experience");
    String officehours = request.getParameter("officehours");
    String research_interests = request.getParameter("researchinterests");
    String publications = request.getParameter("publications");
    String password = request.getParameter("password");
    
    // DB connection details
    String url = "jdbc:mysql://localhost:3306/silicon_university";
    String user = "root";
    String pass = "Root@1234";   // enter your MySQL password if you have
    
    Connection con = null;
    PreparedStatement ps = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(url, user, pass);
        
        String sql = "INSERT INTO teacher_registration (teacher_id, fullname, email, phone, department, designation, qualification, experience, officehours, research_interests, publications, password) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        ps = con.prepareStatement(sql);
        ps.setString(1, teacher_id);
        ps.setString(2, fullname);
        ps.setString(3, email);
        ps.setString(4, phone);
        ps.setString(5, department);
        ps.setString(6, designation);
        ps.setString(7, qualification);
        ps.setString(8, experience);
        ps.setString(9, officehours);
        ps.setString(10, research_interests);
        ps.setString(11, publications);
        ps.setString(12, password);
        
        int result = ps.executeUpdate();
        
        if (result > 0) {
            out.println("<h2 style='color:green;'>Teacher Registered Successfully!</h2>");
            out.println("<a href='teacher_login.html'>Go to Login</a>");
        } else {
            out.println("<h2 style='color:red;'>Registration Failed!</h2>");
        }
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    } finally {
        if (ps != null) ps.close();
        if (con != null) con.close();
    }
%>
