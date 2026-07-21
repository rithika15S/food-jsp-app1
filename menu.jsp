<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // 1. STRICT INTERCEPT ENGINE: Check authorization BEFORE doing anything else
    Boolean isLoggedIn = (Boolean) session.getAttribute("isLoggedIn");
    String action = request.getParameter("action");
    String targetItem = request.getParameter("item");

    if (action != null && targetItem != null) {
        if (isLoggedIn == null || !isLoggedIn) {
            response.sendRedirect("login.jsp");
            return; 
        }
    }

    // 2. Safe Session Map Initialization for Logged-In Users
    Map<String, Integer> cartMap = (Map<String, Integer>) session.getAttribute("cartMap");
    if (cartMap == null) {
        cartMap = new HashMap<>();
        session.setAttribute("cartMap", cartMap);
    }

    // 3. Process quantities only if the user passed the login check
    if (action != null && targetItem != null) {
        int currentQty = cartMap.getOrDefault(targetItem, 0);
        if ("increment".equals(action)) {
            cartMap.put(targetItem, currentQty + 1);
        } else if ("decrement".equals(action)) {
            if (currentQty > 1) {
                cartMap.put(targetItem, currentQty - 1);
            } else {
                cartMap.remove(targetItem);
            }
        }
        session.setAttribute("cartMap", cartMap);
        response.sendRedirect("menu.jsp");
        return;
    }

    // 4. Global Counter Calculations for Header Badges
    int totalCartCount = 0;
    for (int qty : cartMap.values()) {
        totalCartCount += qty;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>South Indian Menu - FoodieExpress</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        /* Shared Global Reset & Typography from home.jsp */
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        body { background-color: #ffffff; color: #2d3436; overflow-x: hidden; }

        /* Unified Top Navigation Panel using exact home.jsp branding */
        header {
            display: flex; justify-content: space-between; align-items: center;
            padding: 20px 8%; background: #ffffff; box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            position: sticky; top: 0; z-index: 1000;
        }
        .logo { font-size: 24px; font-weight: 700; color: #ff4757; text-decoration: none; }
        .logo span { color: #ff9f43; }
        .nav-actions { display: flex; align-items: center; gap: 25px; }
        .nav-link { text-decoration: none; color: #2d3436; font-weight: 600; display: flex; align-items: center; gap: 6px; transition: color 0.3s; }
        .nav-link:hover { color: #ff4757; }
        
        /* Red Notification Badge */
        .badge { background: #ff4757; color: white; padding: 2px 8px; border-radius: 12px; font-size: 12px; font-weight: 600; }

       /* Main Content Layout Grid */
.main-container { max-width: 1400px; margin: 40px auto; padding: 0 4%; }
.menu-title { font-size: 36px; font-weight: 700; margin-bottom: 5px; color: #2d3436; }
.menu-title span { color: #ff4757; }
.menu-subtitle { font-size: 16px; color: #636e72; margin-bottom: 35px; line-height: 1.6; }

.grid { 
    display: grid; 
    grid-template-columns: repeat(4, 1fr); 
    gap: 30px; 
}

        /* Premium Food Card Architecture Matching Identity */
        .food-card {
            background: #ffffff; border-radius: 16px; overflow: hidden;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05); transition: transform 0.3s, box-shadow 0.3s;
            display: flex; flex-direction: column; border: 1px solid #fff5f5;
        }
        .food-card:hover { transform: translateY(-5px); box-shadow: 0 8px 25px rgba(255, 71, 87, 0.15); }
        .img-wrapper { width: 100%; height: 200px; overflow: hidden; background-color: #fff5f5; }
        .food-img { width: 100%; height: 100%; object-fit: cover; }
        
        .card-details { padding: 20px; display: flex; flex-direction: column; flex-grow: 1; }
        .card-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; }
        .food-name { font-size: 18px; font-weight: 600; color: #2d3436; }
        .food-price { font-size: 18px; font-weight: 700; color: #ff4757; }
        .food-desc { font-size: 13px; color: #636e72; line-height: 1.5; margin-bottom: 20px; }

        /* Buttons & Counter Interaction Elements featuring brand gradients */
        .action-box { margin-top: auto; display: flex; justify-content: flex-end; }
        
        .add-btn {
            background: #ffffff; color: #ff4757; border: 1px solid #ff4757;
            padding: 8px 32px; font-weight: 600; border-radius: 20px; cursor: pointer;
            text-decoration: none; transition: all 0.3s; font-size: 14px;
            box-shadow: 0 2px 8px rgba(255, 71, 87, 0.1);
        }
        .add-btn:hover { background: linear-gradient(135deg, #ff4757, #ff6b81); color: white; border-color: transparent; }

        .counter-container {
            display: flex; align-items: center; background: linear-gradient(135deg, #ff4757, #ff6b81); 
            border-radius: 20px; overflow: hidden; box-shadow: 0 4px 12px rgba(255, 71, 87, 0.2);
        }
        .counter-btn {
            color: #ffffff; padding: 6px 14px; text-decoration: none;
            font-weight: 700; font-size: 16px; transition: background 0.2s;
        }
        .counter-btn:hover { background: rgba(0,0,0,0.1); }
        .counter-val { color: #ffffff; font-weight: 600; min-width: 20px; text-align: center; font-size: 14px; }
    </style>
</head>
<body>

    <header>
        <a href="home.jsp" class="logo">Delicious<span>Express</span></a>
        <div class="nav-actions">
            <a href="cart.jsp" class="nav-link">🛒 Cart <span class="badge"><%= totalCartCount %></span></a>
            <a href="history.jsp" class="nav-link">📜 History</a>
            <% if(isLoggedIn != null && isLoggedIn) { %>
                <span style="font-size:14px; color:#636e72;">Hi, <%= session.getAttribute("username") %></span>
                <a href="login.jsp?action=logout" class="nav-link" style="color: #ff4757;">Logout</a>
            <% } %>
        </div>
    </header>

    <main class="main-container">
        <h2 class="menu-title">Authentic <span>South Indian Menu</span></h2>
        <p class="menu-subtitle"></p>
        
        <div class="grid">
            <%
                Connection conn = null;
                Statement stmt = null;
                ResultSet rs = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/foodie_db", "root", "Rithika@312110333");
                    stmt = conn.createStatement();
                    rs = stmt.executeQuery("SELECT * FROM menu_items");

                    while(rs.next()) {
                        String dishName = rs.getString("name");
                        double price = rs.getDouble("price");
                        String imgUrl = rs.getString("image_url");
                        String desc = rs.getString("description");
                        int quantity = cartMap.getOrDefault(dishName, 0);
            %>
                        <div class="food-card">
                            <div class="img-wrapper">
                                <img src="<%= imgUrl %>" alt="<%= dishName %>" class="food-img" onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600';">
                            </div>
                            <div class="card-details">
                                <div class="card-row">
                                    <h3 class="food-name"><%= dishName %></h3>
                                    <span class="food-price">₹<%= (int)price %></span>
                                </div>
                                <p class="food-desc"><%= desc %></p>
                                
                                <div class="action-box">
                                    <% if (quantity == 0) { %>
                                        <a href="menu.jsp?action=increment&item=<%= java.net.URLEncoder.encode(dishName, "UTF-8") %>" class="add-btn">ADD</a>
                                    <% } else { %>
                                        <div class="counter-container">
                                            <a href="menu.jsp?action=decrement&item=<%= java.net.URLEncoder.encode(dishName, "UTF-8") %>" class="counter-btn">−</a>
                                            <span class="counter-val"><%= quantity %></span>
                                            <a href="menu.jsp?action=increment&item=<%= java.net.URLEncoder.encode(dishName, "UTF-8") %>" class="counter-btn">+</a>
                                        </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
            <%
                    }
                } catch(Exception e) {
                    out.print("<div style='color:red; padding:20px;'>Database Connection Error: " + e.getMessage() + "</div>");
                } finally {
                    if(rs != null) rs.close();
                    if(stmt != null) stmt.close();
                    if(conn != null) conn.close();
                }
            %>
        </div>
    </main>

</body>
</html>