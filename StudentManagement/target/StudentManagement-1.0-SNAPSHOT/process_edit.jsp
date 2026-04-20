<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // 1. Get all parameters
    String idParam = request.getParameter("id");
    String fullName = request.getParameter("full_name");
    String email = request.getParameter("email");
    String major = request.getParameter("major");
    
    // --- VALIDATION BLOCK ---
    
    // 2. Required field validation
    if (idParam == null || idParam.trim().isEmpty()) {
        response.sendRedirect("list_students.jsp?error=Invalid student ID");
        return;
    }
    
    if (fullName == null || fullName.trim().isEmpty()) {
        response.sendRedirect("edit_student.jsp?id=" + idParam + "&error=Full Name is required");
        return;
    }

    // 3. MOVED & FIXED: Email Validation (Requirement 6.1)
    // Check only if email is provided (not null and not empty)
    if (email != null && !email.trim().isEmpty()) {
        // Regex pattern from requirements
        String emailPattern = "^[A-Za-z0-9+_.-]+@(.+)$";
        if (!email.trim().matches(emailPattern)) {
            response.sendRedirect("edit_student.jsp?id=" + idParam + "&error=Invalid email format");
            return;
        }
    }
    
    // --- DATABASE LOGIC ---
    // This code only runs if all validation checks above have passed.

    int studentId = 0;
    try {
         // 4. Safely parse the ID *after* checking it's not null/empty
         studentId = Integer.parseInt(idParam.trim());
    } catch (NumberFormatException e) {
        response.sendRedirect("list_students.jsp?error=Invalid ID format");
        return;
    }
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/student_management",
            "root",
            "Anhang@204"
        );
        String sql = "UPDATE students SET full_name = ?, email = ?, major = ? WHERE id = ?";
        pstmt = conn.prepareStatement(sql);
        
        // Use trimmed values for database update
        pstmt.setString(1, fullName.trim());
        
        // Handle optional fields (email/major)
        if (email != null && !email.trim().isEmpty()) {
            pstmt.setString(2, email.trim());
        } else {
            pstmt.setNull(2, java.sql.Types.VARCHAR);
        }
        
        if (major != null && !major.trim().isEmpty()) {
            pstmt.setString(3, major.trim());
        } else {
            pstmt.setNull(3, java.sql.Types.VARCHAR);
        }
        
        pstmt.setInt(4, studentId);
        
        int rowsAffected = pstmt.executeUpdate();
        if (rowsAffected > 0) {
            response.sendRedirect("list_students.jsp?message=Student updated successfully");
        } else {
            // This can happen if the ID was valid but didn't exist in the DB
            response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Update failed (Student not found)");
        }
        
    } catch (Exception e) {
        response.sendRedirect("edit_student.jsp?id=" + studentId + "&error=Error occurred: " + e.getMessage());
        e.printStackTrace();
    } finally {
        try {
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    // The old, incorrect email validation block has been REMOVED from here.
%>