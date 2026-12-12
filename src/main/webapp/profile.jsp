<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.text.SimpleDateFormat, com.food.model.User, com.food.model.Cart, com.food.model.CartItem" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Integer totalOrdersAttr = (Integer) request.getAttribute("totalOrders");
    if (totalOrdersAttr == null) {
        response.sendRedirect("profile");
        return;
    }

    String successMsg = (String) request.getAttribute("successMsg");

    Cart sessionCart = (Cart) session.getAttribute("cart");
    int totalCartItems = 0;
    if (sessionCart != null && sessionCart.getItems() != null) {
        for (CartItem ci : sessionCart.getItems().values()) {
            totalCartItems += ci.getQuantity();
        }
    }

    String initial = (user.getName() != null && !user.getName().isEmpty())
            ? user.getName().substring(0, 1).toUpperCase()
            : "C";

    SimpleDateFormat memberFmt = new SimpleDateFormat("MMM yyyy");
    String memberSince = (user.getCreatedDate() != null)
            ? memberFmt.format(user.getCreatedDate())
            : "2026";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile — Crevora Artisan Street Kitchen</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,700;0,800;0,900;1,600&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --terracotta: #A8380B;
            --terracotta-dark: #7A2303;
            --cream: #FAF5E8;
            --cream-deep: #F3ECDA;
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

        /* ================= TOP NAVBAR ================= */
        .navbar {
            background: rgba(250, 245, 232, 0.96);
            backdrop-filter: blur(14px);
            border-bottom: 1px solid rgba(28, 24, 21, 0.08);
            padding: 15px 5%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: sticky;
            top: 0;
            z-index: 100;
        }
        .brand-logo {
            display: flex;
            align-items: center;
            gap: 11px;
            text-decoration: none;
            color: var(--terracotta);
        }
        .brand-wordmark { display: flex; flex-direction: column; line-height: 1; }
        .brand-wordmark strong {
            font-family: 'Playfair Display', serif;
            font-size: 25px;
            font-weight: 900;
            letter-spacing: 1px;
        }
        .brand-wordmark span {
            font-size: 9px;
            letter-spacing: 2.4px;
            text-transform: uppercase;
            color: var(--ink-muted);
            margin-top: 3px;
            font-style: italic;
        }
        .nav-links {
            display: flex;
            list-style: none;
            gap: 24px;
        }
        .nav-links a {
            text-decoration: none;
            color: var(--ink);
            font-size: 11.5px;
            font-weight: 700;
            letter-spacing: 1.6px;
            text-transform: uppercase;
        }
        .nav-links a:hover { color: var(--terracotta); }
        .nav-actions {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .cart-btn {
            background: #FFFFFF;
            color: var(--ink);
            border: 1.5px solid rgba(28, 24, 21, 0.14);
            padding: 8px 14px;
            border-radius: 10px;
            font-size: 12.5px;
            font-weight: 700;
            text-decoration: none;
        }
        .user-chip {
            background: #FFF3EC;
            border: 1.5px solid var(--terracotta);
            color: var(--ink);
            padding: 6px 14px 6px 8px;
            border-radius: 30px;
            display: inline-flex;
            align-items: center;
            gap: 9px;
            text-decoration: none;
            font-size: 12.5px;
            font-weight: 700;
        }
        .chip-avatar {
            width: 28px;
            height: 28px;
            border-radius: 50%;
            background: var(--terracotta);
            color: #FFF8F0;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            font-weight: 800;
        }

        /* ================= DASHBOARD GRID ================= */
        .dashboard-container {
            max-width: 1160px;
            margin: 36px auto;
            padding: 0 24px 60px;
            display: grid;
            grid-template-columns: 270px 1fr;
            gap: 28px;
            align-items: start;
        }

        /* Left Sidebar */
        .sidebar-card {
            background: #FFFFFF;
            border: 1.5px solid rgba(28, 24, 21, 0.08);
            border-radius: 22px;
            padding: 24px 18px;
            box-shadow: 0 12px 28px rgba(28, 24, 21, 0.05);
        }
        .sidebar-user {
            display: flex;
            align-items: center;
            gap: 13px;
            padding-bottom: 18px;
            margin-bottom: 16px;
            border-bottom: 1.5px solid rgba(28, 24, 21, 0.08);
        }
        .big-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--terracotta), #D14E17);
            color: #FFF8F0;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Playfair Display', serif;
            font-size: 22px;
            font-weight: 900;
            flex-shrink: 0;
        }
        .sidebar-user h3 { font-size: 16px; font-weight: 800; }
        .sidebar-user p { font-size: 12px; color: var(--ink-muted); margin-top: 2px; }

        .sidebar-nav {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        .sidebar-link {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 11px 14px;
            border-radius: 12px;
            text-decoration: none;
            color: var(--ink);
            font-size: 13.5px;
            font-weight: 700;
            transition: all 0.2s ease;
        }
        .sidebar-link:hover { background: var(--cream); color: var(--terracotta); }
        .sidebar-link.active {
            background: var(--terracotta);
            color: #FFF8F0;
        }
        .sidebar-divider {
            height: 1px;
            background: rgba(28, 24, 21, 0.08);
            margin: 10px 0;
        }
        .sidebar-link.logout { color: #B42318; }

        /* Right Content Area */
        .main-header { margin-bottom: 20px; }
        .main-header h1 {
            font-family: 'Playfair Display', serif;
            font-size: 34px;
            font-weight: 900;
            margin-bottom: 4px;
        }
        .main-header p { font-size: 14px; color: var(--ink-muted); }

        .stats-row {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 16px;
            margin-bottom: 24px;
        }
        .stat-card {
            background: #FFFFFF;
            border: 1.5px solid rgba(28, 24, 21, 0.08);
            border-radius: 18px;
            padding: 16px 18px;
            display: flex;
            align-items: center;
            gap: 14px;
            box-shadow: 0 8px 20px rgba(28, 24, 21, 0.04);
        }
        .stat-icon {
            width: 42px;
            height: 42px;
            border-radius: 12px;
            background: #FFF3EC;
            color: var(--terracotta);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 19px;
            flex-shrink: 0;
        }
        .stat-label { font-size: 11.5px; color: var(--ink-muted); font-weight: 600; }
        .stat-value { font-size: 15px; font-weight: 800; color: var(--ink); margin-top: 2px; }

        .panel-card {
            background: #FFFFFF;
            border: 1.5px solid rgba(28, 24, 21, 0.08);
            border-radius: 22px;
            padding: 26px 28px;
            margin-bottom: 24px;
            box-shadow: 0 12px 28px rgba(28, 24, 21, 0.05);
        }
        .panel-card h2 {
            font-family: 'Playfair Display', serif;
            font-size: 22px;
            font-weight: 800;
            margin-bottom: 18px;
        }
        .alert-success {
            background: #E6F6EC;
            color: #1E7E34;
            border: 1.5px solid #B7E4C7;
            border-radius: 14px;
            padding: 12px 16px;
            font-size: 13.5px;
            font-weight: 700;
            margin-bottom: 18px;
        }
        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px 20px;
        }
        .form-group { display: flex; flex-direction: column; gap: 6px; }
        .form-group.full { grid-column: 1 / -1; }
        label {
            font-size: 11.5px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: var(--ink);
        }
        input, textarea {
            width: 100%;
            padding: 12px 15px;
            border-radius: 13px;
            border: 1.5px solid rgba(28, 24, 21, 0.14);
            font-family: inherit;
            font-size: 14px;
            color: var(--ink);
            background: #FFFFFF;
            outline: none;
        }
        input:focus, textarea:focus { border-color: var(--terracotta); }
        input[readonly] {
            background: var(--cream);
            color: var(--ink-muted);
            cursor: not-allowed;
        }
        .btn-row {
            margin-top: 20px;
            display: flex;
            gap: 12px;
        }
        .save-btn {
            background: linear-gradient(135deg, var(--terracotta), #C64612);
            color: #FFF8F0;
            border: none;
            padding: 13px 26px;
            border-radius: 26px;
            font-size: 13px;
            font-weight: 800;
            cursor: pointer;
            box-shadow: 0 8px 20px rgba(168, 56, 11, 0.25);
        }
        .save-btn:hover { background: var(--terracotta-dark); }
        .cancel-btn {
            background: #FFFFFF;
            color: var(--ink);
            border: 1.5px solid rgba(28, 24, 21, 0.15);
            padding: 13px 22px;
            border-radius: 26px;
            font-size: 13px;
            font-weight: 700;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
        }

        /* Bottom 2-Column Saved Address & Quick Links */
        .bottom-grid {
            display: grid;
            grid-template-columns: 1.35fr 0.65fr;
            gap: 22px;
        }
        .address-box {
            background: var(--cream);
            border: 1px solid rgba(168, 56, 11, 0.2);
            border-radius: 16px;
            padding: 16px;
        }
        .address-tag {
            display: inline-block;
            background: #FFE5D6;
            color: var(--terracotta);
            font-size: 11px;
            font-weight: 800;
            padding: 2px 9px;
            border-radius: 20px;
            margin-left: 6px;
        }
        .quick-link-btn {
            display: block;
            width: 100%;
            text-align: left;
            background: #FFFFFF;
            border: 1.5px solid rgba(28, 24, 21, 0.12);
            border-radius: 13px;
            padding: 12px 15px;
            margin-bottom: 10px;
            font-size: 13.5px;
            font-weight: 700;
            color: var(--ink);
            text-decoration: none;
            transition: all 0.2s ease;
        }
        .quick-link-btn:hover {
            border-color: var(--terracotta);
            color: var(--terracotta);
            background: #FFF9F3;
        }

        @media (max-width: 900px) {
            .dashboard-container { grid-template-columns: 1fr; }
            .stats-row, .form-grid, .bottom-grid { grid-template-columns: 1fr; }
            .nav-links { display: none; }
        }
    </style>
</head>
<body>

    <!-- Top Navbar -->
    <nav class="navbar">
        <a href="home" class="brand-logo">
            <svg width="38" height="38" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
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
            <li><a href="home">Home</a></li>
            <li><a href="home#foods">Foods</a></li>
            <li><a href="home#restaurants">Restaurants</a></li>
            <li><a href="orders">My Orders</a></li>
        </ul>

        <div class="nav-actions">
            <a href="cart.jsp" class="cart-btn">🛒 Cart (<%= totalCartItems %>)</a>
            <a href="profile" class="user-chip">
                <span class="chip-avatar"><%= initial %></span>
                <span><%= user.getName() %> • <%= user.getRole() != null ? user.getRole() : "Customer" %></span>
            </a>
        </div>
    </nav>

    <!-- Main Profile Layout -->
    <div class="dashboard-container">

        <!-- Left Sidebar -->
        <aside class="sidebar-card">
            <div class="sidebar-user">
                <div class="big-avatar"><%= initial %></div>
                <div>
                    <h3><%= user.getName() %></h3>
                    <p><%= user.getRole() != null ? user.getRole() : "Customer" %> since <%= memberSince %></p>
                </div>
            </div>

           <nav class="sidebar-nav">
                <a href="#account-info" class="sidebar-link active">👤 Account Information</a>
                <a href="#saved-address" class="sidebar-link">📍 Saved Address</a>
                <a href="orders" class="sidebar-link">📦 My Orders (<%= totalOrdersAttr %>)</a>
                <a href="forgot_password.jsp" class="sidebar-link">🔒 Security & Password</a>
                <div class="sidebar-divider"></div>
                <a href="logout" class="sidebar-link logout">🚪 Log Out</a>
            </nav>
        </aside>

        <!-- Right Main Content -->
        <main>
            <div class="main-header">
                <h1>My Crevora Profile</h1>
                <p>Manage your account, delivery address, and track street kitchen orders</p>
            </div>

            <!-- 3 Summary Stat Cards -->
            <div class="stats-row">
                <div class="stat-card">
                    <div class="stat-icon">🛍️</div>
                    <div>
                        <div class="stat-label">Total Orders</div>
                        <div class="stat-value"><%= totalOrdersAttr %> Placed</div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon">📍</div>
                    <div>
                        <div class="stat-label">Primary Zone</div>
                        <div class="stat-value"><%= (user.getAddress() != null && !user.getAddress().isEmpty()) ? "Saved Address" : "Not Set" %></div>
                    </div>
                </div>

                <div class="stat-card">
                    <div class="stat-icon">🍜</div>
                    <div>
                        <div class="stat-label">Account Role</div>
                        <div class="stat-value"><%= user.getRole() != null ? user.getRole() : "Customer" %></div>
                    </div>
                </div>
            </div>

            <!-- Personal Information Form -->
            <section class="panel-card" id="account-info">
                <h2>Personal Information</h2>

                <% if (successMsg != null) { %>
                    <div class="alert-success">✓ <%= successMsg %></div>
                <% } %>

                <form action="profile" method="post">
                    <div class="form-grid">
                        <div class="form-group">
                            <label for="name">Full Name</label>
                            <input type="text" id="name" name="name" value="<%= user.getName() != null ? user.getName() : "" %>" required>
                        </div>

                        <div class="form-group">
                            <label for="email">Email Address</label>
                            <input type="email" id="email" name="email" value="<%= user.getEmail() != null ? user.getEmail() : "" %>" readonly>
                        </div>

                        <div class="form-group">
                            <label for="phone">Phone Number</label>
                            <input type="tel" id="phone" name="phone" value="<%= user.getPhone() != null ? user.getPhone() : "" %>" placeholder="10-digit mobile number" pattern="[0-9]{10}" maxlength="10" required>
                        </div>

                        <div class="form-group">
                            <label for="role">Role</label>
                            <input type="text" id="role" value="<%= user.getRole() != null ? user.getRole() : "Customer" %>" readonly>
                        </div>

                        <div class="form-group full">
                            <label for="address">Primary Delivery Address</label>
                            <textarea id="address" name="address" rows="3" required><%= user.getAddress() != null ? user.getAddress() : "" %></textarea>
                        </div>
                    </div>

                    <div class="btn-row">
                        <button type="submit" class="save-btn">Update Profile</button>
                        <a href="home" class="cancel-btn">Cancel</a>
                    </div>
                </form>
            </section>

            <!-- Bottom Saved Address & Quick Links -->
            <div class="bottom-grid" id="saved-address">
                <div class="panel-card" style="margin-bottom: 0;">
                    <h2>Saved Delivery Address</h2>
                    <div class="address-box">
                        <div style="font-weight: 800; font-size: 14.5px; margin-bottom: 6px;">
                            📍 Home <span class="address-tag">Primary</span>
                        </div>
                        <p style="font-size: 13.5px; color: var(--ink-muted); line-height: 1.55;">
                            <%= (user.getAddress() != null && !user.getAddress().isEmpty()) ? user.getAddress() : "No delivery address saved yet. Update it above!" %>
                        </p>
                    </div>
                </div>

                <div class="panel-card" style="margin-bottom: 0;">
                    <h2>Quick Links</h2>
                    <a href="orders" class="quick-link-btn">📦 Order History</a>
                    <a href="forgot_password.jsp" class="quick-link-btn">🔑 Reset Password</a>
                    <a href="home#restaurants" class="quick-link-btn">🍽️ Browse Kitchens</a>
                </div>
            </div>
        </main>
    </div>

</body>
</html>