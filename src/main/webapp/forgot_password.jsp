<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String errorMsg = (String) request.getAttribute("errorMsg");
    String successMsg = (String) request.getAttribute("successMsg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset Password — Crevora Artisan Street Kitchen</title>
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
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 32px 16px;
        }
        .reset-card {
            background: #FFFFFF;
            border: 1.5px solid rgba(28, 24, 21, 0.1);
            border-radius: 24px;
            padding: 36px 34px;
            width: 100%;
            max-width: 440px;
            box-shadow: 0 18px 40px rgba(28, 24, 21, 0.08);
        }
        .brand {
            font-family: 'Playfair Display', serif;
            font-size: 22px;
            font-weight: 900;
            color: var(--terracotta);
            text-decoration: none;
            display: inline-block;
            margin-bottom: 14px;
        }
        h1 {
            font-family: 'Playfair Display', serif;
            font-size: 30px;
            font-weight: 900;
            margin-bottom: 6px;
        }
        p.sub {
            font-size: 13.5px;
            color: var(--ink-muted);
            margin-bottom: 22px;
        }
        .alert {
            padding: 12px 14px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 18px;
        }
        .alert-error { background: #FDECEA; color: #B42318; border: 1px solid #F5C2C0; }
        .alert-success { background: #E6F6EC; color: #1E7E34; border: 1px solid #B7E4C7; }
        .form-group { margin-bottom: 16px; }
        label {
            display: block;
            font-size: 11.5px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.9px;
            margin-bottom: 6px;
        }
        input {
            width: 100%;
            padding: 13px 15px;
            border-radius: 14px;
            border: 1.5px solid rgba(28, 24, 21, 0.14);
            font-family: inherit;
            font-size: 14px;
            outline: none;
        }
        input:focus { border-color: var(--terracotta); }
        .submit-btn {
            width: 100%;
            background: linear-gradient(135deg, var(--terracotta), #C64612);
            color: #FFF8F0;
            border: none;
            padding: 15px;
            border-radius: 30px;
            font-size: 13px;
            font-weight: 800;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            cursor: pointer;
            margin-top: 6px;
        }
        .submit-btn:hover { background: var(--terracotta-dark); }
        .back-login {
            text-align: center;
            margin-top: 18px;
            font-size: 13.5px;
        }
        .back-login a { color: var(--terracotta); font-weight: 800; text-decoration: none; }
    </style>
</head>
<body>

    <div class="reset-card">
        <a href="home" class="brand">CREVORA</a>
        <h1>Reset Password</h1>
        <p class="sub">Verify your registered email and phone number to set a new password.</p>

        <% if (errorMsg != null) { %>
            <div class="alert alert-error"><%= errorMsg %></div>
        <% } %>

        <% if (successMsg != null) { %>
            <div class="alert alert-success"><%= successMsg %></div>
        <% } %>

        <form action="forgot-password" method="post">
            <div class="form-group">
                <label for="email">Registered Email</label>
                <input type="email" id="email" name="email" placeholder="you@example.com" required>
            </div>

            <div class="form-group">
                <label for="phone">Registered Phone Number</label>
                <input type="tel" id="phone" name="phone" placeholder="10-digit mobile number" pattern="[0-9]{10}" maxlength="10" required>
            </div>

            <div class="form-group">
                <label for="newPassword">New Password</label>
                <input type="password" id="newPassword" name="newPassword" placeholder="Min 6 characters" minlength="6" required>
            </div>

            <button type="submit" class="submit-btn">Update Password →</button>
        </form>

        <div class="back-login">
            Remembered it? <a href="login.html">Back to Sign In</a>
        </div>
    </div>

</body>
</html>