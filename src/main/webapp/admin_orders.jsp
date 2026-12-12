<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.food.model.Order, com.food.model.User" %>
<%
    User admin = (User) session.getAttribute("user");
    if (admin == null || admin.getRole() == null || !admin.getRole().toLowerCase().contains("admin")) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Order> orders = (List<Order>) request.getAttribute("orders");
    Map<Integer, String> restaurantNames = (Map<Integer, String>) request.getAttribute("restaurantNames");
    Map<Integer, User> customerMap = (Map<Integer, User>) request.getAttribute("customerMap");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Orders & Kitchen Queue — Crevora</title>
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
            max-width: 1180px;
            margin: 0 auto 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }
        .back-link {
            text-decoration: none;
            font-weight: 800;
            color: var(--terracotta);
            font-size: 13.5px;
        }
        .logout-btn {
            background: #FFFFFF;
            color: var(--terracotta);
            border: 1.5px solid var(--terracotta);
            padding: 9px 18px;
            border-radius: 25px;
            font-size: 12px;
            font-weight: 800;
            text-decoration: none;
            text-transform: uppercase;
        }
        .table-card {
            max-width: 1180px;
            margin: 0 auto;
            background: #FFFFFF;
            border-radius: 24px;
            padding: 26px;
            border: 1.5px solid rgba(28, 24, 21, 0.08);
            box-shadow: 0 14px 34px rgba(28, 24, 21, 0.05);
            overflow-x: auto;
        }
        table { width: 100%; border-collapse: collapse; min-width: 820px; }
        th {
            text-align: left;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: var(--ink-muted);
            padding: 12px 14px;
            border-bottom: 2px solid rgba(28, 24, 21, 0.08);
        }
        td {
            padding: 16px 14px;
            border-bottom: 1px solid rgba(28, 24, 21, 0.06);
            font-size: 13.5px;
            vertical-align: middle;
        }
        .badge {
            display: inline-block;
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
        }
        .status-Confirmed { background: #FFF3CD; color: #856404; }
        .status-Preparing { background: #FFE5D9; color: #A8380B; }
        .status-Ready { background: #E0F2FE; color: #0369A1; }
        .status-Out { background: #EDE9FE; color: #5B21B6; }
        .status-Delivered { background: #DCFCE7; color: #166534; }
        .status-Cancelled { background: #FEE2E2; color: #991B1B; }

        .action-form { display: flex; gap: 8px; align-items: center; }
        select {
            padding: 8px 12px;
            border-radius: 10px;
            border: 1.5px solid rgba(28, 24, 21, 0.16);
            font-family: inherit;
            font-size: 12.5px;
            font-weight: 600;
        }
        .update-btn {
            background: var(--terracotta);
            color: #FFF8F0;
            border: none;
            padding: 9px 14px;
            border-radius: 10px;
            font-size: 12px;
            font-weight: 800;
            cursor: pointer;
        }
        .update-btn:hover { background: var(--terracotta-dark); }
    </style>
</head>
<body>

    <div class="topbar">
        <a href="admin-dashboard" class="back-link">← Back to Super Admin Dashboard</a>
        <div style="display:flex; align-items:center; gap:14px;">
            <span style="font-size:13px; font-weight:700;">Chef / Admin: <%= admin.getName() %></span>
            <a href="logout" class="logout-btn">Log Out</a>
        </div>
    </div>

    <div class="table-card">
        <h2 style="font-family:'Playfair Display', serif; font-size:26px; margin-bottom:18px;">Orders & Kitchen Queue</h2>
        <table>
            <thead>
                <tr>
                    <th>Order ID</th>
                    <th>Restaurant</th>
                    <th>Customer & Address</th>
                    <th>Amount & Payment</th>
                    <th>Current Status</th>
                    <th>Kitchen Action</th>
                </tr>
            </thead>
            <tbody>
                <% if (orders != null && !orders.isEmpty()) {
                    for (Order o : orders) {
                        User cust = (customerMap != null) ? customerMap.get(o.getId()) : null;
                        String restName = (restaurantNames != null && restaurantNames.containsKey(o.getRestaurantID()))
                                ? restaurantNames.get(o.getRestaurantID()) : ("Restaurant #" + o.getRestaurantID());
                        String st = o.getStatus() != null ? o.getStatus() : "Confirmed";
                        String badgeClass = st.startsWith("Ready") ? "status-Ready" : (st.startsWith("Out") ? "status-Out" : "status-" + st);
                %>
                <tr>
                    <td><strong>#CRV-<%= o.getOrderID() %></strong></td>
                    <td><strong><%= restName %></strong></td>
                    <td>
                        <strong><%= cust != null ? cust.getName() : "Customer #" + o.getId() %></strong><br>
                        <span style="font-size:12px; color:var(--ink-muted);">
                            <%= (cust != null && cust.getAddress() != null) ? cust.getAddress() : "Address on file" %>
                        </span>
                    </td>
                    <td>
                        <strong>₹<%= String.format("%.2f", o.getTotalAmount()) %></strong><br>
                        <span style="font-size:11.5px; color:var(--ink-muted);"><%= o.getPaymentMethod() %></span>
                    </td>
                    <td><span class="badge <%= badgeClass %>"><%= st %></span></td>
                    <td>
                        <form action="admin-orders" method="post" class="action-form">
                            <input type="hidden" name="orderId" value="<%= o.getOrderID() %>">
                            <select name="status">
                                <option value="Confirmed" <%= "Confirmed".equals(st) ? "selected" : "" %>>Confirmed</option>
                                <option value="Preparing" <%= "Preparing".equals(st) ? "selected" : "" %>>Preparing</option>
                                <option value="Ready for Pickup" <%= "Ready for Pickup".equals(st) ? "selected" : "" %>>Ready for Pickup</option>
                                <option value="Cancelled" <%= "Cancelled".equals(st) ? "selected" : "" %>>Cancelled</option>
                            </select>
                            <button type="submit" class="update-btn">Update</button>
                        </form>
                    </td>
                </tr>
                <% } } else { %>
                <tr>
                    <td colspan="6" style="text-align:center; padding:30px; color:var(--ink-muted);">No orders placed yet.</td>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>

</body>
</html>