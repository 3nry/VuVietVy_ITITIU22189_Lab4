<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>

<%
    // --- PAGINATION LOGIC (Requirement 7.1) ---
    String pageParam = request.getParameter("page");
    int currentPage = (pageParam != null) ? Integer.parseInt(pageParam) : 1;
    int recordsPerPage = 10;
    int offset = (currentPage - 1) * recordsPerPage;
    
    int totalRecords = 0;
    int totalPages = 0;
    
    String keyword = request.getParameter("keyword");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student List</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            background-color: #f5f5f5;
        }
        h1 { color: #333; }
        
        .message {
            padding: 15px; /* Increased padding */
            margin-bottom: 20px;
            border-radius: 5px;
            border: 1px solid transparent;
            font-weight: bold;
        }
        
        /* NEW: Success/Error Styling (Requirement 7.2a) */
        .success {
            background-color: #d4edda;
            color: #155724;
            border-color: #c3e6cb;
        }
        .success::before {
            content: "✓ "; /* Icon */
            font-weight: bold;
        }
        .error {
            background-color: #f8d7da;
            color: #721c24;
            border-color: #f5c6cb;
        }
         .error::before {
            content: "× "; /* Icon */
            font-weight: bold;
        }

        .btn {
            display: inline-block;
            padding: 10px 20px;
            margin-bottom: 20px;
            background-color: #007bff;
            color: white;
            text-decoration: none;
            border-radius: 5px;
        }
        
        .search-form {
            margin-bottom: 20px;
            padding: 15px;
            background-color: #fff;
            border-radius: 5px;
            border: 1px solid #ddd;
        }
        .search-form input[type="text"] {
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            width: 300px;
            margin-right: 10px;
        }
        .search-form button {
            padding: 10px 15px;
            background-color: #007bff;
            color: white;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }
        .search-form a {
            margin-left: 10px;
            color: #dc3545;
            text-decoration: none;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
            background-color: white;
        }
        th {
            background-color: #007bff;
            color: white;
            padding: 12px;
            text-align: left;
        }
        td {
            padding: 10px;
            border-bottom: 1px solid #ddd;
        }
        tr:hover { background-color: #f8f9fa; }
        .action-link {
            color: #007bff;
            text-decoration: none;
            margin-right: 10px;
        }
        .delete-link { color: #dc3545; }

        /* --- NEW: Responsive Table (Requirement 7.2c) --- */
        .table-responsive {
            overflow-x: auto;
            border-radius: 5px;
            border: 1px solid #ddd;
            margin-bottom: 20px;
        }
        
        /* --- NEW: Pagination Styling --- */
        .pagination {
            margin-top: 20px;
        }
        .pagination a, .pagination strong {
            display: inline-block;
            padding: 8px 12px;
            margin-right: 5px;
            border: 1px solid #ddd;
            background: #fff;
            color: #007bff;
            text-decoration: none;
            border-radius: 4px;
        }
        .pagination strong {
            background: #007bff;
            color: #fff;
            border-color: #007bff;
        }
        .pagination a:hover {
            background: #f4f4f4;
        }

        /* --- NEW: Mobile Layout (Requirement 7.2c) --- */
        @media (max-width: 768px) {
            table {
                font-size: 12px;
            }
            th, td {
                padding: 5px;
            }
            .btn, .search-form button {
                width: 100%;
                box-sizing: border-box;
                text-align: center;
                margin-bottom: 10px;
            }
            .search-form input[type="text"] {
                width: 100%;
                box-sizing: border-box;
                margin-right: 0;
                margin-bottom: 10px;
            }
        }
    </style>
</head>
<body>
    <h1>📚 Student Management System</h1>
    
    <% if (request.getParameter("message") != null) { %>
        <div class="message success">
            <%= request.getParameter("message") %>
        </div>
    <% } %>
    
    <% if (request.getParameter("error") != null) { %>
        <div class="message error">
            <%= request.getParameter("error") %>
        </div>
    <% } %>

    <div class="search-form">
        <form action="list_students.jsp" method="GET">
            <input type="text" name="keyword" placeholder="Search by name or code..." 
                   value="<%= (keyword != null) ? keyword : "" %>">
            <button type="submit">Search</button>
            <a href="list_students.jsp">Clear</a>
        </form>
    </div>
    
    <a href="add_student.jsp" class="btn">➕ Add New Student</a>
    
    <div class="table-responsive">
        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Student Code</th>
                    <th>Full Name</th>
                    <th>Email</th>
                    <th>Major</th>
                    <th>Created At</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
<%
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    PreparedStatement pstmtCount = null; // NEW: Separate statement for count
    ResultSet rsCount = null;
    
    // Store search parameters for count query
    List<String> searchParams = new ArrayList<>();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/student_management",
            "root",
            "Anhang@204"
        );

        // --- NEW: 1. Get TOTAL Record Count (for pagination) ---
        String countSql;
        if (keyword != null && !keyword.isEmpty()) {
            countSql = "SELECT COUNT(*) FROM students WHERE full_name LIKE ? OR student_code LIKE ?";
            pstmtCount = conn.prepareStatement(countSql);
            pstmtCount.setString(1, "%" + keyword + "%");
            pstmtCount.setString(2, "%" + keyword + "%");
        } else {
            countSql = "SELECT COUNT(*) FROM students";
            pstmtCount = conn.prepareStatement(countSql);
        }
        
        rsCount = pstmtCount.executeQuery();
        if (rsCount.next()) {
            totalRecords = rsCount.getInt(1);
        }
        totalPages = (int) Math.ceil((double) totalRecords / recordsPerPage);

        
        // --- NEW: 2. Get Paginated Data ---
        String sql;
        if (keyword != null && !keyword.isEmpty()) {
            // Search query with LIKE and LIMIT
            sql = "SELECT * FROM students WHERE full_name LIKE ? OR student_code LIKE ? ORDER BY id DESC LIMIT ? OFFSET ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, "%" + keyword + "%");
            pstmt.setString(2, "%" + keyword + "%");
            pstmt.setInt(3, recordsPerPage);
            pstmt.setInt(4, offset);
        } else {
            // Normal query with LIMIT
            sql = "SELECT * FROM students ORDER BY id DESC LIMIT ? OFFSET ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, recordsPerPage);
            pstmt.setInt(2, offset);
        }
        
        rs = pstmt.executeQuery();
        
        if (!rs.isBeforeFirst() && totalRecords > 0) {
             // No results on this page, but there are results elsewhere
             out.println("<tr><td colspan='7'>No students found on this page.</td></tr>");
        } else if (totalRecords == 0) {
             // No results at all
             out.println("<tr><td colspan='7'>No students found.</td></tr>");
        }
        
        while (rs.next()) {
            int id = rs.getInt("id");
            String studentCode = rs.getString("student_code");
            String fullName = rs.getString("full_name");
            String email = rs.getString("email");
            String major = rs.getString("major");
            Timestamp createdAt = rs.getTimestamp("created_at");
%>
            <tr>
                <td><%= id %></td>
                <td><%= studentCode %></td>
                <td><%= fullName %></td>
                <td><%= email != null ? email : "N/A" %></td>
                <td><%= major != null ? major : "N/A" %></td>
                <td><%= createdAt %></td>
                <td>
                    <a href="edit_student.jsp?id=<%= id %>" class="action-link">✏️ Edit</a>
                    <a href="delete_student.jsp?id=<%= id %>" 
                       class="action-link delete-link"
                       onclick="return confirm('Are you sure?')">🗑️ Delete</a>
                </td>
            </tr>
<%
        }
    } catch (ClassNotFoundException e) {
        out.println("<tr><td colspan='7'>Error: JDBC Driver not found!</td></tr>");
        e.printStackTrace();
    } catch (SQLException e) {
        out.println("<tr><td colspan='7'>Database Error: " + e.getMessage() + "</td></tr>");
        e.printStackTrace();
    } finally {
        try {
            // NEW: Close all 4 resources
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (rsCount != null) rsCount.close();
            if (pstmtCount != null) pstmtCount.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
            </tbody>
        </table>
    </div> <% if (totalPages > 1) { %>
    <div class="pagination">
        <%-- Previous Link --%>
        <% if (currentPage > 1) { %>
            <a href="list_students.jsp?keyword=<%= (keyword != null ? keyword : "") %>&page=<%= currentPage - 1 %>">Previous</a>
        <% } %>
        
        <%-- Numbered Links --%>
        <% for (int i = 1; i <= totalPages; i++) { %>
            <% if (i == currentPage) { %>
                <strong><%= i %></strong>
            <% } else { %>
                <a href="list_students.jsp?keyword=<%= (keyword != null ? keyword : "") %>&page=<%= i %>"><%= i %></a>
            <% } %>
        <% } %>
        
        <%-- Next Link --%>
        <% if (currentPage < totalPages) { %>
            <a href="list_students.jsp?keyword=<%= (keyword != null ? keyword : "") %>&page=<%= currentPage + 1 %>">Next</a>
        <% } %>
    </div>
    <% } %>


    <script>
        setTimeout(function() {
            var messages = document.querySelectorAll('.message');
            messages.forEach(function(msg) {
                msg.style.display = 'none';
            });
        }, 3000); // 3000 milliseconds = 3 seconds
    </script>
</body>
</html>