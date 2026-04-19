<%-- 
    Document   : student-list
    Created on : Apr 16, 2026, 2:52:56 PM
    Author     : Acer
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Student List</title>
        <link rel="stylesheet"
              href="${pageContext.request.contextPath}/css/style.css">
    </head>
    <body>
        <div class="container">
            <h1>Student Management System</h1>

            <div class="toolbar">
                <a href="student?action=new" class="btn btn-primary">Add New
                    Student</a>
            </div>

            <table class="table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Student Code</th>
                        <th>Full Name</th>
                        <th>Email</th>
                        <th>Major</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach items="${students}" var="student">
                        <tr>
                            <td>${student.id}</td>
                            <td>${student.studentCode}</td>
                            <td>${student.fullName}</td>
                            <td>${student.email}</td>
                            <td>${student.major}</td>
                            <td>
                                <a href="student?action=view&id=${student.id}"
                                   class="btn btn-sm">View</a>
                                <a href="student?action=edit&id=${student.id}"
                                   class="btn btn-sm">Edit</a>
                                <a href="student?action=delete&id=${student.id}"
                                   class="btn btn-sm btn-danger"
                                   onclick="return confirm('Delete this
                 student?')">Delete</a>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>

            <c:if test="${empty students}">
                <p class="empty-message">No students found.</p>
            </c:if>
        </div>
    </body>
</html>
