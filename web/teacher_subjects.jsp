<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
    // Check if user is logged in
    String teacher_id = (String) session.getAttribute("teacher_id");
    
    if(teacher_id == null) {
        response.sendRedirect("teacher_login.html");
        return;
    }
    
    // Fetch subjects grouped by semester
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    
    // Map to store subjects: semester -> list of subjects
    Map subjectsBySemester = new LinkedHashMap();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/silicon_university",
            "root",
            "Root@1234"
        );
        
        String sql = "SELECT subject_code, subject_name, class_section, semester " +
                     "FROM teacher_subjects WHERE teacher_id = ? ORDER BY semester, subject_code";
        stmt = conn.prepareStatement(sql);
        stmt.setString(1, teacher_id);
        rs = stmt.executeQuery();
        
        while(rs.next()) {
            String semester = rs.getString("semester");
            String subjectCode = rs.getString("subject_code");
            String subjectName = rs.getString("subject_name");
            String classSection = rs.getString("class_section");
            
            // Initialize list if semester doesn't exist
            if(!subjectsBySemester.containsKey(semester)) {
                subjectsBySemester.put(semester, new ArrayList());
            }
            
            Map subject = new HashMap();
            subject.put("code", subjectCode);
            subject.put("name", subjectName);
            subject.put("class_section", classSection);
            
            List semesterList = (List) subjectsBySemester.get(semester);
            semesterList.add(subject);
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
<title>Allocated Subjects - Silicon University</title>

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<style>

/* ---------------- PAGE BASE ---------------- */
body {
    margin: 0;
    font-family: Arial, sans-serif;
    background: #0f192b;
    display: flex;
    color: white;
}

/* ---------------- SIDEBAR ---------------- */
.sidebar {
    width: 250px;
    height: 100vh;
    background: #0c1523;
    padding: 20px;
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
    gap: 12px;
}

.menu-item {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 12px;
    color: #b9c9f2;
    border-radius: 10px;
    cursor: pointer;
    text-decoration: none;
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
}

/* ---------------- CONTENT ---------------- */
.content {
    padding: 40px;
    width: 100%;
}

h1 {
    font-size: 32px;
    margin-bottom: 25px;
}

/* ---------------- TABLE ---------------- */

.timetable {
    width: 90%;
    background: #132236;
    border-radius: 12px;
    overflow: hidden;
}

table {
    width: 100%;
    border-collapse: collapse;
    text-align: center;
    color: #d1e1ff;
}

th {
    background: #1f324b;
    padding: 15px;
    font-size: 14px;
    letter-spacing: 1px;
}

td {
    padding: 14px;
    border-top: 1px solid #25384f;
}

/* ---------------- RESPONSIVE ---------------- */
@media (max-width: 900px) {
    body {
        flex-direction: column;
    }

    .sidebar {
        width: 100%;
        height: auto;
        flex-direction: row;
        justify-content: space-between;
    }

    .menu {
        flex-direction: row;
    }

    .content {
        margin-top: 120px;
    }

    .timetable {
        width: 100%;
    }
}
</style>
</head>
<body>

<!-- ---------------- SIDEBAR ---------------- -->
<div class="sidebar">
    <div>
        <div class="logo">
            <img src="./images/LOGO.png" class="logo-img">
            Silicon University
        </div>

        <div class="menu">
            <a href="teacher_profile.jsp" class="menu-item"><i class="fa-solid fa-user"></i> Profile</a>
            <a href="teacher_timetable.jsp" class="menu-item"><i class="fa-solid fa-calendar-days"></i> Time Table</a>
            <a href="teacher_subjects.jsp" class="menu-item active"><i class="fa-solid fa-book"></i> Subjects</a>
        </div>
    </div>

    <div class="logout" onclick="logout()">
        <i class="fa-solid fa-right-from-bracket"></i> Logout
    </div>
</div>

<!-- ---------------- CONTENT ---------------- -->
<div class="content">

    <h1>Allocated Subjects</h1>

    <div class="timetable" style="padding: 25px;">

        <% 
        if(subjectsBySemester.isEmpty()) {
        %>
            <p style="text-align: center; color: #7ab4ff;">No subjects allocated yet.</p>
        <%
        } else {
            Set semesterSet = subjectsBySemester.keySet();
            Iterator semesterIterator = semesterSet.iterator();
            String firstSemester = semesterIterator.hasNext() ? (String) semesterIterator.next() : "";
            
            Set entrySet = subjectsBySemester.entrySet();
            Iterator iterator = entrySet.iterator();
            
            while(iterator.hasNext()) {
                Map.Entry entry = (Map.Entry) iterator.next();
                String semester = (String) entry.getKey();
                List subjects = (List) entry.getValue();
        %>
                <h2 style="color:#7ab4ff; margin-top: <%= semester.equals(firstSemester) ? "0" : "30px" %>;">
                    Semester <%= semester %>
                </h2>
                <table>
                    <tr>
                        <th>Subject Code</th>
                        <th>Subject Name</th>
                        <th>Class / Section</th>
                    </tr>
                    <% 
                    for(int i = 0; i < subjects.size(); i++) {
                        Map subject = (Map) subjects.get(i);
                    %>
                    <tr>
                        <td><%= subject.get("code") %></td>
                        <td><%= subject.get("name") %></td>
                        <td><%= subject.get("class_section") %></td>
                    </tr>
                    <% } %>
                </table>
        <%
            }
        }
        %>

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