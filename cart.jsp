<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // 1. Authorization Interceptor Engine
    Boolean isLoggedIn = (Boolean) session.getAttribute("isLoggedIn");
    if (isLoggedIn == null || !isLoggedIn) {
        response.sendRedirect("login.jsp");
        return;
    }

    int userId = (Integer) session.getAttribute("userId");

    Map<String, Integer> cartMap = (Map<String, Integer>) session.getAttribute("cartMap");
    if (cartMap == null) {
        cartMap = new HashMap<>();
    }

    // Initialize the set tracking used coupons across the session if not present
    Set<String> usedCoupons = (Set<String>) session.getAttribute("usedCoupons");
    if (usedCoupons == null) {
        usedCoupons = new HashSet<>();
        session.setAttribute("usedCoupons", usedCoupons);
    }

    // Handle single item deletion adjustments
    String removeField = request.getParameter("removeItem");
    if (removeField != null) {
        cartMap.remove(removeField);
        session.setAttribute("cartMap", cartMap);
        response.sendRedirect("cart.jsp");
        return;
    }

    double subtotal = 0.0;
    Map<String, Double> priceMap = new HashMap<>();
    String savedAddress = ""; // Variable to hold the auto-discovered user address
    
    Connection conn = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/foodie_db", "root", "Rithika@312110333");
        
        // Step A: Fetch Live Menu Prices
        Statement stmt = conn.createStatement();
        ResultSet rs = stmt.executeQuery("SELECT name, price FROM menu_items");
        while(rs.next()) {
            priceMap.put(rs.getString("name"), rs.getDouble("price"));
        }
        rs.close();
        stmt.close();

        // Step B: AUTOMATIC ADDRESS DISCOVERY
        // Fetch the latest delivery address used by this user profile
        PreparedStatement addrStmt = conn.prepareStatement("SELECT delivery_address FROM order_history WHERE user_id = ? ORDER BY order_date DESC LIMIT 1");
        addrStmt.setInt(1, userId);
        ResultSet rsAddr = addrStmt.executeQuery();
        if(rsAddr.next()) {
            savedAddress = rsAddr.getString("delivery_address");
        }
        rsAddr.close();
        addrStmt.close();

    } catch(Exception e) {
        out.print("<p style='color:red;'>System Initialization Engine Failure: " + e.getMessage() + "</p>");
    }

    // Compute Item Value Summations
    for (Map.Entry<String, Integer> entry : cartMap.entrySet()) {
        double price = priceMap.getOrDefault(entry.getKey(), 0.0);
        subtotal += price * entry.getValue();
    }

    // Coupon Engine Assessment Logic
    String couponCode = request.getParameter("couponCode");
    if (couponCode != null) {
        couponCode = couponCode.trim().toUpperCase();
    } else {
        couponCode = "";
    }
    
    double discount = 0.0;
    String couponMsg = "";
    String couponStatus = ""; 

    if (!couponCode.isEmpty() && subtotal > 0) {
        // ONE-TIME USE VERIFICATION SHIELD
        if (usedCoupons.contains(couponCode)) {
            couponMsg = "Sorry, you have already used the code '" + couponCode + "' during this session!";
            couponStatus = "error";
            couponCode = ""; // Reset application code state
        } else {
            // Apply code properties if it's not locked down
            if ("WELCOME100".equals(couponCode)) {
                discount = 50.00; 
                couponMsg = "Coupon applied! Flat ₹50.00 discount deducted.";
                couponStatus = "success";
            } else if ("FOODIE50".equals(couponCode)) {
                discount = subtotal * 0.50; 
                if (discount > 150.00) discount = 150.00; 
                couponMsg = "Coupon applied! 50% discount added (Capped at ₹150).";
                couponStatus = "success";
            } else if ("BIGEATS".equals(couponCode)) {
                if (subtotal >= 500.00) { 
                    discount = subtotal * 0.20; 
                    couponMsg = "Mega Coupon applied! 20% discount deducted.";
                    couponStatus = "success";
                } else {
                    discount = 0.0;
                    couponMsg = "Code 'BIGEATS' requires a minimum balance of ₹500.00!";
                    couponStatus = "error";
                    couponCode = ""; 
                }
            } else {
                couponMsg = "Invalid coupon code! Please try another.";
                couponStatus = "error";
                couponCode = "";
            }
        }
    }

    double finalTotal = subtotal - discount;
    if (finalTotal < 0) finalTotal = 0.0;

    // Process Transaction Submission
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("addressSubmit") != null) {
        String deliveryAddress = request.getParameter("address");
        String activeCoupon = request.getParameter("appliedCouponCode"); // Carry applied token to execution point
        
        if (deliveryAddress == null || deliveryAddress.trim().isEmpty()) {
            couponMsg = "Please provide a valid delivery address!";
            couponStatus = "error";
        } else if (!cartMap.isEmpty()) {
            PreparedStatement pstmt = null;
            try {
                pstmt = conn.prepareStatement("INSERT INTO order_history (user_id, item_name, quantity, price_paid, delivery_address) VALUES (?, ?, ?, ?, ?)");
                
                for (Map.Entry<String, Integer> entry : cartMap.entrySet()) {
                    double itemPrice = priceMap.getOrDefault(entry.getKey(), 0.0);
                    pstmt.setInt(1, userId);
                    pstmt.setString(2, entry.getKey());
                    pstmt.setInt(3, entry.getValue());
                    pstmt.setDouble(4, itemPrice);
                    pstmt.setString(5, deliveryAddress);
                    pstmt.addBatch();
                }
                pstmt.executeBatch(); 
                
                // PERMANENT COUPON BAN: If order succeeds, commit coupon to session ban list
                if (activeCoupon != null && !activeCoupon.trim().isEmpty()) {
                    usedCoupons.add(activeCoupon.trim().toUpperCase());
                    session.setAttribute("usedCoupons", usedCoupons);
                }
                
                cartMap.clear(); 
                session.setAttribute("cartMap", cartMap);
                out.print("<script>alert('Order Placed Successfully! Your food is on the way.'); window.location='history.jsp';</script>");
                return;
            } catch(Exception e) {
                couponMsg = "Checkout Engine Aborted: " + e.getMessage();
                couponStatus = "error";
            } finally {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            }
        }
    } else if (conn != null) {
        conn.close(); 
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Your Cart - FoodieExpress</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        /* Exact Colors & Variables mapped directly from home.jsp */
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        body { background-color: #ffffff; color: #2d3436; }
        header { display: flex; justify-content: space-between; align-items: center; padding: 20px 8%; background: #ffffff; box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05); }
        .logo { font-size: 24px; font-weight: 700; color: #ff4757; text-decoration: none; }
        .logo span { color: #ff9f43; }
        .nav-link { text-decoration: none; color: #2d3436; font-weight: 600; transition: color 0.3s; }
        .nav-link:hover { color: #ff4757; }
        
        .cart-wrapper { max-width: 700px; margin: 40px auto; padding: 0 20px; }
        .cart-card { background: #ffffff; border-radius: 16px; padding: 30px; box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05); border: 1px solid #fff5f5; }
        h2 { font-size: 24px; font-weight: 700; margin-bottom: 20px; border-bottom: 2px solid #fff5f5; padding-bottom: 10px; color: #2d3436; }
        .cart-item { display: flex; justify-content: space-between; align-items: center; padding: 15px 0; border-bottom: 1px dashed #fff5f5; }
        .item-details h4 { font-size: 16px; font-weight: 600; color: #2d3436; }
        .item-details p { font-size: 13px; color: #636e72; }
        .remove-link { color: #ff4757; text-decoration: none; font-size: 13px; margin-left: 15px; font-weight: 600; }
        
        /* Brand Gradient Style Elements */
        .coupon-section { margin: 25px 0; background: #fff5f5; padding: 20px; border-radius: 12px; border: 1px dashed #ff4757; }
        .coupon-section h4 { font-size: 14px; margin-bottom: 10px; color: #2d3436; }
        .coupon-form { display: flex; gap: 10px; }
        .coupon-input { flex-grow: 1; padding: 10px 15px; border: 1px solid #ddd; border-radius: 8px; font-size: 14px; outline: none; text-transform: uppercase; }
        .coupon-btn { background: #2d3436; color: white; border: none; padding: 10px 20px; border-radius: 8px; cursor: pointer; font-weight: 600; transition: background 0.3s; }
        .coupon-btn:hover { background: #ff4757; }
        
        .address-section { margin: 25px 0; background: #ffffff; padding: 20px; border-radius: 12px; border: 1px solid #fff5f5; box-shadow: 0 2px 8px rgba(0,0,0,0.02); }
        .address-section h3 { font-size: 16px; font-weight: 600; margin-bottom: 5px; color: #2d3436; }
        .address-subtext { font-size: 12px; color: #ff9f43; margin-bottom: 10px; font-weight: 500; }
        .address-textarea { width: 100%; height: 80px; padding: 12px; border: 1px solid #ccc; border-radius: 8px; outline: none; font-size: 14px; resize: none; transition: border 0.3s; }
        .address-textarea:focus { border-color: #ff4757; }
        
        .summary-row { display: flex; justify-content: space-between; font-size: 15px; margin-bottom: 10px; color: #636e72; }
        .total-row { display: flex; justify-content: space-between; font-size: 20px; font-weight: 700; margin-top: 15px; border-top: 2px solid #fff5f5; padding-top: 15px; color: #2d3436; }
        
        .checkout-btn { display: block; width: 100%; background: linear-gradient(135deg, #ff4757, #ff6b81); color: white; border: none; text-align: center; padding: 15px; border-radius: 30px; font-size: 16px; font-weight: 600; cursor: pointer; margin-top: 25px; box-shadow: 0 4px 15px rgba(255, 71, 87, 0.3); transition: transform 0.3s, box-shadow 0.3s; }
        .checkout-btn:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(255, 71, 87, 0.4); }
        
        .msg { font-size: 13px; margin-top: 10px; font-weight: 600; }
        .msg.success { color: #2ed573; }
        .msg.error { color: #ff4757; }
        .back-link { display: inline-block; margin-top: 20px; color: #636e72; text-decoration: none; font-size: 14px; font-weight: 500; }
        .back-link:hover { color: #ff4757; }
    </style>
</head>
<body>

    <header>
        <a href="home.jsp" class="logo">Delicious<span>Express</span></a>
        <a href="menu.jsp" class="nav-link">← Back to Menu</a>
    </header>

    <main class="cart-wrapper">
        <div class="cart-card">
            <h2>Your Shopping Cart 🛒</h2>

            <% if (cartMap.isEmpty()) { %>
                <p style="text-align: center; color: #636e72; padding: 20px 0;">Your cart is empty. Go back and add some delicious items!</p>
            <% } else { %>
                
                <% 
                    for (Map.Entry<String, Integer> entry : cartMap.entrySet()) {
                        double itemPrice = priceMap.getOrDefault(entry.getKey(), 0.0);
                        double lineTotal = itemPrice * entry.getValue();
                %>
                        <div class="cart-item">
                            <div class="item-details">
                                <h4><%= entry.getKey() %></h4>
                                <p>₹<%= (int)itemPrice %> × <%= entry.getValue() %></p>
                            </div>
                            <div>
                                <span style="font-weight: 700; color: #ff4757;">₹<%= (int)lineTotal %></span>
                                <a href="cart.jsp?removeItem=<%= java.net.URLEncoder.encode(entry.getKey(), "UTF-8") %>" class="remove-link">Remove</a>
                            </div>
                        </div>
                <% } %>

                <!-- Coupon Validation Module -->
                <div class="coupon-section">
                    <h4>Available Coupons: <span style="color:#ff4757;">WELCOME100</span> (₹50 off) | <span style="color:#ff4757;">BIGEATS</span> (20% off over ₹500)</h4>
                    <form action="cart.jsp" method="GET" class="coupon-form">
                        <input type="text" name="couponCode" class="coupon-input" placeholder="Enter Coupon Code" value="<%= couponCode %>">
                        <button type="submit" class="coupon-btn">Apply</button>
                    </form>
                    <% if (!couponMsg.isEmpty() && request.getParameter("addressSubmit") == null) { %>
                        <div class="msg <%= couponStatus %>"><%= couponMsg %></div>
                    <% } %>
                </div>

                <!-- Primary Order Dispatch Form -->
                <form action="cart.jsp" method="POST">
                    <input type="hidden" name="addressSubmit" value="true">
                    <!-- Secure pass-through variables for transaction processing updates -->
                    <input type="hidden" name="appliedCouponCode" value="<%= couponCode %>"> 

                    <div class="address-section">
                        <h3>📍 Delivery Address</h3>
                        <% if(!savedAddress.isEmpty()) { %>
                            <p class="address-subtext">✨ Found a previous address! Feel free to edit below if needed.</p>
                        <% } else { %>
                            <p class="address-subtext">No saved profile location found. Type your primary destination address below.</p>
                        <% } %>
                        <textarea name="address" class="address-textarea" placeholder="Enter your full house address, street details, and pincode..." required><%= savedAddress %></textarea>
                    </div>

                    <!-- Pricing Panels -->
                    <div class="summary-row">
                        <span>Cart Subtotal</span>
                        <span>₹<%= (int)subtotal %></span>
                    </div>
                    <% if (discount > 0) { %>
                        <div class="summary-row" style="color: #2ed573; font-weight: 600;">
                            <span>Coupon Discount Applied</span>
                            <span>- ₹<%= (int)discount %></span>
                        </div>
                    <% } %>
                    <div class="total-row">
                        <span>Grand Total</span>
                        <span>₹<%= (int)finalTotal %></span>
                    </div>

                    <button type="submit" class="checkout-btn">Confirm Delivery & Place Order</button>
                </form>
            <% } %>
            
            <center><a href="menu.jsp" class="back-link">Continue adding foods</a></center>
        </div>
    </main>

</body>
</html>