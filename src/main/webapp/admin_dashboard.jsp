<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.food.model.Restaurant, com.food.model.User" %>
<%
    User admin = (User) session.getAttribute("user");
    if (admin == null || admin.getRole() == null || !admin.getRole().toLowerCase().contains("admin")) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Restaurant> restaurants = (List<Restaurant>) request.getAttribute("restaurants");
    Map<Integer, Integer> menuCounts = (Map<Integer, Integer>) request.getAttribute("menuCounts");
    List<User> allUsers = (List<User>) request.getAttribute("allUsers");
    int activeRestaurants = (Integer) request.getAttribute("activeRestaurants");
    int totalOrders = (Integer) request.getAttribute("totalOrders");
    double totalRevenue = (Double) request.getAttribute("totalRevenue");
    int activeRiders = (Integer) request.getAttribute("activeRiders");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Super Admin Command Center — Crevora</title>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@800;900&family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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
            display: flex;
            min-height: 100vh;
        }
        /* Left Sidebar */
        .sidebar {
            width: 250px;
            background: #FFFFFF;
            border-right: 1.5px solid rgba(28, 24, 21, 0.08);
            padding: 28px 20px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: fixed;
            top: 0; bottom: 0; left: 0;
        }
        .brand {
            font-family: 'Playfair Display', serif;
            font-size: 28px;
            font-weight: 900;
            color: var(--terracotta);
            margin-bottom: 4px;
        }
        .sub-brand {
            font-size: 10px;
            font-weight: 800;
            letter-spacing: 1.6px;
            color: var(--ink-muted);
            text-transform: uppercase;
            margin-bottom: 30px;
        }
        .nav-link {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 12px 14px;
            border-radius: 12px;
            text-decoration: none;
            font-size: 13.5px;
            font-weight: 700;
            color: var(--ink-muted);
            margin-bottom: 6px;
            cursor: pointer;
            border: none;
            background: transparent;
            width: 100%;
            text-align: left;
        }
        .nav-link.active, .nav-link:hover {
            background: #FFF3EC;
            color: var(--terracotta);
        }
        .logout-link {
            display: block;
            text-align: center;
            padding: 11px;
            border-radius: 12px;
            border: 1.5px solid var(--terracotta);
            color: var(--terracotta);
            text-decoration: none;
            font-size: 12px;
            font-weight: 800;
            text-transform: uppercase;
        }
        .logout-link:hover { background: var(--terracotta); color: #FFF8F0; }

        /* Main Area */
        .main {
            margin-left: 250px;
            flex: 1;
            padding: 32px 4%;
        }
        .header-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
        }
        .admin-pill {
            background: #FFFFFF;
            padding: 8px 16px;
            border-radius: 30px;
            font-size: 13px;
            font-weight: 700;
            border: 1.5px solid rgba(28, 24, 21, 0.08);
        }

        /* KPI + Chart Grid */
        .top-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr) 1.4fr;
            gap: 16px;
            margin-bottom: 28px;
        }
        .kpi-card {
            background: #FFFFFF;
            border-radius: 18px;
            padding: 18px 20px;
            border: 1.5px solid rgba(28, 24, 21, 0.07);
            box-shadow: 0 8px 20px rgba(28, 24, 21, 0.03);
        }
        .kpi-label { font-size: 11.5px; font-weight: 700; color: var(--ink-muted); }
        .kpi-val { font-family: 'Playfair Display', serif; font-size: 26px; font-weight: 900; margin-top: 6px; }
        .kpi-sub { font-size: 11px; font-weight: 700; color: #166534; margin-top: 4px; }

        /* Panel Card */
        .panel {
            background: #FFFFFF;
            border-radius: 22px;
            padding: 24px;
            border: 1.5px solid rgba(28, 24, 21, 0.08);
            box-shadow: 0 12px 30px rgba(28, 24, 21, 0.04);
            margin-bottom: 28px;
        }
        .panel-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
            flex-wrap: wrap;
            gap: 12px;
        }
        .panel-title { font-family: 'Playfair Display', serif; font-size: 24px; font-weight: 900; }
        .primary-btn {
            background: var(--terracotta);
            color: #FFF8F0;
            border: none;
            padding: 11px 20px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 800;
            cursor: pointer;
        }
        .primary-btn:hover { background: var(--terracotta-dark); }

        table { width: 100%; border-collapse: collapse; }
        th {
            text-align: left;
            font-size: 11.5px;
            font-weight: 800;
            color: var(--ink-muted);
            padding: 12px 10px;
            border-bottom: 1.5px solid rgba(28, 24, 21, 0.08);
        }
        td {
            padding: 14px 10px;
            border-bottom: 1px solid rgba(28, 24, 21, 0.06);
            font-size: 13.5px;
            vertical-align: middle;
        }
        .rest-thumb {
            width: 48px; height: 48px; border-radius: 12px; object-fit: cover; margin-right: 12px;
        }
        .status-pill {
            padding: 4px 11px; border-radius: 20px; font-size: 11px; font-weight: 800; text-transform: uppercase;
        }
        .active-pill { background: #DCFCE7; color: #166534; }
        .paused-pill { background: #F3F4F6; color: #4B5563; }

        .btn-sm {
            padding: 7px 12px; border-radius: 8px; font-size: 12px; font-weight: 700; cursor: pointer; text-decoration: none; display: inline-block;
        }
        .btn-menu { background: var(--terracotta); color: #FFFFFF; border: none; }
        .btn-edit { background: #FFFFFF; color: #D97706; border: 1.5px solid #FCD34D; }
        .btn-toggle { background: #FFFFFF; color: #DC2626; border: 1.5px solid #FCA5A5; }
        .btn-del { background: #FEE2E2; color: #991B1B; border: none; }

        /* Modal */
        .modal-backdrop {
            display: none; position: fixed; inset: 0; background: rgba(28, 24, 21, 0.55);
            align-items: center; justify-content: center; z-index: 100; padding: 20px;
        }
        .modal-box {
            background: #FFFFFF; border-radius: 22px; padding: 28px; max-width: 460px; width: 100%;
        }
        .form-group { margin-bottom: 12px; }
        .form-group label { display: block; font-size: 12px; font-weight: 700; margin-bottom: 4px; }
        .form-group input {
            width: 100%; padding: 10px 12px; border-radius: 10px; border: 1.5px solid rgba(28, 24, 21, 0.15);
            font-family: inherit; font-size: 13.5px;
        }
    </style>
</head>
<body>

    <aside class="sidebar">
        <div>
            <div class="brand">Crevora</div>
            <div class="sub-brand">Super Admin Command</div>
            <button class="nav-link active" onclick="showSection('restaurantsSection', this)">🍽️ Manage Restaurants</button>
            <a href="admin-orders" class="nav-link">📦 Orders & Kitchen Queue</a>
            <button class="nav-link" onclick="showSection('usersSection', this)">👥 Customers & Riders</button>
        </div>
        <a href="logout" class="logout-link">Log Out</a>
    </aside>

    <main class="main">
        <div class="header-row">
            <h2 style="font-family:'Playfair Display', serif; font-size:26px;">Command Overview</h2>
            <div class="admin-pill">👨‍🍳 Chef Administrator: <%= admin.getName() %></div>
        </div>

        <div class="top-grid">
            <div class="kpi-card">
                <div class="kpi-label">Total Revenue</div>
                <div class="kpi-val">₹<%= String.format("%.0f", totalRevenue) %></div>
                <div class="kpi-sub">+12% this week</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Active Restaurants</div>
                <div class="kpi-val"><%= activeRestaurants %> / <%= restaurants != null ? restaurants.size() : 0 %></div>
                <div class="kpi-sub">Live on platform</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Total Orders</div>
                <div class="kpi-val"><%= totalOrders %></div>
                <div class="kpi-sub">All-time processed</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Delivery Riders</div>
                <div class="kpi-val"><%= activeRiders %></div>
                <div class="kpi-sub">Registered partners</div>
            </div>
            <div class="kpi-card" style="position:relative;">
                <div style="display:flex; justify-content:space-between; align-items:center;">
                    <div class="kpi-label">Sales Trend (Live DB)</div>
                    <span style="font-size:10px; font-weight:800; color:#A8380B; background:#FFF3EC; padding:2px 7px; border-radius:8px;">LIVE</span>
                </div>
                <div style="height:68px; margin-top:6px;">
                    <canvas id="salesTrendChart"></canvas>
                </div>
            </div>
        </div>

        <!-- Section 1: Manage Restaurants -->
        <div id="restaurantsSection" class="panel">
            <div class="panel-head">
                <div class="panel-title">Manage Restaurants</div>
                <button class="primary-btn" onclick="openModal('addModal')">+ Add New Restaurant</button>
            </div>
            <table>
                <thead>
                    <tr>
                        <th>Restaurant</th>
                        <th>Location</th>
                        <th>Cuisine Type</th>
                        <th>Status</th>
                        <th>No. of Items</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (restaurants != null) {
                        for (Restaurant r : restaurants) {
                            int itemCount = (menuCounts != null && menuCounts.containsKey(r.getRestaurantID())) ? menuCounts.get(r.getRestaurantID()) : 0;
                    %>
                    <tr>
                        <td>
                            <div style="display:flex; align-items:center;">
                                <img src="<%= r.getImagePath() %>" class="rest-thumb" onerror="this.src='https://via.placeholder.com/48'">
                                <div>
                                    <strong><%= r.getName() %></strong><br>
                                    <span style="font-size:11.5px; color:var(--ink-muted);">ID: #RES-<%= r.getRestaurantID() %> • ⭐ <%= r.getRating() %></span>
                                </div>
                            </div>
                        </td>
                        <td><%= r.getAddress() %></td>
                        <td><%= r.getCuisineType() %></td>
                        <td>
                            <span class="status-pill <%= r.isActive() ? "active-pill" : "paused-pill" %>">
                                <%= r.isActive() ? "ACTIVE" : "PAUSED" %>
                            </span>
                        </td>
                        <td><strong><%= itemCount %> items</strong></td>
                        <td>
                            <div style="display:flex; gap:6px; flex-wrap:wrap;">
                                <a href="admin-menu?restaurantId=<%= r.getRestaurantID() %>" class="btn-sm btn-menu">View Menu</a>
                                <button type="button" class="btn-sm btn-edit"
                                    onclick="openEditModal('<%= r.getRestaurantID() %>', '<%= r.getName().replace("'", "\\'") %>', '<%= r.getCuisineType().replace("'", "\\'") %>', '<%= r.getDeliveryTime() %>', '<%= r.getAddress().replace("'", "\\'") %>', '<%= r.getRating() %>', '<%= r.getImagePath() %>')">
                                    Edit
                                </button>
                                <form action="admin-dashboard" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="toggle">
                                    <input type="hidden" name="restaurantId" value="<%= r.getRestaurantID() %>">
                                    <button type="submit" class="btn-sm btn-toggle"><%= r.isActive() ? "Deactivate" : "Activate" %></button>
                                </form>
                                <form action="admin-dashboard" method="post" style="display:inline;" onsubmit="return confirm('Delete this restaurant permanently?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="restaurantId" value="<%= r.getRestaurantID() %>">
                                    <button type="submit" class="btn-sm btn-del">Delete</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>

        <!-- Section 2: Customers & Delivery Partners -->
        <div id="usersSection" class="panel" style="display:none;">
            <div class="panel-head">
                <div class="panel-title">Customers & Delivery Partners</div>
            </div>
            <table>
                <thead>
                    <tr>
                        <th>User ID</th>
                        <th>Name</th>
                        <th>Email & Phone</th>
                        <th>Address</th>
                        <th>Role</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (allUsers != null) {
                        for (User u : allUsers) { %>
                    <tr>
                        <td><strong>#USR-<%= u.getId() %></strong></td>
                        <td><strong><%= u.getName() %></strong></td>
                        <td><%= u.getEmail() %><br><span style="font-size:12px; color:var(--ink-muted);"><%= u.getPhone() %></span></td>
                        <td><%= u.getAddress() != null ? u.getAddress() : "—" %></td>
                        <td><span class="status-pill active-pill"><%= u.getRole() %></span></td>
                    </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
    </main>

    <!-- Add Restaurant Modal -->
    <div id="addModal" class="modal-backdrop">
        <div class="modal-box">
            <h3 style="font-family:'Playfair Display', serif; font-size:22px; margin-bottom:14px;">Add New Restaurant</h3>
            <form action="admin-dashboard" method="post">
                <input type="hidden" name="action" value="add">
                <div class="form-group"><label>Restaurant Name</label><input type="text" name="name" required></div>
                <div class="form-group"><label>Cuisine Type</label><input type="text" name="cuisineType" placeholder="North Indian, Biryani" required></div>
                <div class="form-group"><label>Delivery Time (mins)</label><input type="number" name="deliveryTime" value="30" required></div>
                <div class="form-group"><label>Location / Address</label><input type="text" name="address" placeholder="Koramangala, Bengaluru" required></div>
                <div class="form-group"><label>Rating</label><input type="text" name="rating" value="4.5" required></div>
                <div class="form-group"><label>Image URL / Path</label><input type="text" name="imagePath" placeholder="https://..." required></div>
                <div style="display:flex; gap:10px; margin-top:16px;">
                    <button type="submit" class="primary-btn" style="flex:1;">Save Restaurant</button>
                    <button type="button" class="btn-sm btn-toggle" onclick="closeModal('addModal')">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Edit Restaurant Modal -->
    <div id="editModal" class="modal-backdrop">
        <div class="modal-box">
            <h3 style="font-family:'Playfair Display', serif; font-size:22px; margin-bottom:14px;">Edit Restaurant</h3>
            <form action="admin-dashboard" method="post">
                <input type="hidden" name="action" value="edit">
                <input type="hidden" id="editId" name="restaurantId">
                <div class="form-group"><label>Restaurant Name</label><input type="text" id="editName" name="name" required></div>
                <div class="form-group"><label>Cuisine Type</label><input type="text" id="editCuisine" name="cuisineType" required></div>
                <div class="form-group"><label>Delivery Time (mins)</label><input type="number" id="editTime" name="deliveryTime" required></div>
                <div class="form-group"><label>Location / Address</label><input type="text" id="editAddress" name="address" required></div>
                <div class="form-group"><label>Rating</label><input type="text" id="editRating" name="rating" required></div>
                <div class="form-group"><label>Image URL / Path</label><input type="text" id="editImg" name="imagePath" required></div>
                <div style="display:flex; gap:10px; margin-top:16px;">
                    <button type="submit" class="primary-btn" style="flex:1;">Update Restaurant</button>
                    <button type="button" class="btn-sm btn-toggle" onclick="closeModal('editModal')">Cancel</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function showSection(sectionId, btn) {
            document.getElementById('restaurantsSection').style.display = 'none';
            document.getElementById('usersSection').style.display = 'none';
            document.getElementById(sectionId).style.display = 'block';
            document.querySelectorAll('.nav-link').forEach(el => el.classList.remove('active'));
            btn.classList.add('active');
        }
        function openModal(id) { document.getElementById(id).style.display = 'flex'; }
        function closeModal(id) { document.getElementById(id).style.display = 'none'; }
        function openEditModal(id, name, cuisine, time, address, rating, img) {
            document.getElementById('editId').value = id;
            document.getElementById('editName').value = name;
            document.getElementById('editCuisine').value = cuisine;
            document.getElementById('editTime').value = time;
            document.getElementById('editAddress').value = address;
            document.getElementById('editRating').value = rating;
            document.getElementById('editImg').value = img;
            openModal('editModal');
        }

        <%
            List<String> chartLabels = (List<String>) request.getAttribute("chartLabels");
            List<Double> chartRevenues = (List<Double>) request.getAttribute("chartRevenues");
            List<Integer> chartCounts = (List<Integer>) request.getAttribute("chartCounts");

            StringBuilder labelsJs = new StringBuilder("[");
            StringBuilder revJs = new StringBuilder("[");
            StringBuilder cntJs = new StringBuilder("[");
            if (chartLabels != null) {
                for (int i = 0; i < chartLabels.size(); i++) {
                    if (i > 0) { labelsJs.append(","); revJs.append(","); cntJs.append(","); }
                    labelsJs.append("'").append(chartLabels.get(i)).append("'");
                    revJs.append(String.format("%.2f", chartRevenues.get(i)));
                    cntJs.append(chartCounts.get(i));
                }
            }
            labelsJs.append("]"); revJs.append("]"); cntJs.append("]");
        %>
        const ctx = document.getElementById('salesTrendChart').getContext('2d');
        new Chart(ctx, {
            type: 'line',
            data: {
                labels: <%= labelsJs.toString() %>,
                datasets: [{
                    label: 'Revenue (₹)',
                    data: <%= revJs.toString() %>,
                    borderColor: '#A8380B',
                    backgroundColor: 'rgba(168, 56, 11, 0.12)',
                    borderWidth: 2.5,
                    pointRadius: 3.5,
                    pointBackgroundColor: '#A8380B',
                    tension: 0.35,
                    fill: true
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                const counts = <%= cntJs.toString() %>;
                                return ' ₹' + context.parsed.y + ' (' + counts[context.dataIndex] + ' orders)';
                            }
                        }
                    }
                },
                scales: {
                    x: { display: true, grid: { display: false }, ticks: { font: { size: 9 } } },
                    y: { display: false, beginAtZero: true }
                }
            }
        });
    </script>
</body>
</html>