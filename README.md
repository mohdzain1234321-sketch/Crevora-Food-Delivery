<div align="center">

# 🍔 Crevora — Full-Stack Multi-Role Food Delivery Web Application

**An end-to-end food ordering, restaurant administration, and delivery logistics platform engineered with Java, Jakarta Servlets, JSP, JDBC, MySQL, BCrypt, and Chart.js.**

![Java](https://img.shields.io/badge/Java-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![Jakarta Servlets](https://img.shields.io/badge/Jakarta_Servlets-007396?style=for-the-badge&logo=java&logoColor=white)
![JSP](https://img.shields.io/badge/JSP-5382A1?style=for-the-badge&logo=java&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Apache Tomcat](https://img.shields.io/badge/Apache_Tomcat-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)
![Chart.js](https://img.shields.io/badge/Chart.js-FF6384?style=for-the-badge&logo=chartdotjs&logoColor=white)
![BCrypt Security](https://img.shields.io/badge/BCrypt-Encrypted_Auth-2EA44F?style=for-the-badge)

</div>

---

## 📌 Project Overview

**Crevora** is a full-stack web application designed around a clean **Model–View–Controller (MVC)** and **Data Access Object (DAO)** architecture.
It connects three distinct user roles—**Customers**, **Super Admins**, and **Delivery Partners**—within a unified, session-secured workflow backed by a relational MySQL database.

> 🎥 **Full End-to-End Product Demo:**  **https://lnkd.in/p/gWzedJEH**
---

## 🚀 Core Modules & Implemented Features

### 1. 🛒 Customer Portal
* **Secure Authentication & Account Recovery:** User registration, role-based login, and password reset workflows secured with **BCrypt** password hashing and `HttpSession` management.
* **Restaurant & Menu Discovery:** Dynamic browsing of partner restaurants and categorized food menus fetched via JDBC DAO implementations.
* **Interactive Shopping Cart:** Session-persisted cart supporting item additions, quantity adjustments, real-time subtotal calculation, and item removal.
* **Streamlined Checkout & Order History:** Transactional order placement (`CheckoutServlet`) storing both parent order summaries and itemized line entries, plus live order status tracking.

### 2. 📊 Super Admin Dashboard
* **Interactive Business Analytics:** Real-time revenue trends, order volume breakdowns, and operational metrics rendered using **Chart.js**.
* **Restaurant & Menu CRUD Management:** Complete Create, Read, Update, and Delete controls (`AdminMenuServlet`) for managing dishes, pricing, availability, and restaurant listings.
* **Centralized Order Oversight:** Monitor all incoming customer orders across the platform and manage order lifecycle transitions (`AdminOrderServlet`).

### 3. 🛵 Delivery Partner Portal
* **Assigned Delivery Queue:** Dedicated dashboard (`DeliveryOrderServlet`) displaying active delivery assignments, customer details, and order items.
* **Real-Time Milestone Updates:** One-click status progression (*Order Confirmed → Out for Delivery → Delivered*) persisted directly to MySQL.

---

## 🏗️ System Architecture & Package Structure

Crevora follows strict separation of concerns across presentation, controller, service/DAO, and database layers:

```text
Crevora/
├── src/main/java/com/food/
│   ├── servlet/        # Controllers handling HTTP requests & session routing
│   │                   # (LoginServlet, CheckoutServlet, CartServlet, AdminDashboardServlet,
│   │                   #  AdminMenuServlet, AdminOrderServlet, DeliveryOrderServlet, ForgotPasswordServlet)
│   ├── dao/            # Data Access Object interfaces defining persistence contracts
│   ├── daoimpl/        # JDBC implementations (OrderDAOImpl, OrderItemDAOImpl, UserDAOImpl, etc.)
│   ├── model/          # POJO entities (User, Restaurant, MenuItem, Cart, CartItem, Order, OrderItem)
│   └── utility/        # Database connection factory (DBConnection) & security helpers
├── src/main/webapp/    # Dynamic JSP views, CSS3 stylesheets, and Chart.js frontend scripts
└── .gitignore          # Excludes compiled binaries, IDE metadata, and sensitive SQL dumps

---

## 🔒 Copyright & Usage Notice

**© 2026 Mohammed Zain. All Rights Reserved.**

This repository is published strictly for portfolio demonstration and recruitment evaluation.
Unauthorized copying, cloning, redistribution, modification, or submission of this source code (in whole or in part) as another individual's academic or personal project is strictly prohibited without prior written permission from the author.
