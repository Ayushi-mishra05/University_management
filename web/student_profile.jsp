<%@ page import="java.sql.*" %>
<%
    // Check if user is logged in
    String studentid = (String) session.getAttribute("studentid");
    
    if(studentid == null) {
        // Not logged in, redirect to login page
        response.sendRedirect("student_login.html");
        return;
    }
    
    // Fetch complete student details from database
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    
    String fullname = "";
    String parentname = "";
    String phone = "";
    String email = "";
    String address = "";
    String program = "";
    String semester = "";
    String batch = "";
    String classteacher = "";
    String hostelregistered = "";
    String hostelnumber = "";
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/silicon_university",
            "root",
            "Root@1234"
        );
        
        String sql = "SELECT * FROM student_registration WHERE studentid = ?";
        stmt = conn.prepareStatement(sql);
        stmt.setString(1, studentid);
        
        rs = stmt.executeQuery();
        
        if(rs.next()) {
            fullname = rs.getString("fullname");
            parentname = rs.getString("parentname");
            phone = rs.getString("phone");
            email = rs.getString("email");
            address = rs.getString("address");
            program = rs.getString("program");
            semester = rs.getString("semester");
            batch = rs.getString("batch");
            classteacher = rs.getString("classteacher");
            hostelregistered = rs.getString("hostelregistered");
            hostelnumber = rs.getString("hostelnumber");
        }
    } catch(Exception e) {
        out.println("Error: " + e.getMessage());
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception ignored){}
        try { if(stmt != null) stmt.close(); } catch(Exception ignored){}
        try { if(conn != null) conn.close(); } catch(Exception ignored){}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Student Profile</title>

<!-- ICONS -->
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<style>

/* GLOBAL */
body {
    margin: 0;
    font-family: Arial, sans-serif;
    background: #0f192b;
    color: white;
}

/* ---------------- SIDEBAR ---------------- */
.sidebar {
    width: 250px;
    height: 100vh;
    background: #0c1523;
    padding: 25px 20px;
    box-sizing: border-box;
    position: fixed;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
}

/* Logo */
.logo {
    font-size: 22px;
    font-weight: 600;
    margin-bottom: 35px;
    display: flex;
    align-items: center;
    gap: 12px;
    color: #e8f1ff;
}

.logo-img {
    width: 50px;
    height: 50px;
    background: #fff;
    border-radius: 5px;
}

/* Menu items */
.menu-item {
    display: flex;
    align-items: center;
    gap: 12px;
    font-size: 16px;
    padding: 12px 14px;
    margin-bottom: 12px;
    color: #c9d4e3;
    border-radius: 8px;
    cursor: pointer;
    text-decoration: none;
}

.menu-item:hover {
    background: #1b2a41;
}

.active {
    background: #0b84d4;
    color: white !important;
}

.menu-item i {
    font-size: 18px;
}

/* Logout */
.logout {
    display: flex;
    align-items: center;
    gap: 10px;
    color: #c9d4e3;
    font-size: 16px;
    cursor: pointer;
    padding: 10px;
}

.logout:hover {
    background: #1b2a41;
    border-radius: 8px;
    color: white;
}

/* ---------------- CONTENT ---------------- */
.content {
    margin-left: 260px;
    padding: 40px;
}

h1 {
    font-size: 32px;
    margin-bottom: 25px;
}

/* ---------------- PROFILE CARD ---------------- */
.profile-card {
    background: #152238;
    padding: 30px;
    width: 85%;
    border-radius: 12px;
    border: 1px solid #1e2d47;
}

/* Header with photo + name */
.profile-header {
    display: flex;
    align-items: center;
    gap: 20px;
    margin-bottom: 25px;
}

.profile-header img {
    width: 110px;
    height: 110px;
    border-radius: 50%;
    object-fit: cover;
    border: 3px solid #1f3b5b;
}

.profile-header h2 {
    margin: 0;
    font-size: 26px;
}

.profile-header p {
    margin: 5px 0 0;
    color: #c7d4e6;
}

/* Section titles */
.section-title {
    font-size: 20px;
    margin-top: 25px;
    margin-bottom: 12px;
    color: #9bb3d6;
    border-left: 4px solid #0b84d4;
    padding-left: 10px;
}

/* Info layout */
.info-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 25px 40px;
}

.info-box {
    background: #1b2a41;
    padding: 15px;
    border-radius: 8px;
    border: 1px solid #22375a;
}

.info-label {
    color: #9bb3d6;
    font-size: 15px;
    margin-bottom: 5px;
}

.info-value {
    font-size: 18px;
}

/* Responsive */
@media(max-width: 768px) {
    .content {
        margin-left: 0;
        padding: 20px;
    }
    .sidebar {
        width: 100%;
        height: auto;
        position: relative;
        flex-direction: row;
    }
    .info-grid {
        grid-template-columns: 1fr;
    }
    .profile-card {
        width: 100%;
    }
}

</style>
</head>
<body>

<!-- SIDEBAR -->
<div class="sidebar">
    <div>
        <div class="logo">
            <img src="./images/LOGO.png" class="logo-img">
            Silicon University
        </div>

        <a href="student_profile.jsp" class="menu-item active">
            <i class="fa-solid fa-house"></i> Home
        </a>

        <a href="attendance.jsp" class="menu-item">
            <i class="fa-solid fa-circle-check"></i> Attendance
        </a>

        <a href="results.jsp" class="menu-item">
            <i class="fa-solid fa-chart-simple"></i> Result
        </a>
    </div>

    <div class="logout" onclick="logout()">
        <i class="fa-solid fa-right-from-bracket"></i> Logout
    </div>
</div>

<!-- CONTENT -->
<div class="content">
    <h1>Student Profile</h1>

    <div class="profile-card">

        <!-- HEADER -->
        <div class="profile-header">
            <i class="fa-solid fa-circle-user" style="font-size:110px; color:#3fa2ff;"></i>
            <div>
                <h2><%= fullname %></h2>
                <p>STUDENT ID: <%= studentid %></p>
            </div>
        </div>

        <!-- PERSONAL DETAILS -->
        <h2 class="section-title">Personal Details</h2>
        <div class="info-grid">

            <div class="info-box">
                <p class="info-label">Full Name</p>
                <p class="info-value"><%= fullname %></p>
            </div>

            <div class="info-box">
                <p class="info-label">Parent's Name</p>
                <p class="info-value"><%= parentname %></p>
            </div>

            <div class="info-box">
                <p class="info-label">Phone Number</p>
                <p class="info-value"><%= phone %></p>
            </div>

            <div class="info-box">
                <p class="info-label">Address</p>
                <p class="info-value"><%= address %></p>
            </div>

        </div>

        <!-- ACADEMIC DETAILS -->
        <h2 class="section-title">Academic Details</h2>
        <div class="info-grid">

            <div class="info-box">
                <p class="info-label">Program</p>
                <p class="info-value"><%= program %></p>
            </div>

            <div class="info-box">
                <p class="info-label">Semester</p>
                <p class="info-value"><%= semester %>th</p>
            </div>

            <div class="info-box">
                <p class="info-label">Batch</p>
                <p class="info-value"><%= batch %></p>
            </div>

            <div class="info-box">
                <p class="info-label">Email ID</p>
                <p class="info-value"><%= email %></p>
            </div>

            <div class="info-box">
                <p class="info-label">Class Teacher</p>
                <p class="info-value"><%= classteacher %></p>
            </div>

            <div class="info-box">
                <p class="info-label">Student ID</p>
                <p class="info-value"><%= studentid %></p>
            </div>

        </div>

        <!-- HOSTEL DETAILS -->
        <h2 class="section-title">Hostel Details</h2>
        <div class="info-grid">

            <div class="info-box">
                <p class="info-label">Hostel Registered</p>
                <p class="info-value"><%= hostelregistered.equalsIgnoreCase("yes") ? "Yes" : "No" %></p>
            </div>

            <div class="info-box">
                <p class="info-label">Hostel Number</p>
                <p class="info-value"><%= hostelnumber != null && !hostelnumber.isEmpty() ? hostelnumber : "N/A" %></p>
            </div>

        </div>

    </div>
</div>

<script>
function logout() {
    if(confirm('Are you sure you want to logout?')) {
        window.location.href = 'logout.jsp';
    }
}
</script>

</body>
</html>