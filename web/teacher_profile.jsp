<%@ page import="java.sql.*" %>
<%
    // Check if user is logged in
    String teacher_id = (String) session.getAttribute("teacher_id");
    
    if(teacher_id == null) {
        // Not logged in, redirect to login page
        response.sendRedirect("teacher_login.html");
        return;
    }
    
    // Fetch complete teacher details from database
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    
    String fullname = "";
    String email = "";
    String phone = "";
    String department = "";
    String designation = "";
    String qualification = "";
    String experience = "";
    String officehours = "";
    String research_interests = "";
    String publications = "";
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/silicon_university",
            "root",
            "Root@1234"
        );
        
        String sql = "SELECT * FROM teacher_registration WHERE teacher_id = ?";
        stmt = conn.prepareStatement(sql);
        stmt.setString(1, teacher_id);
        
        rs = stmt.executeQuery();
        
        if(rs.next()) {
            fullname = rs.getString("fullname");
            email = rs.getString("email");
            phone = rs.getString("phone");
            department = rs.getString("department");
            designation = rs.getString("designation");
            qualification = rs.getString("qualification");
            experience = rs.getString("experience");
            officehours = rs.getString("officehours");
            research_interests = rs.getString("research_interests");
            publications = rs.getString("publications");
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
<title>Teacher Profile</title>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<style>

/* ----------------- BASIC PAGE STYLE ----------------- */

body {
    margin: 0;
    font-family: Arial, sans-serif;
    background: #0f192b;
    color: white;
    display: flex;
}

/* ----------------- SIDEBAR ----------------- */

.sidebar {
    width: 250px;
    height: 100vh;
    background: #0c1523;
    padding: 20px;
    box-sizing: border-box;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
}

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

.menu {
    display: flex;
    flex-direction: column;
    gap: 10px;
}

.menu-item {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 12px;
    border-radius: 10px;
    color: #b9c9f2;
    cursor: pointer;
}

.menu-item:hover {
    background: #1c2c43;
}

.active {
    background: #0b81d1;
    color: white !important;
}

.logout {
    display: flex;
    align-items: center;
    gap: 10px;
    color: #c9d7f5;
    cursor: pointer;
    margin-bottom: 10px;
}

/* ----------------- MAIN CONTENT ----------------- */

.content {
    padding: 40px;
    width: 100%;
}

h1 {
    font-size: 32px;
    margin-bottom: 25px;
}

/* Profile Card */

.profile-card {
    background: #132236;
    padding: 30px;
    border-radius: 12px;
    width: 75%;
}

.profile-top {
    display: flex;
    gap: 25px;
    align-items: center;
}

.profile-img {
    width: 120px;
    height: 120px;
    border-radius: 50%;
    object-fit: cover;
}

.name {
    font-size: 26px;
    font-weight: bold;
}

.title {
    color: #b5c7e8;
    font-size: 16px;
    margin-top: 4px;
}

.separator {
    border: none;
    border-top: 1px solid #3c4d66;
    margin: 20px 0;
}

.info-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 25px;
}

.info-box {
    margin-bottom: 10px;
}

.label {
    font-size: 15px;
    color: #8ea6c9;
}

.value {
    font-size: 16px;
    margin-top: 3px;
}

/* ----------------- RESPONSIVE ----------------- */

@media (max-width: 900px) {
    body {
        flex-direction: column;
    }

    .sidebar {
        width: 100%;
        height: auto;
        flex-direction: row;
        justify-content: space-between;
        padding: 15px;
    }

    .menu {
        flex-direction: row;
    }

    .content {
        margin-top: 120px;
    }

    .profile-card {
        width: 100%;
    }

    .info-grid {
        grid-template-columns: 1fr;
    }
}

</style>
</head>
<body>

<!-- ----------------- SIDEBAR ----------------- -->
<div class="sidebar">

    <div>
        <div class="logo">
            <img src="./images/LOGO.png" class="logo-img">
            Silicon University
        </div>

        <div class="menu">
            <div class="menu-item active"><i class="fa-solid fa-user"></i> Profile</div>
            <a href="teacher_timetable.jsp" class="menu-item"><i class="fa-solid fa-calendar-days"></i> Time Table</a>
            <a href="teacher_subjects.jsp" class="menu-item"><i class="fa-solid fa-book"></i> Subjects</a>
        </div>
    </div>

    <div class="logout" onclick="logout()">
        <i class="fa-solid fa-right-from-bracket"></i> Logout
    </div>
</div>

<!-- ----------------- MAIN CONTENT ----------------- -->
<div class="content">

    <h1>Teacher Profile</h1>

    <div class="profile-card">

        <!-- Top section: Image + Name -->
        <div class="profile-top">
            <i class="fa-solid fa-circle-user" style="font-size:120px; color:#3fa2ff;"></i>
            <div>
                <div class="name"><%= fullname %></div>
                <div class="title"><%= designation %>, <%= department %></div>
            </div>
        </div>

        <hr class="separator">

        <!-- Details Grid -->
        <div class="info-grid">

            <div class="info-box">
                <div class="label">Teacher ID</div>
                <div class="value"><%= teacher_id %></div>
            </div>

            <div class="info-box">
                <div class="label">Email</div>
                <div class="value"><%= email %></div>
            </div>

            <div class="info-box">
                <div class="label">Phone</div>
                <div class="value"><%= phone %></div>
            </div>

            <div class="info-box">
                <div class="label">Department</div>
                <div class="value"><%= department %></div>
            </div>

            <div class="info-box">
                <div class="label">Designation</div>
                <div class="value"><%= designation %></div>
            </div>

            <div class="info-box">
                <div class="label">Qualification</div>
                <div class="value"><%= qualification %></div>
            </div>

            <div class="info-box">
                <div class="label">Experience</div>
                <div class="value"><%= experience %></div>
            </div>

            <div class="info-box">
                <div class="label">Office Hours</div>
                <div class="value"><%= officehours %></div>
            </div>

            <div class="info-box">
                <div class="label">Research Interests</div>
                <div class="value"><%= research_interests %></div>
            </div>

            <div class="info-box">
                <div class="label">Publications</div>
                <div class="value"><%= publications %></div>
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