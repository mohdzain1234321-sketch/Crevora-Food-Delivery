<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map, java.text.SimpleDateFormat" %>
<%@ page import="com.food.model.Order, com.food.model.OrderItem, com.food.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.html");
        return;
    }

    List<Order> userOrders = (List<Order>) request.getAttribute("userOrders");
    Map<Integer, List<OrderItem>> orderItemsMap = (Map<Integer, List<OrderItem>>) request.getAttribute("orderItemsMap");
    Map<Integer, String> restaurantNames = (Map<Integer, String>) request.getAttribute("restaurantNames");
    Map<Integer, String> menuNames = (Map<Integer, String>) request.getAttribute("menuNames");

    if (userOrders == null) {
        response.sendRedirect("orders");
        return;
    }

    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders — Crevora Artisan Street Kitchen</title>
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
            padding: 40px 6%;
        }
        .page-wrapper {
            max-width: 900px;
            margin: 0 auto;
        }
        .top-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            flex-wrap: wrap;
            gap: 12px;
        }
        .back-link {
            color: var(--terracotta);
            text-decoration: none;
            font-weight: 800;
            font-size: 14px;
        }
        .back-link:hover { text-decoration: underline; }
        h1 {
            font-family: 'Playfair Display', serif;
            font-size: 36px;
            font-weight: 900;
        }
        .order-card {
            background: #FFFFFF;
            border: 1.5px solid rgba(28, 24, 21, 0.1);
            border-radius: 22px;
            padding: 24px 28px;
            margin-bottom: 22px;
            box-shadow: 0 12px 28px rgba(28, 24, 21, 0.05);
        }
        .order-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            border-bottom: 1.5px solid rgba(28, 24, 21, 0.08);
            padding-bottom: 16px;
            margin-bottom: 16px;
            flex-wrap: wrap;
            gap: 12px;
        }
        .order-id {
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            color: var(--terracotta);
        }
        .restaurant-title {
            font-family: 'Playfair Display', serif;
            font-size: 22px;
            font-weight: 800;
            margin: 4px 0;
        }
        .order-date {
            font-size: 13px;
            color: var(--ink-muted);
        }
        .status-badge {
            background: #E8F5E9;
            color: #1E7E34;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 0.6px;
            text-transform: uppercase;
        }
        .item-list {
            margin-bottom: 16px;
        }
        .item-row {
            display: flex;
            justify-content: space-between;
            padding: 7px 0;
            font-size: 14px;
            border-bottom: 1px dashed rgba(28, 24, 21, 0.1);
        }
        .item-row:last-child { border-bottom: none; }
        .order-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: var(--cream);
            padding: 14px 18px;
            border-radius: 14px;
            font-size: 14px;
            flex-wrap: wrap;
            gap: 10px;
        }
        .grand-total {
            font-size: 17px;
            font-weight: 800;
            color: var(--terracotta);
        }
        .empty-state {
            background: #FFFFFF;
            border-radius: 24px;
            padding: 56px 28px;
            text-align: center;
            border: 1.5px solid rgba(28, 24, 21, 0.08);
        }
        .empty-state h2 {
            font-family: 'Playfair Display', serif;
            font-size: 28px;
            margin-bottom: 10px;
        }
        .empty-state p {
            color: var(--ink-muted);
            margin-bottom: 24px;
        }
        .browse-btn {
            display: inline-block;
            background: var(--terracotta);
            color: #FFF8F0;
            text-decoration: none;
            padding: 14px 28px;
            border-radius: 30px;
            font-size: 13px;
            font-weight: 800;
            letter-spacing: 1.4px;
            text-transform: uppercase;
        }
        .browse-btn:hover { background: var(--terracotta-dark); }
    </style>
</head>
<body>

    <div class="page-wrapper">
        <div class="top-bar">
            <div>
                <a href="home" class="back-link">← Back to Kitchens</a>
                <h1>My Order History</h1>
            </div>
        </div>

        <% if (userOrders.isEmpty()) { %>
            <div class="empty-state">
                <h2>No Orders Yet</h2>
                <p>You haven't placed any orders with Crevora yet. Explore our artisan kitchens to get started!</p>
                <a href="home" class="browse-btn">Browse Restaurants →</a>
            </div>
        <% } else { %>
            <% for (Order order : userOrders) {
                String restName = restaurantNames != null && restaurantNames.containsKey(order.getRestaurantID())
                    ? restaurantNames.get(order.getRestaurantID())
                    : "Restaurant #" + order.getRestaurantID();
                List<OrderItem> items = orderItemsMap != null ? orderItemsMap.get(order.getOrderID()) : null;
            %>
                <div class="order-card">
                    <div class="order-header">
                        <div>
                            <div class="order-id">Order #CRV-<%= order.getOrderID() %></div>
                            <div class="restaurant-title"><%= restName %></div>
                            <div class="order-date">
                                Placed on <%= order.getOrderDate() != null ? sdf.format(order.getOrderDate()) : "Recent" %>
                            </div>
                        </div>
                        <span class="status-badge"><%= order.getStatus() %></span>
                    </div>

                    <div class="item-list">
                        <% if (items != null) {
                            for (OrderItem item : items) {
                                String dishName = menuNames != null && menuNames.containsKey(item.getMenuID())
                                    ? menuNames.get(item.getMenuID())
                                    : "Dish #" + item.getMenuID();
                        %>
                            <div class="item-row">
                                <span><%= dishName %> × <%= item.getQuantity() %></span>
                                <strong>₹<%= String.format("%.2f", item.getItemTotal()) %></strong>
                            </div>
                        <%  }
                           } %>
                    </div>

                    <div class="order-footer">
                        <span>Payment: <strong><%= order.getPaymentMethod() %></strong></span>
                        <span class="grand-total">Total Paid: ₹<%= String.format("%.2f", order.getTotalAmount()) %></span>
                    </div>
                </div>
            <% } %>
        <% } %>
    </div>

</body>
</html>