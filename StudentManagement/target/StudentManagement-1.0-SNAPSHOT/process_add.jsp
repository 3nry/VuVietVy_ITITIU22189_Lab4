<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // 1. Get all parameters and trim whitespace
    String studentCode = request.getParameter("student_code");
    String fullName = request.getParameter("full_name");
    String email = request.getParameter("email");
    String major = request.getParameter("major");
    
    // --- VALIDATION BLOCK ---
    // All validation happens BEFORE the database logic

    // 2. Required field validation
    if (studentCode == null || studentCode.trim().isEmpty() ||
        fullName == null || fullName.trim().isEmpty()) {
        response.sendRedirect("add_student.jsp?error=Required fields are missing");
        return;
    }

    // 3. NEW: Student Code Pattern Validation (Requirement 6.2)
    // Pattern: 2 uppercase letters + 3+ digits
    String studentCodePattern = "[A-Z]{2}[0-9]{3,}";
    if (!studentCode.trim().matches(studentCodePattern)) {
        response.sendRedirect("add_student.jsp?error=Invalid Student Code format (e.g., SV123, IT001)");
        return;
    }

    // 4. MOVED & FIXED: Email Validation (Requirement 6.1)
    // Check only if email is provided (not null and not empty)
    if (email != null && !email.trim().isEmpty()) {
        // Regex pattern from requirements
        String emailPattern = "^[A-Za-z0-9+_.-]+@(.+)$";
        if (!email.trim().matches(emailPattern)) {
            response.sendRedirect("add_student.jsp?error=Invalid email format");
            return;
        }
    }
    
    // --- DATABASE LOGIC ---
    // This code only runs if all validation checks above have passed.
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/student_management",
            "root",
            "Anhang@204"
        );
        String sql = "INSERT INTO students (student_code, full_name, email, major) VALUES (?, ?, ?, ?)";
        pstmt = conn.prepareStatement(sql);
        
        // Use the trimmed values for database insertion
        pstmt.setString(1, studentCode.trim());
        pstmt.setString(2, fullName.trim());
        
        // Handle optional fields (email/major)
        if (email != null && !email.trim().isEmpty()) {
            pstmt.setString(3, email.trim());
        } else {
            pstmt.setNull(3, java.sql.Types.VARCHAR);
        }
        
        if (major != null && !major.trim().isEmpty()) {
            pstmt.setString(4, major.trim());
        } else {
            pstmt.setNull(4, java.sql.Types.VARCHAR);
        }
        
        int rowsAffected = pstmt.executeUpdate();
        if (rowsAffected > 0) {
            response.sendRedirect("list_students.jsp?message=Student added successfully");
        } else {
            response.sendRedirect("add_student.jsp?error=Failed to add student");
        }
        
        // The old, incorrect email validation block has been REMOVED from here.

    } catch (ClassNotFoundException e) {
        response.sendRedirect("add_student.jsp?error=Driver not found");
        e.printStackTrace();
    } catch (SQLException e) {
        String errorMsg = e.getMessage();
        if (errorMsg.contains("Duplicate entry")) {
            response.sendRedirect("add_student.jsp?error=Student code already exists");
        } else {
            response.sendRedirect("add_student.jsp?error=Database error: " + e.getMessage());
        }
        e.printStackTrace();
    } finally {
        try {
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>