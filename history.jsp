<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Security Intercept: Block guest sessions from accessing history metrics
    Boolean isLoggedIn = (Boolean) session.getAttribute("isLoggedIn");
    if (isLoggedIn == null || !isLoggedIn) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    int userId = (Integer) session.getAttribute("userId");
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Your Order History - DeliciousExpress</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        body { background-color: #f8f9fa; color: #1c1c1c; }

        header {
            display: flex; justify-content: space-between; align-items: center;
            padding: 15px 8%; background: #ffffff; box-shadow: 0 4px 12px rgba(0,0,0,0.05);
        }
        .logo { font-size: 24px; font-weight: 700; color: #ff4757; text-decoration: none; }
        .logo span { color: #ff9f43; }
        .nav-link { text-decoration: none; color: #363535; font-weight: 500; }
        .nav-link:hover { color: #ff4757; }

        .history-wrapper { max-width: 850px; margin: 40px auto; padding: 0 20px; }
        .page-title { font-size: 26px; font-weight: 700; margin-bottom: 25px; color: #2c3e50; }
        
        /* Premium Table UI Styling */
        .table-container { background: #ffffff; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 20px rgba(0,0,0,0.05); }
        table { width: 100%; border-collapse: collapse; text-align: left; }
        th { background-color: #f1f2f6; color: #57606f; font-weight: 600; padding: 15px 20px; font-size: 14px; text-transform: uppercase; }
        td { padding: 18px 20px; border-bottom: 1px solid #f1f2f6; font-size: 14px; color: #2f3542; vertical-align: top; }
        
        .item-name { font-weight: 600; color: #1c1c1c; }
        .qty-badge { background: #f1f2f6; padding: 3px 8px; border-radius: 6px; font-size: 12px; font-weight: 600; }
        .price-text { font-weight: 600; color: #2ed573; }
        .address-text { color: #7f8c8d; font-size: 13px; max-width: 250px; line-height: 1.4; word-wrap: break-word; }
        .date-text { color: #a4b0be; font-size: 13px; }
        
        .empty-box { text-align: center; padding: 50px 20px; color: #7f8c8d; background: white; border-radius: 16px; box-shadow: 0 4px 20px rgba(0,0,0,0.05); }
    </style>
</head>
<body>

    <header>
        <a href="welcome.jsp" class="logo">Foodie<span>Express</span></a>
        <div>
            <a href="menu.jsp" class="nav-link" style="margin-right: 20px;">📋 Menu</a>
            <a href="cart.jsp" class="nav-link">🛒 Cart</a>
        </div>
    </header>

    <main class="history-wrapper">
        <h2 class="page-title">Past Orders for <%= username %> McCustomer 🍽️</h2>

        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th>Food Item</th>
                        <th>Qty</th>
                        <th>Price Paid</th>
                        <th>📍 Delivery Address</th>
                        <th>Order Date</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        Connection conn = null;
                        PreparedStatement pstmt = null;
                        ResultSet rs = null;
                        boolean verificationFlag = false;

                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/foodie_db", "root", "Rithika@312110333");
                            
                            // Query past logs linked specifically to this customer row id
                            pstmt = conn.prepareStatement("SELECT item_name, quantity, price_paid, delivery_address, order_date FROM order_history WHERE user_id = ? ORDER BY order_date DESC");
                            pstmt.setInt(1, userId);
                            rs = pstmt.executeQuery();

                            while(rs.next()) {
                                verificationFlag = true;
                    %>
                                <tr>
                                    <td><span class="item-name"><%= rs.getString("item_name") %></span></td>
                                    <td><span class="qty-badge">x<%= rs.getInt("quantity") %></span></td>
                                    <td><span class="price-text">$<%= String.format("%.2f", rs.getDouble("price_paid") * rs.getInt("quantity")) %></span></td>
                                    <td><div class="address-text"><%= rs.getString("delivery_address") %></div></td>
                                    <td><span class="date-text"><%= rs.getTimestamp("order_date") %></span></td>
                                </tr>
                    <%
                            }
                            
                            if (!verificationFlag) {
                    %>
                                <tr>
                                    <td colspan="5" style="text-align: center; color: #7f8c8d; padding: 40px 0;">
                                        You haven't ordered anything yet! Time to try some delicious food.
                                    </td>
                                </tr>
                    <%
                            }
                        } catch(Exception e) {
                            out.print("<tr><td colspan='5' style='color:red;'>History Tracking Engine Failure: " + e.getMessage() + "</td></tr>");
                        } finally {
                            if(rs != null) rs.close();
                            if(pstmt != null) pstmt.close();
                            if(conn != null) conn.close();
                        }
                    %>
                </tbody>
            </table>
        </div>
    </main>

</body>
</html>