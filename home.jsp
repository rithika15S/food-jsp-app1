<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Welcome to FoodieExpress</title>
    <!-- Modern Google Font -->
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        /* Global Reset & Typography */
        * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
        body { background-color: #ffffff; color: #2d3436; overflow-x: hidden; }

        /* Minimal Header Navigation */
        header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 8%;
            background-color: #ffffff;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
        }
        .logo { font-size: 24px; font-weight: 700; color: #ff4757; text-decoration: none; }
        .logo span { color: #ff9f43; }
        .nav-links a { text-decoration: none; color: #2d3436; font-weight: 600; margin-left: 30px; transition: color 0.3s; }
        .nav-links a:hover { color: #ff4757; }

        /* Hero Layout Container */
        .hero {
            display: flex;
            align-items: center;
            justify-content: space-between;
            min-height: calc(100vh - 80px);
            padding: 0 8%;
            background: linear-gradient(135deg, #ffffff 60%, #fff5f5 100%);
        }
        .hero-content { max-width: 550px; }
        .hero-content h1 { font-size: 48px; line-height: 1.2; font-weight: 700; margin-bottom: 20px; color: #2d3436; }
        .hero-content h1 span { color: #ff4757; }
        .hero-content p { font-size: 16px; color: #636e72; margin-bottom: 35px; line-height: 1.6; }
        
        /* Premium CTA Button */
        .cta-btn {
            display: inline-block;
            background: linear-gradient(135deg, #ff4757, #ff6b81);
            color: #ffffff;
            padding: 15px 35px;
            font-size: 16px;
            font-weight: 600;
            text-decoration: none;
            border-radius: 30px;
            box-shadow: 0 4px 15px rgba(255, 71, 87, 0.3);
            transition: transform 0.3s, box-shadow 0.3s;
        }
        .cta-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(255, 71, 87, 0.4);
        }

        /* Decorative Hero Graphic Elements via CSS */
        .hero-image-container { position: relative; width: 45%; display: flex; justify-content: center; }
        .food-blob {
            width: 400px;
            height: 400px;
            background: #ff4757;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 180px;
            box-shadow: 0 20px 40px rgba(255, 71, 87, 0.2);
            animation: float 6s ease-in-out infinite;
        }

        @keyframes float {
            0% { transform: translateY(0px); }
            50% { transform: translateY(-15px); }
            100% { transform: translateY(0px); }
        }

        /* Responsive Layout Optimization */
        @media (max-width: 968px) {
            .hero { flex-direction: column; text-align: center; padding-top: 50px; }
            .hero-content { max-width: 100%; }
            .hero-image-container { width: 100%; margin-top: 50px; }
            .food-blob { width: 280px; height: 280px; font-size: 120px; }
        }
    </style>
</head>
<body>

    <!-- Minimal Header Navigation -->
    <header>
        <a href="home.jsp" class="logo">Delicious<span>Express</span></a>
        <nav class="nav-links">
            <a href="menu.jsp">Our Menu</a>
        </nav>
    </header>

    <!-- Main Hero Section -->
    <main class="hero">
        <div class="hero-content">
            <h1>Hungry? Order Delicious Food <span>Directly to Your Door</span></h1>
            <p>Discover fresh gourmet meals from your local neighborhood kitchens, cooked with premium ingredients and delivered lightning fast.</p>
            <a href="menu.jsp" class="cta-btn">Explore Menu & Order Now</a>
        </div>
        <div class="hero-image-container">
            <!-- A clean floating canvas serving as our visual focal point -->
            <div class="food-blob">🍕</div>
        </div>
    </main>

</body>
</html>