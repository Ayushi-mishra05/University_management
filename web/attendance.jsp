<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.util.*" %>
<%
    // Check if user is logged in
    String studentid = (String) session.getAttribute("studentid");
    String fullname = (String) session.getAttribute("fullname");
    String semester = (String) session.getAttribute("semester");
    
    if(studentid == null) {
        // Not logged in, redirect to login page
        response.sendRedirect("student_login.html");
        return;
    }
    
    // Fetch attendance data for current semester only
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    
    List<Map<String, Object>> attendanceList = new ArrayList<>();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/silicon_university",
            "root",
            "Root@1234"
        );
        
        // Join attendance with subjects table to get only current semester subjects
        String sql = "SELECT s.subject_name, s.subject_code, a.classes_attended, a.total_classes " +
                     "FROM attendance a " +
                     "JOIN subjects s ON a.subject_id = s.subject_id " +
                     "WHERE a.studentid = ? AND s.semester = ? " +
                     "ORDER BY s.subject_name";
        
        stmt = conn.prepareStatement(sql);
        stmt.setString(1, studentid);
        stmt.setString(2, semester);
        
        rs = stmt.executeQuery();
        
        while(rs.next()) {
            Map<String, Object> record = new HashMap<>();
            record.put("subject", rs.getString("subject_name"));
            record.put("code", rs.getString("subject_code"));
            record.put("attended", rs.getInt("classes_attended"));
            record.put("total", rs.getInt("total_classes"));
            
            // Calculate percentage
            int attended = rs.getInt("classes_attended");
            int total = rs.getInt("total_classes");
            double percentage = (attended * 100.0) / total;
            record.put("percentage", percentage);
            
            attendanceList.add(record);
        }
    } catch(Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception ignored){}
        try { if(stmt != null) stmt.close(); } catch(Exception ignored){}
        try { if(conn != null) conn.close(); } catch(Exception ignored){}
    }
    
    DecimalFormat df = new DecimalFormat("#.##");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Attendance Dashboard</title>

<!-- ICONS -->
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<style>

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

body {
    margin: 0;
    font-family: Arial, sans-serif;
    background: #0f192b;
    color: white;
}

/* ----------------------- SIDEBAR ----------------------- */

.sidebar {
    width: 260px;
    height: 100vh;
    background: #0d1626;
    padding: 25px 20px;
    position: fixed;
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

.sidebar a {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 14px 16px;
    margin: 12px 0;
    color: #c9d3e0;
    font-size: 17px;
    text-decoration: none;
    border-radius: 12px;
    transition: 0.2s ease;
}

.sidebar a:hover {
    background: #173056;
    color: white;
}

.sidebar a.active {
    background: #0287d1;
    color: white;
    box-shadow: 0 0 8px #0287d1aa;
}

.logout {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 14px;
    margin-bottom: 10px;
    color: #c7c7c7;
    font-size: 16px;
    cursor: pointer;
    border-radius: 10px;
}

.logout:hover {
    background: #173056;
    color: white;
}

/* ----------------------- CONTENT ----------------------- */

.content {
    margin-left: 280px;
    padding: 40px;
}

h1 {
    font-size: 32px;
    margin-bottom: 10px;
}

.student-info {
    color: #9bb3d6;
    margin-bottom: 30px;
    font-size: 16px;
}

.semester-badge {
    background: #0287d1;
    color: white;
    padding: 8px 16px;
    border-radius: 20px;
    font-size: 14px;
    display: inline-block;
    margin-left: 10px;
}

.no-data {
    background: #152238;
    padding: 40px;
    text-align: center;
    border-radius: 10px;
    color: #9bb3d6;
}

table {
    width: 100%;
    border-collapse: collapse;
    background: #152238;
    border-radius: 10px;
    overflow: hidden;
}

th, td {
    padding: 20px;
    text-align: left;
}

th {
    background: #1e2d47;
    color: #c7d4e6;
    font-size: 15px;
}

tr:nth-child(even) {
    background: #142033;
}

.subject-code {
    color: #9bb3d6;
    font-size: 13px;
    margin-top: 3px;
}

.progress-bar {
    width: 60%;
    height: 8px;
    background: #22395c;
    border-radius: 4px;
    overflow: hidden;
    display: inline-block;
    margin-right: 10px;
}

.progress {
    height: 100%;
    background: #0287d1;
}

.percentage-text {
    display: inline-block;
    min-width: 50px;
}

.low-attendance {
    color: #ff6b6b;
}

.good-attendance {
    color: #51cf66;
}

/* ----------------------- RESPONSIVE ----------------------- */

@media (max-width: 768px) {
    .sidebar {
        width: 200px;
    }
    .content {
        margin-left: 220px;
    }
}

@media (max-width: 600px) {
    .sidebar {
        position: relative;
        width: 100%;
        height: auto;
        flex-direction: row;
        justify-content: space-between;
    }
    .logo {
        margin-bottom: 0;
    }
    .logout {
        margin-top: 10px;
    }
    .content {
        margin-left: 0;
        padding: 20px;
    }
    table, th, td {
        font-size: 14px;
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

        <a href="student_profile.jsp">
            <i class="fa-solid fa-house"></i>
            Home
        </a>

        <a href="attendance.jsp" class="active">
            <i class="fa-solid fa-circle-check"></i>
            Attendance
        </a>

        <a href="results.jsp">
            <i class="fa-solid fa-chart-simple"></i>
            Result
        </a>
    </div>

    <div class="logout" onclick="logout()">
        <i class="fa-solid fa-right-from-bracket"></i> Logout
    </div>
</div>

<!-- MAIN CONTENT -->
<div class="content">
    <h1>
        Attendance Record
        <span class="semester-badge">Semester <%= semester %></span>
    </h1>
    <p class="student-info">
        <strong><%= fullname %></strong> (ID: <%= studentid %>)
    </p>

    <%
        if(attendanceList.isEmpty()) {
    %>
        <div class="no-data">
            <i class="fa-solid fa-calendar-xmark" style="font-size:60px; color:#22395c; margin-bottom:20px;"></i>
            <h2>No Attendance Records Found</h2>
            <p>No attendance data available for Semester <%= semester %> yet.</p>
        </div>
    <%
        } else {
    %>
    <table>
        <tr>
            <th>SUBJECT</th>
            <th>PERCENTAGE</th>
            <th>CLASSES ATTENDED</th>
        </tr>

        <%
            for(Map<String, Object> record : attendanceList) {
                String subject = (String) record.get("subject");
                String code = (String) record.get("code");
                int attended = (Integer) record.get("attended");
                int total = (Integer) record.get("total");
                double percentage = (Double) record.get("percentage");
                
                String percentageStr = df.format(percentage);
                String attendanceClass = percentage < 75 ? "low-attendance" : "good-attendance";
        %>
        <tr>
            <td>
                <div><%= subject %></div>
                <div class="subject-code"><%= code %></div>
            </td>
            <td>
                <div class="progress-bar">
                    <div class="progress" style="width: <%= percentage %>%;"></div>
                </div>
                <span class="percentage-text <%= attendanceClass %>"><%= percentageStr %>%</span>
            </td>
            <td><%= attended %> / <%= total %></td>
        </tr>
        <%
            }
        %>
    </table>
    <%
        }
    %>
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