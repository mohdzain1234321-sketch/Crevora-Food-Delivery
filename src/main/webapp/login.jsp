<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String errorMsg = (String) request.getAttribute("errorMsg");
    if (errorMsg == null && "invalid".equals(request.getParameter("error"))) {
        errorMsg = "Invalid email or password. Please try again.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In — Crevora Artisan Street Kitchen</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,700;0,800;0,900;1,600;1,700&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --terracotta: #A8380B;
            --terracotta-mid: #C94A16;
            --terracotta-dark: #7A2303;
            --cream: #FAF5E8;
            --cream-deep: #F3ECDA;
            --ink: #1C1815;
            --ink-muted: #5C534A;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: var(--cream);
            color: var(--ink);
            min-height: 100vh;
            overflow-x: hidden;
        }

        /* ================= KEYFRAME ANIMATIONS ================= */
        @keyframes gradientShift {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }

        @keyframes floatOrb {
            0%, 100% { transform: translate3d(0, 0, 0) scale(1); }
            50% { transform: translate3d(18px, -24px, 0) scale(1.06); }
        }

        @keyframes floatDish {
            0%, 100% { transform: translateY(0px) rotate(0deg); }
            50% { transform: translateY(-10px) rotate(2deg); }
        }

        @keyframes clochePulse {
            0%, 100% { transform: scale(1) rotate(0deg); }
            50% { transform: scale(1.06) rotate(-3deg); }
        }

        @keyframes slideInLeft {
            0% { opacity: 0; transform: translateX(-45px); }
            100% { opacity: 1; transform: translateX(0); }
        }

        @keyframes slideUpFade {
            0% { opacity: 0; transform: translateY(28px); }
            100% { opacity: 1; transform: translateY(0); }
        }

        @keyframes shakeAlert {
            0%, 100% { transform: translateX(0); }
            20%, 60% { transform: translateX(-6px); }
            40%, 80% { transform: translateX(6px); }
        }

        @keyframes shimmerSweep {
            0% { left: -120%; }
            60%, 100% { left: 140%; }
        }

        /* ================= SPLIT EDITORIAL LAYOUT ================= */
        .auth-wrapper {
            display: grid;
            grid-template-columns: 0.92fr 1.08fr;
            min-height: 100vh;
        }

        /* ================= LEFT ANIMATED BRAND SHOWCASE ================= */
        .auth-visual-panel {
            background: linear-gradient(135deg, #7A2303, #A8380B, #D14E17, #8C2B05);
            background-size: 300% 300%;
            animation: gradientShift 14s ease infinite;
            color: #FFF8F0;
            padding: 46px 8%;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: relative;
            overflow: hidden;
        }

        .ambient-orb {
            position: absolute;
            border-radius: 50%;
            pointer-events: none;
            filter: blur(2px);
            animation: floatOrb 9s ease-in-out infinite;
        }

        .orb-1 {
            width: 320px;
            height: 320px;
            top: -80px;
            right: -70px;
            background: radial-gradient(circle, rgba(255, 184, 0, 0.24) 0%, rgba(255, 184, 0, 0) 70%);
        }

        .orb-2 {
            width: 260px;
            height: 260px;
            bottom: 40px;
            left: -80px;
            background: radial-gradient(circle, rgba(255, 248, 240, 0.16) 0%, rgba(255, 248, 240, 0) 70%);
            animation-delay: -4s;
        }

        .brand-logo {
            display: inline-flex;
            align-items: center;
            gap: 13px;
            text-decoration: none;
            color: #FFF8F0;
            z-index: 2;
            width: fit-content;
            animation: slideInLeft 0.7s cubic-bezier(0.16, 1, 0.3, 1) both;
            transition: transform 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        .brand-logo:hover { transform: translateX(6px) scale(1.02); }
        .brand-logo svg { animation: clochePulse 4.5s ease-in-out infinite; }

        .brand-wordmark {
            display: flex;
            flex-direction: column;
            line-height: 1;
        }

        .brand-wordmark strong {
            font-family: 'Playfair Display', serif;
            font-size: 28px;
            font-weight: 900;
            letter-spacing: 1.2px;
        }

        .brand-wordmark span {
            font-size: 9.5px;
            letter-spacing: 2.6px;
            text-transform: uppercase;
            opacity: 0.85;
            margin-top: 3px;
            font-style: italic;
        }

        .visual-copy {
            margin: 32px 0;
            z-index: 2;
        }

        .eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 11.5px;
            font-weight: 700;
            letter-spacing: 3px;
            text-transform: uppercase;
            color: #FFD6BA;
            margin-bottom: 14px;
            animation: slideInLeft 0.75s cubic-bezier(0.16, 1, 0.3, 1) 0.1s both;
        }

        .eyebrow::before {
            content: '';
            width: 24px;
            height: 1.5px;
            background: #FFD6BA;
            display: inline-block;
        }

        .visual-title {
            font-family: 'Playfair Display', serif;
            font-size: clamp(38px, 4.2vw, 56px);
            font-weight: 900;
            line-height: 1.03;
            margin-bottom: 18px;
            animation: slideInLeft 0.8s cubic-bezier(0.16, 1, 0.3, 1) 0.18s both;
        }

        .visual-sub {
            font-size: 15px;
            line-height: 1.65;
            color: rgba(255, 248, 240, 0.92);
            max-width: 410px;
            margin-bottom: 30px;
            animation: slideInLeft 0.85s cubic-bezier(0.16, 1, 0.3, 1) 0.25s both;
        }

        .visual-showcase-card {
            background: rgba(28, 24, 21, 0.28);
            border: 1px solid rgba(255, 248, 240, 0.26);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border-radius: 22px;
            padding: 16px 18px;
            display: flex;
            align-items: center;
            gap: 16px;
            max-width: 425px;
            box-shadow: 0 20px 40px rgba(24, 6, 0, 0.28);
            animation: slideUpFade 0.9s cubic-bezier(0.16, 1, 0.3, 1) 0.35s both,
                       floatDish 5.5s ease-in-out 1.2s infinite;
            transition: transform 0.4s cubic-bezier(0.34, 1.56, 0.64, 1),
                        background 0.35s ease,
                        border-color 0.35s ease;
        }

        .visual-showcase-card:hover {
            transform: translateY(-6px) scale(1.02);
            background: rgba(28, 24, 21, 0.42);
            border-color: rgba(255, 214, 186, 0.6);
        }

        .visual-showcase-card img {
            width: 80px;
            height: 80px;
            border-radius: 16px;
            object-fit: cover;
            border: 2px solid rgba(255, 248, 240, 0.3);
            transition: transform 0.45s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        .visual-showcase-card:hover img { transform: rotate(-4deg) scale(1.08); }

        .perk-badge {
            font-size: 10.5px;
            letter-spacing: 1.6px;
            text-transform: uppercase;
            color: #FFD6BA;
            font-weight: 800;
        }

        .perk-title {
            font-family: 'Playfair Display', serif;
            font-size: 19px;
            font-weight: 800;
            margin: 3px 0;
        }

        .perk-desc { font-size: 12.5px; opacity: 0.88; }

        .visual-footer {
            font-size: 12px;
            color: rgba(255, 248, 240, 0.78);
            z-index: 2;
            animation: slideUpFade 0.9s ease 0.45s both;
        }

        /* ================= RIGHT ANIMATED FORM PANEL ================= */
        .auth-form-panel {
            padding: 44px 8%;
            display: flex;
            align-items: center;
            justify-content: center;
            background: radial-gradient(circle at 90% 10%, #F4EBD7 0%, var(--cream) 65%);
        }

        .form-box {
            width: 100%;
            max-width: 440px;
        }

        .form-header {
            margin-bottom: 24px;
            animation: slideUpFade 0.7s cubic-bezier(0.16, 1, 0.3, 1) 0.1s both;
        }

        .form-header h2 {
            font-family: 'Playfair Display', serif;
            font-size: 36px;
            font-weight: 900;
            color: var(--ink);
            margin-bottom: 6px;
        }

        .form-header p {
            font-size: 14px;
            color: var(--ink-muted);
        }

        /* ================= INLINE ERROR ALERT ================= */
        .alert-error {
            background: #FDECEA;
            color: #B42318;
            border: 1.5px solid #F5C2C0;
            border-radius: 14px;
            padding: 13px 16px;
            font-size: 13.5px;
            font-weight: 700;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
            animation: shakeAlert 0.45s ease;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 6px;
            margin-bottom: 18px;
            opacity: 0;
            animation: slideUpFade 0.65s cubic-bezier(0.16, 1, 0.3, 1) forwards;
            transition: transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        .form-group:nth-child(1) { animation-delay: 0.18s; }
        .form-group:nth-child(2) { animation-delay: 0.28s; }

        .form-group:focus-within { transform: translateY(-3px); }

        .label-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .form-group label {
            font-size: 11.5px;
            font-weight: 700;
            letter-spacing: 0.9px;
            text-transform: uppercase;
            color: var(--ink);
            transition: color 0.3s ease, transform 0.3s ease;
        }

        .form-group:focus-within label {
            color: var(--terracotta);
            transform: translateX(3px);
        }

        .forgot-link {
            font-size: 12px;
            font-weight: 700;
            color: var(--terracotta);
            text-decoration: none;
            transition: color 0.2s ease;
        }

        .forgot-link:hover {
            color: var(--terracotta-dark);
            text-decoration: underline;
        }

        .input-shell {
            position: relative;
            border-radius: 14px;
            overflow: hidden;
            display: flex;
            align-items: center;
        }

        .input-shell::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            width: 0;
            height: 2.5px;
            background: linear-gradient(90deg, var(--terracotta), #FF7A00);
            transition: width 0.38s cubic-bezier(0.16, 1, 0.3, 1),
                        left 0.38s cubic-bezier(0.16, 1, 0.3, 1);
            pointer-events: none;
        }

        .input-shell:focus-within::after {
            width: 100%;
            left: 0;
        }

        .form-group input {
            width: 100%;
            background: #FFFFFF;
            border: 1.5px solid <%= errorMsg != null ? "rgba(180, 35, 24, 0.45)" : "rgba(28, 24, 21, 0.13)" %>;
            border-radius: 14px;
            padding: 14px 16px;
            font-size: 14px;
            color: var(--ink);
            font-family: inherit;
            outline: none;
            transition: border-color 0.3s ease,
                        box-shadow 0.35s cubic-bezier(0.16, 1, 0.3, 1),
                        background-color 0.3s ease;
        }

        .form-group input.has-toggle { padding-right: 46px; }

        input[type="password"]::-ms-reveal,
        input[type="password"]::-ms-clear {
            display: none;
        }

        .toggle-password-btn {
            position: absolute;
            right: 14px;
            background: none;
            border: none;
            color: var(--ink-muted);
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 4px;
            z-index: 2;
            transition: color 0.2s ease;
        }

        .toggle-password-btn:hover { color: var(--terracotta); }

        .form-group input:hover {
            border-color: rgba(168, 56, 11, 0.42);
            background-color: #FFFDF9;
        }

        .form-group input:focus {
            border-color: var(--terracotta);
            background-color: #FFFFFF;
            box-shadow: 0 10px 24px rgba(168, 56, 11, 0.12);
        }

        .submit-btn {
            position: relative;
            overflow: hidden;
            width: 100%;
            background: linear-gradient(135deg, var(--terracotta) 0%, #C64612 100%);
            color: #FFF8F0;
            border: none;
            padding: 16px 26px;
            border-radius: 32px;
            font-size: 13px;
            font-weight: 800;
            letter-spacing: 1.8px;
            text-transform: uppercase;
            cursor: pointer;
            margin-top: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            box-shadow: 0 12px 26px rgba(168, 56, 11, 0.28);
            opacity: 0;
            animation: slideUpFade 0.75s cubic-bezier(0.16, 1, 0.3, 1) 0.38s forwards;
            transition: transform 0.35s cubic-bezier(0.34, 1.56, 0.64, 1),
                        box-shadow 0.35s ease,
                        background 0.3s ease;
        }

        .submit-btn::before {
            content: '';
            position: absolute;
            top: 0;
            left: -120%;
            width: 65%;
            height: 100%;
            background: linear-gradient(
                120deg,
                rgba(255, 255, 255, 0) 0%,
                rgba(255, 255, 255, 0.32) 50%,
                rgba(255, 255, 255, 0) 100%
            );
            transform: skewX(-24deg);
            animation: shimmerSweep 4s ease-in-out 1.2s infinite;
        }

        .submit-btn:hover {
            transform: translateY(-4px) scale(1.015);
            box-shadow: 0 18px 34px rgba(168, 56, 11, 0.38);
            background: linear-gradient(135deg, #B83E0D 0%, var(--terracotta-dark) 100%);
        }

        .submit-btn:active {
            transform: translateY(-1px) scale(0.99);
            box-shadow: 0 8px 18px rgba(168, 56, 11, 0.25);
        }

        .btn-arrow {
            display: inline-block;
            transition: transform 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        .submit-btn:hover .btn-arrow { transform: translateX(6px); }

        .switch-auth {
            text-align: center;
            margin-top: 22px;
            font-size: 14px;
            color: var(--ink-muted);
            opacity: 0;
            animation: slideUpFade 0.75s cubic-bezier(0.16, 1, 0.3, 1) 0.46s forwards;
        }

        .switch-auth a {
            position: relative;
            color: var(--terracotta);
            font-weight: 800;
            text-decoration: none;
            padding-bottom: 2px;
            transition: color 0.25s ease;
        }

        .switch-auth a::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 0;
            height: 2px;
            background: var(--terracotta);
            transition: width 0.3s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .switch-auth a:hover { color: var(--terracotta-dark); }
        .switch-auth a:hover::after { width: 100%; }

        @media (max-width: 920px) {
            .auth-wrapper { grid-template-columns: 1fr; }
            .auth-visual-panel { padding: 32px 6%; }
            .visual-showcase-card { display: none; }
        }
    </style>
</head>
<body>

    <div class="auth-wrapper">
        <!-- Left Terracotta Animated Brand Showcase -->
        <aside class="auth-visual-panel">
            <div class="ambient-orb orb-1"></div>
            <div class="ambient-orb orb-2"></div>

            <a href="home" class="brand-logo">
                <svg width="44" height="44" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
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

            <div class="visual-copy">
                <p class="eyebrow">Welcome Back</p>
                <h1 class="visual-title">Your Table<br>Is Waiting.</h1>
                <p class="visual-sub">Sign in to access your saved Bengaluru addresses, track active kitchen deliveries, and reorder your favorites.</p>

                <div class="visual-showcase-card">
                    <img src="https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=300&q=80" alt="Signature Hyderabadi Biryani">
                    <div>
                        <div class="perk-badge">Kitchen Fresh</div>
                        <div class="perk-title">Hot In 30 Mins</div>
                        <div class="perk-desc">Slow-cooked artisan specials ready for dispatch.</div>
                    </div>
                </div>
            </div>

            <div class="visual-footer">
                © 2026 Crevora Food Delivery • Artisan Kitchens Near You
            </div>
        </aside>

        <!-- Right Animated Sign-In Form Panel -->
        <main class="auth-form-panel">
            <div class="form-box">
                <div class="form-header">
                    <h2>Sign In</h2>
                    <p>Enter your email and password to continue.</p>
                </div>

                <% if (errorMsg != null) { %>
                    <div class="alert-error">
                        <span>⚠️</span>
                        <span><%= errorMsg %></span>
                    </div>
                <% } %>

                <form action="login" method="post">
                    <div class="form-group">
                        <label for="email">Email Address</label>
                        <div class="input-shell">
                            <input type="email" id="email" name="email" placeholder="you@example.com" required>
                        </div>
                    </div>

                    <div class="form-group">
                        <div class="label-row">
                            <label for="password">Password</label>
                            <a href="forgot_password.jsp" class="forgot-link">Forgot Password?</a>
                        </div>
                        <div class="input-shell">
                            <input type="password" id="password" name="password" class="has-toggle" placeholder="Enter your password" required>
                            <button type="button" class="toggle-password-btn" id="togglePasswordBtn" aria-label="Show password">
                                <svg id="eyeOpenIcon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                    <circle cx="12" cy="12" r="3"></circle>
                                </svg>
                                <svg id="eyeClosedIcon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="display: none;">
                                    <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"></path>
                                    <line x1="1" y1="1" x2="23" y2="23"></line>
                                </svg>
                            </button>
                        </div>
                    </div>

                    <button type="submit" class="submit-btn">
                        <span>Sign In To Crevora</span>
                        <span class="btn-arrow">→</span>
                    </button>
                </form>

                <div class="switch-auth">
                    New to Crevora? <a href="signup.html">Create an Account</a>
                </div>
            </div>
        </main>
    </div>

    <script>
        const passwordInput = document.getElementById("password");
        const togglePasswordBtn = document.getElementById("togglePasswordBtn");
        const eyeOpenIcon = document.getElementById("eyeOpenIcon");
        const eyeClosedIcon = document.getElementById("eyeClosedIcon");

        togglePasswordBtn.addEventListener("click", function () {
            const isHidden = passwordInput.type === "password";
            passwordInput.type = isHidden ? "text" : "password";
            eyeOpenIcon.style.display = isHidden ? "none" : "block";
            eyeClosedIcon.style.display = isHidden ? "block" : "none";
        });
    </script>

</body>
</html>