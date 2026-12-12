<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map, com.food.model.Menu, com.food.model.Restaurant, com.food.model.Cart, com.food.model.CartItem" %>
<%
    String ctx = request.getContextPath();
    Restaurant restaurant = (Restaurant) request.getAttribute("restaurant");
    List<Menu> menuList = (List<Menu>) request.getAttribute("menuList");

    int restId = (restaurant != null) ? restaurant.getRestaurantID() : 0;
    String restName = (restaurant != null) ? restaurant.getName() : "Crevora Partner Kitchen";
    String restCuisine = (restaurant != null) ? restaurant.getCuisineType() : "Artisan Street & Gourmet Kitchen";
    String restAddress = (restaurant != null) ? restaurant.getAddress() : "Bengaluru";
    String restRating = (restaurant != null) ? String.valueOf(restaurant.getRating()) : "4.8";
    int restDelivery = (restaurant != null) ? restaurant.getDeliveryTime() : 25;
    String restImage = (restaurant != null && restaurant.getImagePath() != null && !restaurant.getImagePath().isEmpty())
            ? restaurant.getImagePath()
            : "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80";
    int dishCount = (menuList != null) ? menuList.size() : 0;

    // Read session cart so we know which items are already added
    Cart sessionCart = (Cart) session.getAttribute("cart");
    Integer sessionRestId = (Integer) session.getAttribute("restaurantId");
    Map<Integer, CartItem> cartItemsMap = (sessionCart != null) ? sessionCart.getItems() : null;

    int totalCartItems = 0;
    double totalCartPrice = 0.0;
    if (cartItemsMap != null && !cartItemsMap.isEmpty()) {
        for (CartItem ci : cartItemsMap.values()) {
            totalCartItems += ci.getQuantity();
        }
        totalCartPrice = sessionCart.getTotalPrice();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= restName %> Menu — Crevora</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,700;0,800;0,900;1,600;1,700&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --terracotta: #A8380B;
            --terracotta-dark: #7A2303;
            --cream: #FAF5E8;
            --cream-deep: #F3ECDA;
            --ink: #1C1815;
            --ink-muted: #5C534A;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            scroll-behavior: smooth;
        }

        body {
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: var(--cream);
            color: var(--ink);
            overflow-x: hidden;
            padding-bottom: 100px;
        }

        /* ================= FROSTED EDITORIAL NAVBAR ================= */
        .navbar {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            padding: 14px 5%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            z-index: 1000;
            background: rgba(250, 245, 232, 0.96);
            backdrop-filter: blur(18px);
            -webkit-backdrop-filter: blur(18px);
            color: var(--ink);
            box-shadow: 0 6px 26px rgba(28, 24, 21, 0.08);
            border-bottom: 1px solid rgba(28, 24, 21, 0.08);
        }

        .brand-logo {
            display: flex;
            align-items: center;
            gap: 11px;
            text-decoration: none;
            color: inherit;
        }

        .brand-wordmark {
            display: flex;
            flex-direction: column;
            line-height: 1;
        }

        .brand-wordmark strong {
            font-family: 'Playfair Display', serif;
            font-size: 26px;
            font-weight: 900;
            letter-spacing: 1px;
        }

        .brand-wordmark span {
            font-size: 9.5px;
            letter-spacing: 2.6px;
            text-transform: uppercase;
            opacity: 0.78;
            margin-top: 3px;
            font-style: italic;
        }

        .nav-links {
            display: flex;
            list-style: none;
            align-items: center;
            gap: 26px;
        }

        .nav-links a {
            text-decoration: none;
            color: inherit;
            font-size: 11.5px;
            font-weight: 700;
            letter-spacing: 1.8px;
            text-transform: uppercase;
            position: relative;
        }

        .nav-links a::after {
            content: '';
            position: absolute;
            bottom: -5px;
            left: 0;
            width: 0;
            height: 1.5px;
            background: var(--terracotta);
            transition: width 0.3s ease;
        }

        .nav-links a:hover::after {
            width: 100%;
        }

        .nav-actions {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .pill-cta {
            border: 1.5px solid var(--ink);
            padding: 8px 18px;
            border-radius: 30px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            text-decoration: none;
            color: var(--ink);
            background: transparent;
            cursor: pointer;
            transition: all 0.25s ease;
        }

        .pill-cta:hover {
            background: var(--ink);
            color: var(--cream);
        }

        .cart-btn {
            background: var(--terracotta);
            color: #FFF8F0;
            text-decoration: none;
            padding: 9px 18px;
            border-radius: 30px;
            font-size: 12px;
            font-weight: 800;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            box-shadow: 0 6px 16px rgba(168, 56, 11, 0.28);
            transition: transform 0.2s ease, background 0.2s ease;
        }

        .cart-btn:hover {
            background: var(--terracotta-dark);
            transform: translateY(-2px);
        }

        /* ================= RESTAURANT HEADER BANNER ================= */
        .restaurant-hero {
            margin-top: 72px;
            background: radial-gradient(circle at 80% 40%, #C44614 0%, var(--terracotta) 55%, var(--terracotta-dark) 100%);
            color: #FFF8F0;
            padding: 52px 6% 58px;
            position: relative;
            overflow: hidden;
        }

        .restaurant-hero-inner {
            max-width: 1220px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: 1.25fr 0.75fr;
            gap: 36px;
            align-items: center;
        }

        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: #FFD6BA;
            text-decoration: none;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            margin-bottom: 16px;
            transition: transform 0.2s ease;
        }

        .back-link:hover {
            transform: translateX(-4px);
            color: #FFF8F0;
        }

        .rest-title {
            font-family: 'Playfair Display', serif;
            font-size: clamp(36px, 4.8vw, 56px);
            font-weight: 900;
            line-height: 1.05;
            margin-bottom: 12px;
        }

        .rest-cuisine {
            font-size: 16px;
            color: rgba(255, 248, 240, 0.9);
            margin-bottom: 20px;
        }

        .rest-meta-pills {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
        }

        .meta-pill {
            background: rgba(28, 24, 21, 0.28);
            border: 1px solid rgba(255, 248, 240, 0.25);
            backdrop-filter: blur(8px);
            padding: 8px 16px;
            border-radius: 30px;
            font-size: 12.5px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .rest-banner-photo {
            width: 100%;
            height: 230px;
            border-radius: 22px;
            overflow: hidden;
            border: 3px solid rgba(255, 248, 240, 0.35);
            box-shadow: 0 24px 48px rgba(24, 6, 0, 0.45);
        }

        .rest-banner-photo img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        /* ================= MENU SECTION ================= */
        .menu-container {
            max-width: 1220px;
            margin: 0 auto;
            padding: 40px 24px;
        }

        .section-heading {
            font-family: 'Playfair Display', serif;
            font-size: 28px;
            font-weight: 900;
            margin-bottom: 26px;
            border-left: 5px solid var(--terracotta);
            padding-left: 14px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        /* ================= MENU DISH CARDS GRID ================= */
        .menu-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 24px;
        }

        .dish-card {
            background: #FFFFFF;
            border-radius: 22px;
            overflow: hidden;
            border: 1px solid rgba(28, 24, 21, 0.07);
            box-shadow: 0 10px 28px rgba(28, 24, 21, 0.06);
            display: flex;
            flex-direction: column;
            transition: transform 0.3s cubic-bezier(0.16, 1, 0.3, 1), box-shadow 0.3s ease;
        }

        .dish-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 18px 36px rgba(168, 56, 11, 0.14);
        }

        .dish-img-box {
            position: relative;
            height: 205px;
            overflow: hidden;
        }

        .dish-img-box img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }

        .dish-card:hover .dish-img-box img {
            transform: scale(1.07);
        }

        .avail-badge {
            position: absolute;
            top: 12px;
            right: 12px;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 10.5px;
            font-weight: 800;
            letter-spacing: 0.8px;
            text-transform: uppercase;
            color: #FFFFFF;
        }

        .avail-yes { background-color: #1E7E34; }
        .avail-no { background-color: #6C757D; }

        .dish-body {
            padding: 20px;
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .dish-name {
            font-family: 'Playfair Display', serif;
            font-size: 20px;
            font-weight: 800;
            color: var(--ink);
            line-height: 1.2;
            margin-bottom: 8px;
        }

        .dish-desc {
            font-size: 13.5px;
            color: var(--ink-muted);
            line-height: 1.55;
            margin-bottom: 18px;
        }

        .dish-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-top: 14px;
            border-top: 1px solid #F0EAE0;
        }

        .dish-price {
            font-size: 18px;
            font-weight: 800;
            color: var(--ink);
        }

        .add-btn {
            background: var(--ink);
            color: var(--cream);
            border: none;
            padding: 10px 22px;
            border-radius: 25px;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 0.8px;
            text-transform: uppercase;
            cursor: pointer;
            transition: all 0.25s ease;
        }

        .add-btn:hover {
            background: var(--terracotta);
            transform: translateY(-2px);
        }

        .add-btn.disabled {
            background: #CCCCCC;
            pointer-events: none;
        }

        /* ================= SIMPLE FORM + / - STEPPER ================= */
        .qty-stepper {
            display: inline-flex;
            align-items: center;
            background: var(--terracotta);
            color: #FFF8F0;
            border-radius: 25px;
            padding: 4px 6px;
            gap: 10px;
            box-shadow: 0 6px 16px rgba(168, 56, 11, 0.28);
        }

        .qty-stepper form {
            display: inline;
            margin: 0;
        }

        .step-btn {
            width: 28px;
            height: 28px;
            border-radius: 50%;
            border: none;
            background: rgba(255, 248, 240, 0.18);
            color: #FFF8F0;
            font-size: 16px;
            font-weight: 800;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: background 0.2s ease;
        }

        .step-btn:hover {
            background: rgba(255, 248, 240, 0.34);
        }

        .step-qty {
            font-size: 14px;
            font-weight: 800;
            min-width: 18px;
            text-align: center;
        }

        /* ================= STICKY BOTTOM VIEW CART BAR ================= */
        .floating-cart-bar {
            position: fixed;
            bottom: 22px;
            left: 50%;
            transform: translateX(-50%);
            width: calc(100% - 36px);
            max-width: 680px;
            background: var(--ink);
            color: #FFF8F0;
            padding: 15px 24px;
            border-radius: 36px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 18px 40px rgba(28, 24, 21, 0.35);
            border: 1px solid rgba(255, 248, 240, 0.15);
            z-index: 999;
        }

        .floating-cart-info {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 14px;
            font-weight: 700;
        }

        .floating-cart-pill {
            background: var(--terracotta);
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 800;
        }

        .floating-view-btn {
            background: #FFF8F0;
            color: var(--ink);
            text-decoration: none;
            padding: 10px 20px;
            border-radius: 26px;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1px;
            text-transform: uppercase;
            transition: background 0.2s ease, color 0.2s ease;
        }

        .floating-view-btn:hover {
            background: var(--terracotta);
            color: #FFF8F0;
        }

        @media (max-width: 980px) {
            .menu-grid { grid-template-columns: repeat(2, 1fr); }
            .restaurant-hero-inner { grid-template-columns: 1fr; }
        }

        @media (max-width: 640px) {
            .menu-grid { grid-template-columns: 1fr; }
            .nav-links { display: none; }
        }
    </style>
</head>
<body>

    <!-- Editorial Navigation Bar -->
    <nav class="navbar">
        <a href="<%= ctx %>/home" class="brand-logo">
            <svg width="40" height="40" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
                <defs>
                    <linearGradient id="clocheGrad" x1="12" y1="14" x2="52" y2="54" gradientUnits="userSpaceOnUse">
                        <stop offset="0%" stop-color="#FF4518"/>
                        <stop offset="55%" stop-color="#FF7A00"/>
                        <stop offset="100%" stop-color="#FFB800"/>
                    </linearGradient>
                </defs>
                <circle cx="32" cy="14" r="3.2" fill="currentColor"/>
                <circle cx="32" cy="36" r="20" fill="url(#clocheGrad)" stroke="currentColor" stroke-width="2.6"/>
                <path d="M11 39C20 41 28 36 35 29" stroke="#FFF8F0" stroke-width="3.6" stroke-linecap="round"/>
                <path d="M53 33C44 31 36 36 29 43" stroke="#1C1815" stroke-width="3.4" stroke-linecap="round"/>
            </svg>
            <div class="brand-wordmark">
                <strong>CREVORA</strong>
                <span>street & artisan kitchen</span>
            </div>
        </a>

        <ul class="nav-links">
            <li><a href="<%= ctx %>/home">Home</a></li>
            <li><a href="<%= ctx %>/home#restaurants">Restaurants</a></li>
            <li><a href="<%= ctx %>/orders">My Orders</a></li>
        </ul>

        <div class="nav-actions">
            <a href="<%= ctx %>/cart.jsp" class="cart-btn">
                🛒 Cart<%= totalCartItems > 0 ? " (" + totalCartItems + ")" : "" %>
            </a>
            <a href="<%= ctx %>/login.html" class="pill-cta">Login</a>
        </div>
    </nav>

    <!-- Restaurant Hero Header -->
    <header class="restaurant-hero">
        <div class="restaurant-hero-inner">
            <div>
                <a href="<%= ctx %>/home#restaurants" class="back-link">← Back to All Restaurants</a>
                <h1 class="rest-title"><%= restName %></h1>
                <p class="rest-cuisine"><%= restCuisine %></p>
                <div class="rest-meta-pills">
                    <span class="meta-pill">★ <%= restRating %> Rating</span>
                    <span class="meta-pill">⏱ <%= restDelivery %> mins delivery</span>
                    <span class="meta-pill">📍 <%= restAddress %></span>
                </div>
            </div>
            <div class="rest-banner-photo">
                <img src="<%= restImage %>" alt="<%= restName %>">
            </div>
        </div>
    </header>

    <!-- Main Menu Section -->
    <main class="menu-container">
        <h2 class="section-heading">
            <span>Signature Menu</span>
            <span style="font-size: 14px; font-weight: 700; color: var(--terracotta);"><%= dishCount %> dish(es) available</span>
        </h2>

        <div class="menu-grid">
            <%
                if (menuList != null && !menuList.isEmpty()) {
                    for (Menu m : menuList) {
                        boolean available = m.isAvailable();
                        String dishImg = (m.getImagePath() != null && !m.getImagePath().isEmpty())
                                ? m.getImagePath()
                                : "https://images.unsplash.com/photo-1559314809-0d155014e29e?auto=format&fit=crop&w=600&q=80";

                        // Check if this dish is already in the session cart
                        int currentQty = 0;
                        if (cartItemsMap != null && sessionRestId != null && sessionRestId == m.getRestaurantID()
                                && cartItemsMap.containsKey(m.getMenuID())) {
                            currentQty = cartItemsMap.get(m.getMenuID()).getQuantity();
                        }

                        // URL to come right back to this restaurant's menu page
                        String returnUrl = "menu?restaurantId=" + m.getRestaurantID();
            %>
            <article class="dish-card">
                <div class="dish-img-box">
                    <img src="<%= dishImg %>" alt="<%= m.getItemName() %>">
                    <span class="avail-badge <%= available ? "avail-yes" : "avail-no" %>">
                        <%= available ? "Available" : "Sold Out" %>
                    </span>
                </div>
                <div class="dish-body">
                    <div>
                        <h3 class="dish-name"><%= m.getItemName() %></h3>
                        <p class="dish-desc"><%= m.getDescription() %></p>
                    </div>
                    <div class="dish-footer">
                        <span class="dish-price">₹<%= m.getPrice() %></span>

                        <% if (available) { %>
                            <% if (currentQty == 0) { %>
                                <!-- Standard Add to Cart Form -->
                                <form action="<%= ctx %>/cart" method="post">
                                    <input type="hidden" name="menuId" value="<%= m.getMenuID() %>">
                                    <input type="hidden" name="restaurantId" value="<%= m.getRestaurantID() %>">
                                    <input type="hidden" name="quantity" value="1">
                                    <input type="hidden" name="action" value="add">
                                    <input type="hidden" name="redirectTo" value="<%= returnUrl %>">
                                    <button type="submit" class="add-btn">Add to Cart</button>
                                </form>
                            <% } else { %>
                                <!-- Standard Form Stepper (- qty +) -->
                                <div class="qty-stepper">
                                    <form action="<%= ctx %>/cart" method="post">
                                        <input type="hidden" name="menuId" value="<%= m.getMenuID() %>">
                                        <input type="hidden" name="restaurantId" value="<%= m.getRestaurantID() %>">
                                        <input type="hidden" name="quantity" value="<%= currentQty - 1 %>">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="redirectTo" value="<%= returnUrl %>">
                                        <button type="submit" class="step-btn">−</button>
                                    </form>

                                    <span class="step-qty"><%= currentQty %></span>

                                    <form action="<%= ctx %>/cart" method="post">
                                        <input type="hidden" name="menuId" value="<%= m.getMenuID() %>">
                                        <input type="hidden" name="restaurantId" value="<%= m.getRestaurantID() %>">
                                        <input type="hidden" name="quantity" value="<%= currentQty + 1 %>">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="redirectTo" value="<%= returnUrl %>">
                                        <button type="submit" class="step-btn">+</button>
                                    </form>
                                </div>
                            <% } %>
                        <% } else { %>
                            <button type="button" class="add-btn disabled">Unavailable</button>
                        <% } %>
                    </div>
                </div>
            </article>
            <%
                    }
                } else {
            %>
                <div style="grid-column: 1 / -1; text-align: center; background: #FFFFFF; padding: 48px 24px; border-radius: 20px; border: 1.5px dashed rgba(168, 56, 11, 0.35);">
                    <h3 style="font-family: 'Playfair Display', serif; font-size: 24px; margin-bottom: 8px;">No dishes added for this kitchen yet</h3>
                    <p style="color: var(--ink-muted); font-size: 14px;">Insert menu rows into <code>crevora_db.menu</code> for this <code>restaurantID</code> and refresh.</p>
                </div>
            <%
                }
            %>
        </div>
    </main>

    <% if (totalCartItems > 0 && sessionRestId != null && sessionRestId == restId) { %>
        <!-- Sticky Bottom View Cart Bar -->
        <div class="floating-cart-bar">
            <div class="floating-cart-info">
                <span class="floating-cart-pill"><%= totalCartItems %> item<%= totalCartItems == 1 ? "" : "s" %></span>
                <span>₹<%= String.format("%.2f", totalCartPrice) %></span>
            </div>
            <a href="<%= ctx %>/cart.jsp" class="floating-view-btn">View Cart →</a>
        </div>
    <% } %>

    <script>
        // Intercept all Add / + / - forms on menu.jsp so the page never jumps or adds browser history entries
        document.addEventListener("submit", function (e) {
            const form = e.target;
            const actionUrl = form.getAttribute("action");
            if (!actionUrl || !actionUrl.endsWith("/cart")) return;

            e.preventDefault(); // Stop full page reload & browser history push

            const formData = new URLSearchParams(new FormData(form));

            fetch(actionUrl, {
                method: "POST",
                body: formData
            })
            .then(response => response.text())
            .then(html => {
                // Parse the updated menu.jsp HTML returned by the server
                const doc = new DOMParser().parseFromString(html, "text/html");

                // Swap only the menu grid, navbar cart button, and bottom floating bar in place
                document.querySelector(".menu-grid").innerHTML = doc.querySelector(".menu-grid").innerHTML;
                document.querySelector(".nav-actions").innerHTML = doc.querySelector(".nav-actions").innerHTML;

                const oldBar = document.querySelector(".floating-cart-bar");
                const newBar = doc.querySelector(".floating-cart-bar");
                if (oldBar) oldBar.remove();
                if (newBar) document.body.appendChild(newBar);
            });
        });
    </script>

</body>
</html>