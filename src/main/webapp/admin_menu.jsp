<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.food.model.Restaurant, com.food.model.Menu, com.food.model.User" %>
<%
    User admin = (User) session.getAttribute("user");
    if (admin == null || admin.getRole() == null || !admin.getRole().toLowerCase().contains("admin")) {
        response.sendRedirect("login.jsp");
        return;
    }
    Restaurant restaurant = (Restaurant) request.getAttribute("restaurant");
    List<Menu> menus = (List<Menu>) request.getAttribute("menus");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Menu — <%= restaurant != null ? restaurant.getName() : "Crevora" %></title>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@800;900&family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --terracotta: #A8380B; --cream: #FAF5E8; --ink: #1C1815; --ink-muted: #5C534A; }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: var(--cream); color: var(--ink); padding: 32px 6%; }
        .container { max-width: 1080px; margin: 0 auto; }
        .topbar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; flex-wrap: wrap; gap: 12px; }
        .back-link { text-decoration: none; font-weight: 800; color: var(--terracotta); font-size: 13.5px; }
        .panel { background: #FFFFFF; border-radius: 22px; padding: 26px; border: 1.5px solid rgba(28, 24, 21, 0.08); }
        .primary-btn { background: var(--terracotta); color: #FFF8F0; border: none; padding: 11px 20px; border-radius: 12px; font-size: 13px; font-weight: 800; cursor: pointer; }
        table { width: 100%; border-collapse: collapse; margin-top: 16px; }
        th { text-align: left; font-size: 11.5px; font-weight: 800; color: var(--ink-muted); padding: 12px 10px; border-bottom: 1.5px solid rgba(28, 24, 21, 0.08); }
        td { padding: 14px 10px; border-bottom: 1px solid rgba(28, 24, 21, 0.06); font-size: 13.5px; vertical-align: middle; }
        .dish-thumb { width: 46px; height: 46px; border-radius: 10px; object-fit: cover; margin-right: 12px; }
        .pill { padding: 4px 10px; border-radius: 20px; font-size: 11px; font-weight: 800; }
        .in-stock { background: #DCFCE7; color: #166534; }
        .out-stock { background: #FEE2E2; color: #991B1B; }
        .btn-sm { padding: 6px 11px; border-radius: 8px; font-size: 12px; font-weight: 700; cursor: pointer; border: 1.5px solid rgba(28, 24, 21, 0.15); background: #FFFFFF; }
        .modal-backdrop { display: none; position: fixed; inset: 0; background: rgba(28, 24, 21, 0.55); align-items: center; justify-content: center; z-index: 100; }
        .modal-box { background: #FFFFFF; border-radius: 22px; padding: 28px; max-width: 440px; width: 100%; }
        .form-group { margin-bottom: 12px; }
        .form-group label { display: block; font-size: 12px; font-weight: 700; margin-bottom: 4px; }
        .form-group input { width: 100%; padding: 10px; border-radius: 10px; border: 1.5px solid rgba(28, 24, 21, 0.15); }
    </style>
</head>
<body>
<div class="container">
    <div class="topbar">
        <a href="admin-dashboard" class="back-link">← Back to Super Admin Dashboard</a>
        <button class="primary-btn" onclick="document.getElementById('addDishModal').style.display='flex'">+ Add Menu Item</button>
    </div>

    <div class="panel">
        <h2 style="font-family:'Playfair Display', serif; font-size:26px;">
            Menu Catalog — <%= restaurant != null ? restaurant.getName() : "" %>
        </h2>
        <p style="font-size:13px; color:var(--ink-muted); margin-top:4px;"><%= restaurant != null ? restaurant.getAddress() : "" %></p>

        <table>
            <thead>
                <tr>
                    <th>Dish</th>
                    <th>Description</th>
                    <th>Price</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% if (menus != null && !menus.isEmpty()) {
                    for (Menu m : menus) { %>
                <tr>
                    <td>
                        <div style="display:flex; align-items:center;">
                            <img src="<%= m.getImagePath() %>" class="dish-thumb" onerror="this.src='https://via.placeholder.com/46'">
                            <strong><%= m.getItemName() %></strong>
                        </div>
                    </td>
                    <td style="max-width:260px; color:var(--ink-muted);"><%= m.getDescription() %></td>
                    <td><strong>₹<%= m.getPrice() %></strong></td>
                    <td>
                        <span class="pill <%= m.isAvailable() ? "in-stock" : "out-stock" %>">
                            <%= m.isAvailable() ? "AVAILABLE" : "DEACTIVATED" %>
                        </span>
                    </td>
                    <td>
                        <div style="display:flex; gap:6px;">
                            <button type="button" class="btn-sm"
                                onclick="openEditDish('<%= m.getMenuID() %>', '<%= m.getItemName().replace("'", "\\'") %>', '<%= m.getDescription().replace("'", "\\'") %>', '<%= m.getPrice() %>', '<%= m.getImagePath() %>')">
                                Edit
                            </button>
                            <form action="admin-menu" method="post" style="display:inline;">
                                <input type="hidden" name="action" value="toggle">
                                <input type="hidden" name="restaurantId" value="<%= restaurant.getRestaurantID() %>">
                                <input type="hidden" name="menuId" value="<%= m.getMenuID() %>">
                                <button type="submit" class="btn-sm"><%= m.isAvailable() ? "Deactivate" : "Activate" %></button>
                            </form>
                            <form action="admin-menu" method="post" style="display:inline;" onsubmit="return confirm('Delete this dish?');">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="restaurantId" value="<%= restaurant.getRestaurantID() %>">
                                <input type="hidden" name="menuId" value="<%= m.getMenuID() %>">
                                <button type="submit" class="btn-sm" style="color:#DC2626;">Delete</button>
                            </form>
                        </div>
                    </td>
                </tr>
                <% } } else { %>
                <tr><td colspan="5" style="text-align:center; padding:26px; color:var(--ink-muted);">No dishes in this menu yet. Click "+ Add Menu Item" above!</td></tr>
                <% } %>
            </tbody>
        </table>
    </div>
</div>

<!-- Add Dish Modal -->
<div id="addDishModal" class="modal-backdrop">
    <div class="modal-box">
        <h3 style="font-family:'Playfair Display', serif; font-size:22px; margin-bottom:14px;">Add Menu Dish</h3>
        <form action="admin-menu" method="post">
            <input type="hidden" name="action" value="add">
            <input type="hidden" name="restaurantId" value="<%= restaurant != null ? restaurant.getRestaurantID() : 0 %>">
            <div class="form-group"><label>Item Name</label><input type="text" name="itemName" required></div>
            <div class="form-group"><label>Description</label><input type="text" name="description" required></div>
            <div class="form-group"><label>Price (₹)</label><input type="number" step="0.01" name="price" required></div>
            <div class="form-group"><label>Image URL / Path</label><input type="text" name="imagePath" required></div>
            <div style="display:flex; gap:10px; margin-top:16px;">
                <button type="submit" class="primary-btn" style="flex:1;">Save Dish</button>
                <button type="button" class="btn-sm" onclick="document.getElementById('addDishModal').style.display='none'">Cancel</button>
            </div>
        </form>
    </div>
</div>

<!-- Edit Dish Modal -->
<div id="editDishModal" class="modal-backdrop">
    <div class="modal-box">
        <h3 style="font-family:'Playfair Display', serif; font-size:22px; margin-bottom:14px;">Edit Menu Dish</h3>
        <form action="admin-menu" method="post">
            <input type="hidden" name="action" value="edit">
            <input type="hidden" name="restaurantId" value="<%= restaurant != null ? restaurant.getRestaurantID() : 0 %>">
            <input type="hidden" id="editMenuId" name="menuId">
            <div class="form-group"><label>Item Name</label><input type="text" id="editItemName" name="itemName" required></div>
            <div class="form-group"><label>Description</label><input type="text" id="editDesc" name="description" required></div>
            <div class="form-group"><label>Price (₹)</label><input type="number" step="0.01" id="editPrice" name="price" required></div>
            <div class="form-group"><label>Image URL / Path</label><input type="text" id="editDishImg" name="imagePath" required></div>
            <div style="display:flex; gap:10px; margin-top:16px;">
                <button type="submit" class="primary-btn" style="flex:1;">Update Dish</button>
                <button type="button" class="btn-sm" onclick="document.getElementById('editDishModal').style.display='none'">Cancel</button>
            </div>
        </form>
    </div>
</div>

<script>
    function openEditDish(id, name, desc, price, img) {
        document.getElementById('editMenuId').value = id;
        document.getElementById('editItemName').value = name;
        document.getElementById('editDesc').value = desc;
        document.getElementById('editPrice').value = price;
        document.getElementById('editDishImg').value = img;
        document.getElementById('editDishModal').style.display = 'flex';
    }
</script>
</body>
</html>