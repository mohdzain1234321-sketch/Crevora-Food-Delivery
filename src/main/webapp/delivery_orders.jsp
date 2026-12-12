<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.food.model.Order, com.food.model.Restaurant, com.food.model.User" %>
<%
    User agent = (User) session.getAttribute("user");
    if (agent == null || agent.getRole() == null ||
            (!agent.getRole().toLowerCase().contains("delivery") && !agent.getRole().toLowerCase().contains("agent"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Order> deliveryQueue = (List<Order>) request.getAttribute("deliveryQueue");
    Map<Integer, Restaurant> restaurantMap = (Map<Integer, Restaurant>) request.getAttribute("restaurantMap");
    Map<Integer, User> customerMap = (Map<Integer, User>) request.getAttribute("customerMap");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Delivery Partner Hub — Crevora</title>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@800;900&family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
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
            background: var(--cream);
            color: var(--ink);
            padding: 32px 6%;
        }
        .topbar {
            max-width: 960px;
            margin: 0 auto 28px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }
        .brand {
            font-family: 'Playfair Display', serif;
            font-size: 28px;
            font-weight: 900;
            color: var(--terracotta);
        }
        .brand span {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            background: #1E7E34;
            color: #FFFFFF;
            padding: 5px 11px;
            border-radius: 20px;
            margin-left: 10px;
            vertical-align: middle;
        }
        .logout-btn {
            background: #FFFFFF;
            color: var(--terracotta);
            border: 1.5px solid var(--terracotta);
            padding: 9px 18px;
            border-radius: 24px;
            font-size: 12px;
            font-weight: 800;
            text-decoration: none;
            text-transform: uppercase;
        }
        .logout-btn:hover { background: var(--terracotta); color: #FFF8F0; }
        .queue-list {
            max-width: 960px;
            margin: 0 auto;
            display: grid;
            gap: 18px;
        }
        .order-card {
            background: #FFFFFF;
            border-radius: 22px;
            padding: 24px 26px;
            border: 1.5px solid rgba(28, 24, 21, 0.09);
            box-shadow: 0 12px 28px rgba(28, 24, 21, 0.05);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 18px;
        }
        .status-chip {
            display: inline-block;
            font-size: 10.5px;
            font-weight: 800;
            padding: 3px 9px;
            border-radius: 12px;
            background: #FFF3EC;
            color: var(--terracotta);
            margin-left: 8px;
            text-transform: uppercase;
        }
        .route-box {
            margin-top: 10px;
            padding: 12px 14px;
            background: var(--cream);
            border-radius: 14px;
            font-size: 13px;
            line-height: 1.6;
        }
        .action-btn {
            border: none;
            padding: 14px 22px;
            border-radius: 28px;
            font-size: 12.5px;
            font-weight: 800;
            letter-spacing: 1px;
            text-transform: uppercase;
            cursor: pointer;
            color: #FFFFFF;
        }
        .btn-pickup { background: var(--terracotta); box-shadow: 0 8px 20px rgba(168, 56, 11, 0.25); }
        .btn-pickup:hover { background: var(--terracotta-dark); }
        .btn-deliver { background: #1E7E34; box-shadow: 0 8px 20px rgba(30, 126, 52, 0.25); }
        .btn-deliver:hover { background: #166534; }
        .done-tag {
            background: #DCFCE7;
            color: #166534;
            padding: 10px 18px;
            border-radius: 24px;
            font-size: 12px;
            font-weight: 800;
        }
    </style>
</head>
<body>

    <div class="topbar">
        <div class="brand">Crevora <span>Rider Partner Hub</span></div>
        <div style="display:flex; align-items:center; gap:14px;">
            <span style="font-size:13px; font-weight:700;">🛵 Rider: <%= agent.getName() %></span>
            <a href="logout" class="logout-btn">Log Out</a>
        </div>
    </div>

    <div class="queue-list">
        <% if (deliveryQueue != null && !deliveryQueue.isEmpty()) {
            for (Order o : deliveryQueue) {
                Restaurant rest = (restaurantMap != null) ? restaurantMap.get(o.getRestaurantID()) : null;
                User cust = (customerMap != null) ? customerMap.get(o.getId()) : null;
                String st = o.getStatus() != null ? o.getStatus() : "Confirmed";
        %>
        <div class="order-card">
            <div style="flex: 1; min-width: 260px;">
                <div style="font-size:12px; font-weight:800; color:var(--terracotta); text-transform:uppercase;">
                    Order #CRV-<%= o.getOrderID() %> • ₹<%= String.format("%.2f", o.getTotalAmount()) %> (<%= o.getPaymentMethod() %>)
                    <span class="status-chip"><%= st %></span>
                </div>
                <div class="route-box">
                    <div><strong>🍳 Pickup:</strong> <%= rest != null ? rest.getName() + " (" + rest.getAddress() + ")" : "Kitchen #" + o.getRestaurantID() %></div>
                    <div><strong>🏠 Drop-off:</strong> <%= cust != null ? cust.getName() + " — " + cust.getAddress() + " (📞 " + cust.getPhone() + ")" : "Customer #" + o.getId() %></div>
                </div>
            </div>

            <div>
                <% if ("Delivered".equalsIgnoreCase(st)) { %>
                    <span class="done-tag">✓ Delivered</span>
                <% } else if ("Out for Delivery".equalsIgnoreCase(st)) { %>
                    <form action="delivery-orders" method="post">
                        <input type="hidden" name="orderId" value="<%= o.getOrderID() %>">
                        <input type="hidden" name="status" value="Delivered">
                        <button type="submit" class="action-btn btn-deliver">✓ Mark Delivered</button>
                    </form>
                <% } else { %>
                    <form action="delivery-orders" method="post">
                        <input type="hidden" name="orderId" value="<%= o.getOrderID() %>">
                        <input type="hidden" name="status" value="Out for Delivery">
                        <button type="submit" class="action-btn btn-pickup">🛵 Accept & Pick Up →</button>
                    </form>
                <% } %>
            </div>
        </div>
        <% } } else { %>
        <div class="order-card" style="justify-content:center; text-align:center; padding:42px;">
            <div>
                <h3 style="font-family:'Playfair Display', serif; font-size:22px; margin-bottom:6px;">No Active Orders Yet</h3>
                <p style="font-size:13.5px; color:var(--ink-muted);">New customer orders will appear here automatically.</p>
            </div>
        </div>
        <% } %>
    </div>

</body>
</html>