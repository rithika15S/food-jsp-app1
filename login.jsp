<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String action = request.getParameter("action");
    if ("logout".equals(action)) {
        session.invalidate();
        response.sendRedirect("home.jsp");
        return;
    }

    String errorMsg = null;
    String successMsg = null;

    if (request.getMethod().equalsIgnoreCase("POST")) {
        String formType = request.getParameter("formType"); // Determines if "login" or "register"
        String userInput = request.getParameter("username"); // Can be username OR email on login
        String password = request.getParameter("password");

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Connecting directly to your local database using your credentials
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/foodie_db", "root", "Rithika@312110333");

            if ("register".equals(formType)) {
                String email = request.getParameter("email");
                String phone = request.getParameter("phone");

                // Check if username or email is already taken
                pstmt = conn.prepareStatement("SELECT id FROM users WHERE username = ? OR email = ?");
                pstmt.setString(1, userInput);
                pstmt.setString(2, email);
                rs = pstmt.executeQuery();

                if (rs.next()) {
                    errorMsg = "Username or Email is already registered!";
                } else {
                    pstmt.close();
                    // Save all basic user details securely into your MySQL database
                    pstmt = conn.prepareStatement("INSERT INTO users (username, email, phone, password) VALUES (?, ?, ?, ?)");
                    pstmt.setString(1, userInput);
                    pstmt.setString(2, email);
                    pstmt.setString(3, phone);
                    pstmt.setString(4, password);
                    pstmt.executeUpdate();
                    successMsg = "Registration successful! You can now log in.";
                }
            } else {
                // FIXED LOGIC: Accept EITHER Username OR Email string on Login authentication
                pstmt = conn.prepareStatement("SELECT id, username FROM users WHERE (username = ? OR email = ?) AND password = ?");
                pstmt.setString(1, userInput);
                pstmt.setString(2, userInput);
                pstmt.setString(3, password);
                rs = pstmt.executeQuery();

                if (rs.next()) {
                    // Populate current user context information into the HTTP session state
                    session.setAttribute("isLoggedIn", true);
                    session.setAttribute("userId", rs.getInt("id"));
                    session.setAttribute("username", rs.getString("username")); // Grabs the official username
                    response.sendRedirect("menu.jsp");
                    return;
                } else {
                    errorMsg = "Invalid Username/Email or Password!";
                }
            }
        } catch (Exception e) {
            errorMsg = "Database Error: " + e.getMessage();
        } finally {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In / Sign Up - FoodieExpress</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        body { background-color: #f8f9fa; display: flex; align-items: center; justify-content: center; min-height: 100vh; padding: 20px; }
        
        .auth-container { background: #ffffff; width: 100%; max-width: 420px; padding: 40px 35px; border-radius: 16px; box-shadow: 0 4px 25px rgba(0,0,0,0.06); text-align: center; }
        .logo { font-size: 26px; font-weight: 700; color: #ff4757; text-decoration: none; display: block; margin-bottom: 25px; }
        .logo span { color: #ff9f43; }
        
        .tabs { display: flex; justify-content: center; gap: 30px; margin-bottom: 25px; border-bottom: 2px solid #f1f2f6; }
        .tab { font-weight: 600; color: #a4b0be; cursor: pointer; padding-bottom: 10px; font-size: 16px; transition: color 0.2s; }
        .tab.active { color: #ff4757; border-bottom: 2px solid #ff4757; }
        
        .input-group { text-align: left; margin-bottom: 18px; }
        .input-group label { display: block; font-size: 13px; font-weight: 500; color: #57606f; margin-bottom: 6px; }
        .input-group input { width: 100%; padding: 12px 15px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px; outline: none; transition: border-color 0.2s; }
        .input-group input:focus { border-color: #ff4757; }
        
        .submit-btn { background: linear-gradient(135deg, #ff4757, #ff6b81); color: white; border: none; width: 100%; padding: 14px; border-radius: 8px; font-size: 16px; font-weight: 600; cursor: pointer; margin-top: 10px; box-shadow: 0 4px 12px rgba(255, 71, 87, 0.2); transition: background 0.2s; }
        .submit-btn:hover { background: #e84118; }
        
        .msg { font-size: 13px; margin-bottom: 18px; padding: 10px; border-radius: 8px; text-align: left; }
        .error { background: #ffe0e3; color: #ff4757; border-left: 4px solid #ff4757; }
        .success { background: #d4edda; color: #155724; border-left: 4px solid #2ed573; }
        .reg-field { display: none; } /* Used by the JS engine to switch view modes */
    </style>
</head>
<body>

    <div class="auth-container">
        <a href="home.jsp" class="logo">Foodie<span>Express</span></a>
        
        <div class="tabs">
            <span id="loginTab" class="tab active" onclick="toggleForm('login')">Login</span>
            <span id="registerTab" class="tab" onclick="toggleForm('register')">Register</span>
        </div>

        <% if (errorMsg != null) { %> <div class="msg error"><%= errorMsg %></div> <% } %>
        <% if (successMsg != null) { %> <div class="msg success"><%= successMsg %></div> <% } %>

        <form action="login.jsp" method="POST">
            <input type="hidden" name="formType" id="formType" value="login">
            
            <div class="input-group">
                <label id="userLabel">Username or Email</label>
                <input type="text" name="username" id="userInput" placeholder="Enter your username or email" required>
            </div>
            
            <div class="input-group reg-field" id="emailGroup">
                <label>Email Address</label>
                <input type="email" name="email" id="emailField" placeholder="example@mail.com">
            </div>

            <div class="input-group reg-field" id="phoneGroup">
                <label>Phone Number</label>
                <input type="tel" name="phone" id="phoneField" placeholder="Enter mobile number">
            </div>
            
            <div class="input-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="Enter password" required>
            </div>
            
            <button type="submit" id="submitBtn" class="submit-btn">Log In</button>
        </form>
    </div>

    <script>
        function toggleForm(mode) {
            document.getElementById('formType').value = mode;
            const emailG = document.getElementById('emailGroup');
            const phoneG = document.getElementById('phoneGroup');
            const emailF = document.getElementById('emailField');
            const phoneF = document.getElementById('phoneField');
            const userLabel = document.getElementById('userLabel');
            const userInput = document.getElementById('userInput');

            if (mode === 'register') {
                document.getElementById('registerTab').classList.add('active');
                document.getElementById('loginTab').classList.remove('active');
                emailG.style.display = 'block';
                phoneG.style.display = 'block';
                emailF.required = true;
                phoneF.required = true;
                userLabel.innerText = "Username";
                userInput.placeholder = "Create a unique username";
                document.getElementById('submitBtn').innerText = 'Create Account';
            } else {
                document.getElementById('loginTab').classList.add('active');
                document.getElementById('registerTab').classList.remove('active');
                emailG.style.display = 'none';
                phoneG.style.display = 'none';
                emailF.required = false;
                phoneF.required = false;
                userLabel.innerText = "Username or Email";
                userInput.placeholder = "Enter your username or email";
                document.getElementById('submitBtn').innerText = 'Log In';
            }
        }
        
        // Keeps the layout on the registration form state if an execution error occurs
        <% if("register".equals(request.getParameter("formType"))) { %>
            toggleForm('register');
        <% } %>
    </script>
</body>
</html>