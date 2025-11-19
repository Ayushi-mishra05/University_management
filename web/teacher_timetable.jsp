
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
    // Check if user is logged in
    String teacher_id = (String) session.getAttribute("teacher_id");
    
    if(teacher_id == null) {
        response.sendRedirect("teacher_login.html");
        return;
    }
    
    // Fetch timetable data
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    
    // Map to store timetable: day -> time_slot -> data
    Map timetable = new LinkedHashMap();
    List timeSlots = new ArrayList();
    List days = Arrays.asList(new String[]{"MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY"});
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/silicon_university",
            "root",
            "Root@1234"
        );
        
        String sql = "SELECT day_of_week, time_slot, subject, class_section, is_lunch " +
                     "FROM teacher_timetable WHERE teacher_id = ? ORDER BY id";
        stmt = conn.prepareStatement(sql);
        stmt.setString(1, teacher_id);
        rs = stmt.executeQuery();
        
        while(rs.next()) {
            String day = rs.getString("day_of_week");
            String timeSlot = rs.getString("time_slot");
            String subject = rs.getString("subject");
            String classSection = rs.getString("class_section");
            boolean isLunch = rs.getBoolean("is_lunch");
            
            // Add time slot if not already in list
            if(!timeSlots.contains(timeSlot)) {
                timeSlots.add(timeSlot);
            }
            
            // Initialize maps if needed
            if(!timetable.containsKey(day)) {
                timetable.put(day, new LinkedHashMap());
            }
            
            Map slotData = new HashMap();
            slotData.put("subject", subject != null ? subject : "");
            slotData.put("class_section", classSection != null ? classSection : "");
            slotData.put("is_lunch", String.valueOf(isLunch));
            
            Map dayMap = (Map) timetable.get(day);
            dayMap.put(timeSlot, slotData);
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
<title>Weekly Time Table</title>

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
    padding: 18px;
    border-top: 1px solid #25384f;
}

.lunch {
    background: #2c3f55;
    font-weight: bold;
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
            <a href="teacher_timetable.jsp" class="menu-item active"><i class="fa-solid fa-calendar-days"></i> Time Table</a>
            <a href="teacher_subjects.jsp" class="menu-item"><i class="fa-solid fa-book"></i> Subjects</a>
        </div>
    </div>

    <div class="logout" onclick="logout()">
        <i class="fa-solid fa-right-from-bracket"></i> Logout
    </div>
</div>

<!-- ---------------- CONTENT ---------------- -->
<div class="content">

    <h1>Weekly Time Table</h1>

    <div class="timetable">
        <table>
            <tr>
                <th>TIME SLOT</th>
                <% 
                for(int d = 0; d < days.size(); d++) {
                    String day = (String) days.get(d);
                %>
                    <th><%= day %></th>
                <% } %>
            </tr>

            <% 
            for(int t = 0; t < timeSlots.size(); t++) {
                String timeSlot = (String) timeSlots.get(t);
            %>
            <tr>
                <td><%= timeSlot %></td>
                <% 
                boolean isLunchRow = false;
                for(int d = 0; d < days.size(); d++) {
                    String day = (String) days.get(d);
                    Map slotData = null;
                    if(timetable.containsKey(day)) {
                        Map dayMap = (Map) timetable.get(day);
                        if(dayMap.containsKey(timeSlot)) {
                            slotData = (Map) dayMap.get(timeSlot);
                        }
                    }
                    
                    if(slotData != null && "true".equals(slotData.get("is_lunch"))) {
                        isLunchRow = true;
                        break;
                    }
                }
                
                for(int d = 0; d < days.size(); d++) {
                    String day = (String) days.get(d);
                    Map slotData = null;
                    if(timetable.containsKey(day)) {
                        Map dayMap = (Map) timetable.get(day);
                        if(dayMap.containsKey(timeSlot)) {
                            slotData = (Map) dayMap.get(timeSlot);
                        }
                    }
                    
                    String tdClass = (slotData != null && "true".equals(slotData.get("is_lunch"))) ? "lunch" : "";
                    
                    if(slotData != null && "true".equals(slotData.get("is_lunch"))) {
                %>
                    <td class="<%= tdClass %>"><%= slotData.get("subject") %></td>
                <%
                    } else if(slotData != null && slotData.get("subject") != null && !((String)slotData.get("subject")).isEmpty()) {
                %>
                    <td class="<%= tdClass %>">
                        <%= slotData.get("subject") %>
                        <% if(slotData.get("class_section") != null && !((String)slotData.get("class_section")).isEmpty()) { %>
                            <br>(<%= slotData.get("class_section") %>)
                        <% } %>
                    </td>
                <%
                    } else {
                %>
                    <td class="<%= tdClass %>">—</td>
                <%
                    }
                }
                %>
            </tr>
            <% } %>

        </table>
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