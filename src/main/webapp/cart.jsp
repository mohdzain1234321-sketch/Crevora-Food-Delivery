<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.food.model.Cart, com.food.model.CartItem, com.food.model.User" %>
<%
    String ctx = request.getContextPath();
    Cart cart = (Cart) session.getAttribute("cart");
    Integer restaurantId = (Integer) session.getAttribute("restaurantId");
    User user = (User) session.getAttribute("user");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your Cart — Crevora</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@700;800;900&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --terracotta: #A8380B;
            --terracotta-dark: #7A2303;
            --cream: #FAF5E8;
            --ink: #1C1815;
            --ink-muted: #5C534A;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Plus Jakarta Sans', sans-serif;
            background-color: var(--cream);
            color: var(--ink);
            min-height: 100vh;
        }

        .navbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 16px 6%;
            background: rgba(250, 245, 232, 0.96);
            border-bottom: 1px solid rgba(28, 24, 21, 0.1);
        }

        .brand {
            font-family: 'Playfair Display', serif;
            font-size: 26px;
            font-weight: 900;
            color: var(--terracotta);
            text-decoration: none;
            letter-spacing: 1px;
        }

        .nav-links {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .nav-links a {
            text-decoration: none;
            color: var(--ink);
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 1.4px;
            text-transform: uppercase;
        }

        .container {
            max-width: 920px;
            margin: 42px auto;
            padding: 0 20px;
        }

        .page-title {
            font-family: 'Playfair Display', serif;
            font-size: 38px;
            font-weight: 900;
            margin-bottom: 24px;
        }

        .cart-grid {
            display: grid;
            grid-template-columns: 1.5fr 1fr;
            gap: 24px;
            align-items: start;
        }

        .card-box {
            background: #FFFFFF;
            border: 1px solid rgba(28, 24, 21, 0.1);
            border-radius: 20px;
            padding: 24px;
            box-shadow: 0 10px 26px rgba(28, 24, 21, 0.05);
        }

        .item-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 16px 0;
            border-bottom: 1px solid #EFE9DC;
            gap: 14px;
        }

        .item-row:last-child { border-bottom: none; }

        .item-name {
            font-family: 'Playfair Display', serif;
            font-size: 19px;
            font-weight: 800;
            margin-bottom: 4px;
        }

        .item-price {
            font-size: 13.5px;
            color: var(--ink-muted);
        }

        .controls {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .qty-btn {
            width: 30px;
            height: 30px;
            border-radius: 50%;
            border: 1.5px solid var(--terracotta);
            background: transparent;
            color: var(--terracotta);
            font-size: 16px;
            font-weight: 800;
            cursor: pointer;
        }

        .qty-btn:hover {
            background: var(--terracotta);
            color: #FFF8F0;
        }

        .qty-val {
            font-weight: 800;
            min-width: 22px;
            text-align: center;
        }

        .delete-btn {
            background: none;
            border: none;
            color: #B42318;
            font-size: 11.5px;
            font-weight: 700;
            text-transform: uppercase;
            cursor: pointer;
            margin-left: 6px;
        }

        .summary-title {
            font-family: 'Playfair Display', serif;
            font-size: 22px;
            font-weight: 900;
            margin-bottom: 16px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            font-size: 14px;
            color: var(--ink-muted);
            margin-bottom: 10px;
        }

        .summary-total {
            display: flex;
            justify-content: space-between;
            padding-top: 14px;
            margin-top: 12px;
            border-top: 1.5px solid #EFE9DC;
            font-size: 18px;
            font-weight: 800;
            color: var(--ink);
        }

        .btn-primary {
            display: block;
            width: 100%;
            text-align: center;
            background: var(--terracotta);
            color: #FFF8F0;
            text-decoration: none;
            padding: 14px;
            border-radius: 30px;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            margin-top: 18px;
        }

        .btn-primary:hover { background: var(--terracotta-dark); }

        .btn-secondary {
            display: block;
            width: 100%;
            text-align: center;
            border: 1.5px solid var(--terracotta);
            color: var(--terracotta);
            text-decoration: none;
            padding: 12px;
            border-radius: 30px;
            font-size: 11.5px;
            font-weight: 800;
            letter-spacing: 1.3px;
            text-transform: uppercase;
            margin-top: 10px;
        }

        .empty-box {
            text-align: center;
            background: #FFFFFF;
            padding: 56px 24px;
            border-radius: 22px;
            border: 1px solid rgba(28, 24, 21, 0.1);
        }

        @media (max-width: 760px) {
            .cart-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

    <nav class="navbar">
        <a href="<%= ctx %>/home" class="brand">CREVORA</a>
        <div class="nav-links">
            <a href="<%= ctx %>/home">Home</a>
            <% if (user != null) { %>
                <span style="font-size: 13px; font-weight: 700;">Hi, <%= user.getName() %></span>
            <% } else { %>
                <a href="<%= ctx %>/login.html">Login</a>
            <% } %>
        </div>
    </nav>

    <div class="container">
        <h1 class="page-title">Your Cart</h1>

        <% if (cart != null && !cart.getItems().isEmpty()) { %>
            <div class="cart-grid">
                <div class="card-box">
                    <% for (CartItem item : cart.getItems().values()) { %>
                        <div class="item-row">
                            <div>
                                <div class="item-name"><%= item.getItemName() %></div>
                                <div class="item-price">
                                    ₹<%= item.getPrice() %> × <%= item.getQuantity() %> =
                                    <strong>₹<%= item.getPrice() * item.getQuantity() %></strong>
                                </div>
                            </div>

                            <div class="controls">
                                <form action="<%= ctx %>/cart" method="post">
                                    <input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
                                    <input type="hidden" name="quantity" value="<%= item.getQuantity() - 1 %>">
                                    <input type="hidden" name="action" value="update">
                                    <button type="submit" class="qty-btn">−</button>
                                </form>

                                <span class="qty-val"><%= item.getQuantity() %></span>

                                <form action="<%= ctx %>/cart" method="post">
                                    <input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
                                    <input type="hidden" name="quantity" value="<%= item.getQuantity() + 1 %>">
                                    <input type="hidden" name="action" value="update">
                                    <button type="submit" class="qty-btn">+</button>
                                </form>

                                <form action="<%= ctx %>/cart" method="post">
                                    <input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
                                    <input type="hidden" name="action" value="delete">
                                    <button type="submit" class="delete-btn">Remove</button>
                                </form>
                            </div>
                        </div>
                    <% } %>
                </div>

                <div class="card-box">
                    <h2 class="summary-title">Order Summary</h2>
                    <div class="summary-row">
                        <span>Subtotal</span>
                        <span>₹<%= cart.getTotalPrice() %></span>
                    </div>
                    <div class="summary-total">
                        <span>Total</span>
                        <span>₹<%= cart.getTotalPrice() %></span>
                    </div>

                    <% if (user != null) { %>
                        <a href="<%= ctx %>/checkout.jsp" class="btn-primary">Proceed to Checkout</a>
                    <% } else { %>
                        <a href="<%= ctx %>/login.html" class="btn-primary">Login to Checkout</a>
                    <% } %>

                    <% if (restaurantId != null) { %>
                        <a href="<%= ctx %>/menu?restaurantId=<%= restaurantId %>" class="btn-secondary">Add More Items</a>
                    <% } %>
                </div>
            </div>
        <% } else { %>
            <div class="empty-box">
                <h2 style="font-family: 'Playfair Display', serif; margin-bottom: 10px;">Your cart is empty</h2>
                <p style="color: var(--ink-muted); margin-bottom: 20px;">Browse restaurants and add items to your cart.</p>
                <a href="<%= ctx %>/home" class="btn-primary" style="max-width: 240px; margin: 0 auto;">Browse Restaurants</a>
            </div>
        <% } %>
    </div>

</body>
</html>