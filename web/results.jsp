<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
    // Check if user is logged in
    String studentid = (String) session.getAttribute("studentid");
    
    if(studentid == null) {
        response.sendRedirect("student_login.html");
        return;
    }
    
    String studentSemester = (String) session.getAttribute("semester");
    
    // Fetch results from database
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    
    // Map to store results by semester
    Map<Integer, List<Map<String, String>>> semesterResults = new TreeMap<>();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/silicon_university",
            "root",
            "Root@1234"
        );
        
        String sql =
                    "SELECT r.id, r.studentid, r.subject_id, r.marks_obtained, r.total_marks, "
                  + "s.semester, s.subject_name, "
                  + "gs.grade, gs.grade_point "
                  + "FROM results r "
                  + "JOIN subjects s ON r.subject_id = s.subject_id "
                  + "JOIN grade_scale gs ON (r.marks_obtained / r.total_marks) * 100 "
                  + "BETWEEN gs.min_percentage AND gs.max_percentage "
                  + "WHERE r.studentid = ? "
                  + "ORDER BY s.semester, s.subject_name";

        
        stmt = conn.prepareStatement(sql);
        stmt.setString(1, studentid);
        rs = stmt.executeQuery();
        
        while(rs.next()) {
            int semester = rs.getInt("semester");
            
            Map<String, String> result = new HashMap<>();
            result.put("subject_name", rs.getString("subject_name"));
            result.put("grade", rs.getString("grade"));
            result.put("marks", rs.getString("marks_obtained"));
            result.put("total", rs.getString("total_marks"));
            result.put("grade_point", rs.getString("grade_point"));
            
            if(!semesterResults.containsKey(semester)) {
                semesterResults.put(semester, new ArrayList<Map<String, String>>());
            }
            semesterResults.get(semester).add(result);
        }
        
    } catch(Exception e) {
        out.println("<div style='color:red; padding:20px;'>Error: " + e.getMessage() + "</div>");
        e.printStackTrace();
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
    <title>Result Page</title>

    <!-- ICONS -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

    <style>
        body {
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
            background: #0f192b;
            color: white;
            display: flex;
        }

        /* SIDEBAR */
        .sidebar {
            width: 250px;
            height: 100vh;
            background: #0c1523;
            padding: 25px 20px;
            box-sizing: border-box;
            position: fixed;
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

        .menu-item {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 16px;
            padding: 12px 15px;
            margin-bottom: 10px;
            color: #dce6ff;
            border-radius: 8px;
            cursor: pointer;
            text-decoration: none;
        }

        .menu-item i {
            font-size: 18px;
        }

        .menu-item:hover {
            background: #1b2a41;
        }

        /* ACTIVE TAB */
        .active {
            background: #0b84d4;
            color: white !important;
        }

        /* CONTENT AREA */
        .content {
            margin-left: 260px;
            padding: 40px;
            width: calc(100% - 260px);
        }

        h1 {
            font-size: 32px;
            margin-bottom: 25px;
            color: #e8f0ff;
        }

        .semester-box {
            background: #152238;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
        }

        .semester-box h2 {
            margin: 0 0 15px 0;
            font-size: 22px;
            color: #8ab4f8;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: #1a2d45;
            border-radius: 8px;
            overflow: hidden;
            margin-bottom: 10px;
        }

        th,
        td {
            padding: 14px;
            text-align: left;
        }

        th {
            background: #1f3b5b;
            font-size: 15px;
            color: #d0e0f5;
        }

        tr:nth-child(even) {
            background: #16273d;
        }

        /* LOGOUT */
        .logout {
            position: absolute;
            bottom: 30px;
            left: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
            color: #d0e0f5;
            cursor: pointer;
            font-size: 16px;
        }

        .logout i {
            font-size: 18px;
        }

        /* No Results */
        .no-results {
            text-align: center;
            padding: 40px;
            color: #9bb3d6;
            font-size: 18px;
        }
    </style>
</head>

<body>

    <!-- SIDEBAR -->
    <div class="sidebar">

        <div class="logo">
            <img src="./images/LOGO.png" class="logo-img">
            Silicon University
        </div>

        <a href="student_profile.jsp" class="menu-item">
            <i class="fa-solid fa-house"></i> Home
        </a>

        <a href="attendance.jsp" class="menu-item">
            <i class="fa-solid fa-circle-check"></i> Attendance
        </a>

        <a href="results.jsp" class="menu-item active">
            <i class="fa-solid fa-chart-simple"></i> Result
        </a>

        <div class="logout" onclick="logout()">
            <i class="fa-solid fa-right-from-bracket"></i> Logout
        </div>

    </div>

    <!-- CONTENT AREA -->
    <div class="content">
        <h1>Result Summary</h1>

        <!-- Semester Dropdown -->
        <div style="margin-bottom: 25px;">
            <label for="semesterSelect" style="font-size:18px; margin-right:10px;">Select Semester:</label>
            <select id="semesterSelect"
                style="padding:10px; border-radius:8px; background:#1a2d45; color:white; border:none;">
                <option value="all">All Semesters</option>
                <% for(Integer sem : semesterResults.keySet()) { %>
                    <option value="<%= sem %>">Semester <%= sem %></option>
                <% } %>
            </select>
        </div>

        <% if(semesterResults.isEmpty()) { %>
            <div class="no-results">
                <p>No results available yet.</p>
            </div>
        <% } else { %>
            
            <% for(Map.Entry<Integer, List<Map<String, String>>> entry : semesterResults.entrySet()) { 
                int semester = entry.getKey();
                List<Map<String, String>> results = entry.getValue();
            %>
            
            <!-- Semester Box -->
            <div class="semester-box" data-semester="<%= semester %>">
                <h2>Semester <%= semester %></h2>
                <table>
                    <tr>
                        <th>Subject</th>
                        <th>Marks</th>
                        <th>Grade</th>
                        <th>Grade Point</th>
                    </tr>
                    <% for(Map<String, String> result : results) { %>
                    <tr>
                        <td><%= result.get("subject_name") %></td>
                        <td><%= result.get("marks") %> / <%= result.get("total") %></td>
                        <td><%= result.get("grade") %></td>
                        <td><%= result.get("grade_point") %></td>
                    </tr>
                    <% } %>
                </table>
            </div>
            
            <% } %>
            
        <% } %>

    </div>

    <script>
        function logout() {
            if(confirm('Are you sure you want to logout?')) {
                window.location.href = 'logout.jsp';
            }
        }

        // Semester Filter
        const select = document.getElementById("semesterSelect");
        const semesterBoxes = document.querySelectorAll(".semester-box");

        select.addEventListener("change", function() {
            const value = this.value;
            
            if(value === "all") {
                semesterBoxes.forEach(box => box.style.display = "block");
            } else {
                semesterBoxes.forEach(box => {
                    if(box.getAttribute("data-semester") === value) {
                        box.style.display = "block";
                    } else {
                        box.style.display = "none";
                    }
                });
            }
        });
    </script>

</body>

</html>