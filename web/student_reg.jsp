<%@ page import="java.sql.*" %>
<%
    // Get form inputs
    String fullname = request.getParameter("fullname");
    String parentname = request.getParameter("parentname");
    String phone = request.getParameter("phone");
    String email = request.getParameter("email");
    String address = request.getParameter("address");
    String studentid = request.getParameter("studentid");
    String program = request.getParameter("program");
    String semester = request.getParameter("semester");
    String batch = request.getParameter("batch");
    String classteacher = request.getParameter("classteacher");
    String hostelregistered = request.getParameter("hostelregistered");
    String hostelnumber = request.getParameter("hostelnumber");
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
        
        String sql = "INSERT INTO student_registration (studentid, fullname, parentname, phone, email, address, program, semester, batch, classteacher, hostelregistered, hostelnumber, password) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        ps = con.prepareStatement(sql);
        ps.setString(1, studentid);
        ps.setString(2, fullname);
        ps.setString(3, parentname);
        ps.setString(4, phone);
        ps.setString(5, email);
        ps.setString(6, address);
        ps.setString(7, program);
        ps.setString(8, semester);
        ps.setString(9, batch);
        ps.setString(10, classteacher);
        ps.setString(11, hostelregistered);
        ps.setString(12, hostelnumber);
        ps.setString(13, password);
        
        int result = ps.executeUpdate();
        
        if (result > 0) {
            out.println("<h2 style='color:green;'>Student Registered Successfully!</h2>");
            out.println("<a href='student_login.html'>Go to Login</a>");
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