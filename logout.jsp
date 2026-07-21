<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 1. Clear out all active user session attributes (username, user ID, and cart items)
    if (session != null) {
        session.invalidate();
    }
    
    // 2. Redirect the user safely back to your home landing dashboard page
    response.sendRedirect("home.jsp");
%>