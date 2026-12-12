<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.net.URLEncoder, com.food.model.Cart, com.food.model.CartItem, com.food.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Cart cart = (Cart) session.getAttribute("cart");
    if (cart == null || cart.getItems() == null || cart.getItems().isEmpty()) {
        response.sendRedirect("cart.jsp");
        return;
    }

    double itemTotal = cart.getTotalPrice();
    double deliveryFee = 40.00;
    double grandTotal = itemTotal + deliveryFee;

    String upiPayload = "upi://pay?pa=crevora@okicici&pn=Crevora%20Kitchen&am="
            + String.format("%.2f", grandTotal) + "&cu=INR";
    String qrUrl = "https://api.qrserver.com/v1/create-qr-code/?size=160x160&data="
            + URLEncoder.encode(upiPayload, "UTF-8");

    String safeHomeAddr = (user.getAddress() != null)
            ? user.getAddress().replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", "").replace("\n", ", ")
            : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout — Crevora Artisan Street Kitchen</title>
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
        .checkout-container {
            max-width: 980px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: 1.15fr 0.85fr;
            gap: 28px;
        }
        .card {
            background: #FFFFFF;
            border: 1.5px solid rgba(28, 24, 21, 0.1);
            border-radius: 22px;
            padding: 28px;
            box-shadow: 0 12px 30px rgba(28, 24, 21, 0.05);
        }
        h2 {
            font-family: 'Playfair Display', serif;
            font-size: 28px;
            font-weight: 900;
            margin-bottom: 18px;
        }
        .form-group { margin-bottom: 18px; }
        .label-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
            gap: 10px;
        }
        .label-row label, .form-group > label {
            display: block;
            font-size: 11.5px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.9px;
        }
        .form-group > label { margin-bottom: 8px; }

        /* ================= MULTI-ADDRESS SELECTOR CARDS ================= */
        .address-pills {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 10px;
            margin-bottom: 12px;
        }
        .addr-card {
            background: var(--cream);
            border: 1.5px solid rgba(28, 24, 21, 0.12);
            border-radius: 14px;
            padding: 10px 12px;
            text-align: left;
            cursor: pointer;
            transition: all 0.2s ease;
            font-family: inherit;
        }
        .addr-card:hover {
            border-color: rgba(168, 56, 11, 0.5);
        }
        .addr-card.active {
            background: #FFF3EC;
            border-color: var(--terracotta);
            box-shadow: 0 6px 16px rgba(168, 56, 11, 0.12);
        }
        .addr-card-title {
            font-size: 12.5px;
            font-weight: 800;
            color: var(--ink);
            display: flex;
            align-items: center;
            gap: 5px;
        }
        .addr-card.active .addr-card-title { color: var(--terracotta); }
        .addr-card-sub {
            font-size: 11px;
            color: var(--ink-muted);
            margin-top: 3px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .address-actions-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 6px;
            gap: 10px;
        }
        .locate-status {
            font-size: 12px;
            color: var(--ink-muted);
            min-height: 16px;
        }
        .save-work-btn {
            background: none;
            border: none;
            color: var(--terracotta);
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            text-decoration: underline;
            white-space: nowrap;
        }

        textarea, select, input[type="text"] {
            width: 100%;
            padding: 13px 16px;
            border-radius: 14px;
            border: 1.5px solid rgba(28, 24, 21, 0.15);
            font-family: inherit;
            font-size: 14px;
            outline: none;
        }
        textarea:focus, select:focus, input[type="text"]:focus { border-color: var(--terracotta); }

        /* ================= UPI PAYMENT BOX ================= */
        .upi-panel {
            display: none;
            background: var(--cream);
            border: 1.5px solid rgba(168, 56, 11, 0.25);
            border-radius: 16px;
            padding: 18px;
            margin-bottom: 18px;
        }
        .upi-panel.active { display: block; }
        .upi-flex {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        .upi-qr {
            width: 112px;
            height: 112px;
            border-radius: 12px;
            background: #FFFFFF;
            padding: 6px;
            border: 1px solid rgba(28, 24, 21, 0.12);
            flex-shrink: 0;
        }
        .upi-input-row {
            display: flex;
            gap: 8px;
            margin-top: 8px;
        }
        .verify-upi-btn {
            background: var(--ink);
            color: #FFF8F0;
            border: none;
            padding: 0 16px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 800;
            cursor: pointer;
            white-space: nowrap;
        }
        .verify-upi-btn:hover { background: var(--terracotta); }
        .upi-status {
            font-size: 12px;
            font-weight: 700;
            margin-top: 6px;
            min-height: 16px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            padding: 10px 0;
            border-bottom: 1px dashed rgba(28, 24, 21, 0.12);
            font-size: 14px;
        }
        .summary-total {
            display: flex;
            justify-content: space-between;
            padding-top: 16px;
            font-size: 18px;
            font-weight: 800;
            color: var(--terracotta);
        }
        .place-order-btn {
            width: 100%;
            margin-top: 22px;
            background: linear-gradient(135deg, var(--terracotta), #C64612);
            color: #FFF8F0;
            border: none;
            padding: 16px;
            border-radius: 30px;
            font-size: 13px;
            font-weight: 800;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            cursor: pointer;
            box-shadow: 0 10px 24px rgba(168, 56, 11, 0.28);
        }
        .place-order-btn:hover { background: var(--terracotta-dark); }
        .back-link {
            display: inline-block;
            margin-bottom: 18px;
            color: var(--terracotta);
            font-weight: 700;
            text-decoration: none;
            font-size: 14px;
        }
        @media (max-width: 820px) {
            .checkout-container { grid-template-columns: 1fr; }
            .address-pills { grid-template-columns: 1fr; }
            .upi-flex { flex-direction: column; text-align: center; }
        }
    </style>
</head>
<body>

    <div style="max-width: 980px; margin: 0 auto;">
        <a href="cart.jsp" class="back-link">← Back to Cart</a>
    </div>

    <div class="checkout-container">
        <!-- Left: Delivery & Payment Form -->
        <div class="card">
            <h2>Delivery & Payment</h2>
            <form action="checkout" method="post" onsubmit="return validatePaymentBeforeSubmit()">
                <div class="form-group">
                    <div class="label-row">
                        <label for="deliveryAddress">Select Delivery Address</label>
                    </div>

                    <!-- 3 Multi-Address Selector Cards -->
                    <div class="address-pills">
                        <button type="button" class="addr-card active" id="cardHome" onclick="selectAddressType('home')">
                            <div class="addr-card-title">🏠 Home</div>
                            <div class="addr-card-sub" id="homePreview"><%= (user.getAddress() != null && !user.getAddress().isEmpty()) ? user.getAddress() : "Saved profile address" %></div>
                        </button>

                        <button type="button" class="addr-card" id="cardWork" onclick="selectAddressType('work')">
                            <div class="addr-card-title">🏢 Work / Office</div>
                            <div class="addr-card-sub" id="workPreview">Tap to enter or use saved</div>
                        </button>

                        <button type="button" class="addr-card" id="cardGps" onclick="selectAddressType('gps')">
                            <div class="addr-card-title">📍 Current GPS</div>
                            <div class="addr-card-sub">Auto-detect location</div>
                        </button>
                    </div>

                    <textarea id="deliveryAddress" name="deliveryAddress" rows="3" placeholder="Enter full street, landmark, and city..." required><%= user.getAddress() != null ? user.getAddress() : "" %></textarea>

                    <div class="address-actions-bar">
                        <div class="locate-status" id="locateStatus">Delivering to Saved Home Address</div>
                        <button type="button" class="save-work-btn" onclick="saveAsWorkAddress()">+ Save as Work Address</button>
                    </div>
                </div>

                <div class="form-group">
                    <label for="paymentMethod">Payment Method</label>
                    <select id="paymentMethod" name="paymentMethod" onchange="toggleUpiPanel()" required>
                        <option value="Cash on Delivery">Cash on Delivery (COD)</option>
                        <option value="UPI">UPI (Google Pay / PhonePe / Paytm)</option>
                        <option value="Credit/Debit Card">Credit / Debit Card</option>
                    </select>
                </div>

                <!-- Interactive Crevora UPI Panel -->
                <div class="upi-panel" id="upiPanel">
                    <div class="upi-flex">
                        <img src="<%= qrUrl %>" alt="Crevora UPI QR Code" class="upi-qr">
                        <div style="flex: 1;">
                            <div style="font-size: 13px; font-weight: 800; color: var(--terracotta);">
                                Scan QR or Enter UPI ID
                            </div>
                            <p style="font-size: 12px; color: var(--ink-muted); margin-top: 2px;">
                                Pay ₹<%= String.format("%.2f", grandTotal) %> via GPay, PhonePe, or Paytm
                            </p>
                            <div class="upi-input-row">
                                <input type="text" id="upiId" name="upiId" placeholder="e.g. zain@okicici" oninput="resetUpiVerification()">
                                <button type="button" class="verify-upi-btn" onclick="verifyUpiId()">Verify</button>
                            </div>
                            <div class="upi-status" id="upiStatus"></div>
                        </div>
                    </div>
                </div>

                <button type="submit" class="place-order-btn">
                    Confirm & Place Order (₹<%= String.format("%.2f", grandTotal) %>) →
                </button>
            </form>
        </div>

        <!-- Right: Order Summary -->
        <div class="card">
            <h2>Order Summary</h2>
            <% for (CartItem item : cart.getItems().values()) { %>
                <div class="summary-row">
                    <span><%= item.getItemName() %> × <%= item.getQuantity() %></span>
                    <strong>₹<%= String.format("%.2f", item.getPrice() * item.getQuantity()) %></strong>
                </div>
            <% } %>

            <div class="summary-row">
                <span>Item Subtotal</span>
                <span>₹<%= String.format("%.2f", itemTotal) %></span>
            </div>
            <div class="summary-row">
                <span>Delivery Fee</span>
                <span>₹<%= String.format("%.2f", deliveryFee) %></span>
            </div>
            <div class="summary-total">
                <span>Grand Total</span>
                <span>₹<%= String.format("%.2f", grandTotal) %></span>
            </div>
        </div>
    </div>

    <script>
        const homeAddress = "<%= safeHomeAddr %>";
        const workStorageKey = "crevora_work_addr_<%= user.getId() %>";
        let isUpiVerified = false;

        // Load saved work preview if available
        (function initWorkPreview() {
            const savedWork = localStorage.getItem(workStorageKey);
            if (savedWork) {
                document.getElementById("workPreview").textContent = savedWork;
            }
        })();

        function setActiveAddressCard(activeId) {
            document.getElementById("cardHome").classList.remove("active");
            document.getElementById("cardWork").classList.remove("active");
            document.getElementById("cardGps").classList.remove("active");
            document.getElementById(activeId).classList.add("active");
        }

        function selectAddressType(type) {
            const addressBox = document.getElementById("deliveryAddress");
            const status = document.getElementById("locateStatus");

            if (type === "home") {
                setActiveAddressCard("cardHome");
                addressBox.value = homeAddress;
                status.style.color = "var(--ink-muted)";
                status.textContent = "Delivering to Saved Home Address";
            } else if (type === "work") {
                setActiveAddressCard("cardWork");
                const savedWork = localStorage.getItem(workStorageKey) || "";
                addressBox.value = savedWork;
                addressBox.focus();
                status.style.color = "var(--ink-muted)";
                status.textContent = savedWork
                    ? "Delivering to Saved Work Address"
                    : "Type your office address and click '+ Save as Work Address'";
            } else if (type === "gps") {
                setActiveAddressCard("cardGps");
                detectLocation();
            }
        }

        function saveAsWorkAddress() {
            const currentVal = document.getElementById("deliveryAddress").value.trim();
            const status = document.getElementById("locateStatus");
            if (!currentVal) {
                status.style.color = "#B42318";
                status.textContent = "⚠️ Type an address in the box first to save it as Work.";
                return;
            }
            localStorage.setItem(workStorageKey, currentVal);
            document.getElementById("workPreview").textContent = currentVal;
            setActiveAddressCard("cardWork");
            status.style.color = "#1E7E34";
            status.textContent = "✓ Saved as your Work / Office address!";
        }

        function toggleUpiPanel() {
            const method = document.getElementById("paymentMethod").value;
            const panel = document.getElementById("upiPanel");
            const upiInput = document.getElementById("upiId");

            if (method === "UPI") {
                panel.classList.add("active");
                upiInput.required = true;
            } else {
                panel.classList.remove("active");
                upiInput.required = false;
            }
        }

        function resetUpiVerification() {
            isUpiVerified = false;
            document.getElementById("upiStatus").textContent = "";
        }

        function verifyUpiId() {
            const upiValue = document.getElementById("upiId").value.trim();
            const status = document.getElementById("upiStatus");
            const upiRegex = /^[a-zA-Z0-9._-]{2,}@[a-zA-Z]{2,}$/;

            if (!upiRegex.test(upiValue)) {
                isUpiVerified = false;
                status.style.color = "#B42318";
                status.textContent = "⚠️ Enter a valid UPI ID (e.g. name@okicici or mobile@ybl).";
                return;
            }

            isUpiVerified = true;
            status.style.color = "#1E7E34";
            status.textContent = "✓ UPI ID Verified (" + upiValue + ")";
        }

        function validatePaymentBeforeSubmit() {
            const method = document.getElementById("paymentMethod").value;
            if (method === "UPI" && !isUpiVerified) {
                verifyUpiId();
                if (!isUpiVerified) return false;
            }
            return true;
        }

        function detectLocation() {
            const status = document.getElementById("locateStatus");
            const addressBox = document.getElementById("deliveryAddress");

            if (!navigator.geolocation) {
                status.textContent = "Location detection is not supported by your browser.";
                return;
            }

            status.style.color = "var(--ink-muted)";
            status.textContent = "Detecting your current location...";

            navigator.geolocation.getCurrentPosition(
                function (position) {
                    const lat = position.coords.latitude;
                    const lon = position.coords.longitude;

                    fetch("https://nominatim.openstreetmap.org/reverse?format=json&lat=" + lat + "&lon=" + lon)
                        .then(function (res) { return res.json(); })
                        .then(function (data) {
                            if (data && data.display_name) {
                                addressBox.value = data.display_name;
                                status.style.color = "#1E7E34";
                                status.textContent = "✓ Address updated from current location.";
                            } else {
                                addressBox.value = "Lat: " + lat.toFixed(5) + ", Lng: " + lon.toFixed(5);
                                status.textContent = "✓ Coordinates filled in.";
                            }
                        })
                        .catch(function () {
                            addressBox.value = "Lat: " + lat.toFixed(5) + ", Lng: " + lon.toFixed(5);
                            status.textContent = "✓ Coordinates filled in.";
                        });
                },
                function () {
                    status.style.color = "#B42318";
                    status.textContent = "Permission denied or unable to fetch location. Please enter address manually.";
                }
            );
        }
    </script>

</body>
</html>