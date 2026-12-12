<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    Integer orderId = (Integer) session.getAttribute("lastOrderId");
    Double orderTotal = (Double) session.getAttribute("lastOrderTotal");
    String paymentMethod = (String) session.getAttribute("lastPaymentMethod");

    if (orderId == null) {
        response.sendRedirect("home");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order Confirmed — Crevora</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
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
            background: radial-gradient(circle at 50% 45%, #FFFDF8 0%, var(--cream) 65%, #F3ECDA 100%);
            color: var(--ink);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
            overflow: hidden;
            position: relative;
        }

        /* Confetti Layer */
        #confettiCanvas {
            position: fixed;
            inset: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 10;
        }

        /* Spring-In Celebration Card */
        .receipt-card {
            position: relative;
            z-index: 20;
            background: #FFFFFF;
            border-radius: 28px;
            padding: 42px 36px;
            max-width: 490px;
            width: 100%;
            text-align: center;
            box-shadow: 0 26px 60px rgba(28, 24, 21, 0.14);
            border: 1.5px solid rgba(168, 56, 11, 0.14);
            animation: cardSpringIn 0.7s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        @keyframes cardSpringIn {
            0% { opacity: 0; transform: translateY(34px) scale(0.84); }
            65% { opacity: 1; transform: translateY(-6px) scale(1.02); }
            100% { opacity: 1; transform: translateY(0) scale(1); }
        }

        /* Pulsing Emerald Badge + Self-Drawing Checkmark */
        .check-badge {
            width: 78px;
            height: 78px;
            background: linear-gradient(135deg, #1E7E34, #28A745);
            color: #FFFFFF;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 18px;
            box-shadow: 0 12px 28px rgba(30, 126, 52, 0.32);
            animation: badgePulse 1.8s ease-in-out infinite;
        }

        @keyframes badgePulse {
            0%, 100% { box-shadow: 0 0 0 0 rgba(30, 126, 52, 0.35), 0 12px 28px rgba(30, 126, 52, 0.3); }
            50% { box-shadow: 0 0 0 14px rgba(30, 126, 52, 0), 0 12px 28px rgba(30, 126, 52, 0.3); }
        }

        .check-svg path {
            stroke-dasharray: 48;
            stroke-dashoffset: 48;
            animation: drawCheck 0.65s ease-out 0.25s forwards;
        }

        @keyframes drawCheck {
            to { stroke-dashoffset: 0; }
        }

        .eyebrow {
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 2.4px;
            text-transform: uppercase;
            color: var(--terracotta);
            margin-bottom: 6px;
        }

        h1 {
            font-family: 'Playfair Display', serif;
            font-size: 33px;
            font-weight: 900;
            line-height: 1.1;
            margin-bottom: 8px;
        }

        p {
            color: var(--ink-muted);
            font-size: 14px;
            margin-bottom: 24px;
        }

        .meta-box {
            background: var(--cream);
            border: 1px solid rgba(28, 24, 21, 0.08);
            border-radius: 18px;
            padding: 18px 20px;
            margin-bottom: 26px;
            text-align: left;
            font-size: 14px;
        }

        .meta-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 7px 0;
            border-bottom: 1px dashed rgba(28, 24, 21, 0.1);
        }

        .meta-row:last-child { border-bottom: none; }
        .meta-row span { color: var(--ink-muted); font-weight: 600; }

        .btn-group {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .track-btn {
            display: block;
            background: linear-gradient(135deg, var(--terracotta), #C64612);
            color: #FFF8F0;
            text-decoration: none;
            padding: 15px 28px;
            border-radius: 30px;
            font-size: 13px;
            font-weight: 800;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            box-shadow: 0 10px 24px rgba(168, 56, 11, 0.28);
            transition: transform 0.2s ease, background 0.2s ease;
        }

        .track-btn:hover {
            background: var(--terracotta-dark);
            transform: translateY(-2px);
        }

        .home-btn {
            display: block;
            background: transparent;
            color: var(--ink);
            border: 1.5px solid rgba(28, 24, 21, 0.16);
            text-decoration: none;
            padding: 13px 26px;
            border-radius: 30px;
            font-size: 12.5px;
            font-weight: 700;
            transition: all 0.2s ease;
        }

        .home-btn:hover {
            border-color: var(--terracotta);
            color: var(--terracotta);
        }
    </style>
</head>
<body>

    <canvas id="confettiCanvas"></canvas>

    <div class="receipt-card">
        <div class="check-badge">
            <svg class="check-svg" width="38" height="38" viewBox="0 0 36 36" fill="none">
                <path d="M8 18.5L15 25.5L28 11.5" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
            </svg>
        </div>

        <div class="eyebrow">FRESH FROM THE WOK</div>
        <h1>Order Confirmed!</h1>
        <p>Your artisan kitchen has fired up the wok and is preparing your feast.</p>

        <div class="meta-box">
            <div class="meta-row">
                <span>Order ID</span>
                <strong>#CRV-<%= orderId %></strong>
            </div>
            <div class="meta-row">
                <span>Estimated Arrival</span>
                <strong style="color: #1E7E34;">25 – 30 mins</strong>
            </div>
            <div class="meta-row">
                <span>Payment Method</span>
                <strong><%= paymentMethod %></strong>
            </div>
            <div class="meta-row">
                <span>Total Paid</span>
                <strong style="color: var(--terracotta); font-size: 16px;">₹<%= String.format("%.2f", orderTotal) %></strong>
            </div>
        </div>

        <div class="btn-group">
            <a href="orders" class="track-btn">Track Live Order →</a>
            <a href="home" class="home-btn">Continue Browsing</a>
        </div>
    </div>

    <script>
        (function launchCelebrationConfetti() {
            const canvas = document.getElementById("confettiCanvas");
            const ctx = canvas.getContext("2d");
            canvas.width = window.innerWidth;
            canvas.height = window.innerHeight;

            const colors = ["#A8380B", "#FF7A00", "#FFB800", "#1E7E34", "#D14E17"];
            const pieces = [];

            for (let i = 0; i < 65; i++) {
                pieces.push({
                    x: canvas.width * 0.5 + (Math.random() - 0.5) * 140,
                    y: canvas.height * 0.42,
                    w: Math.random() * 9 + 5,
                    h: Math.random() * 5 + 4,
                    color: colors[Math.floor(Math.random() * colors.length)],
                    vx: (Math.random() - 0.5) * 14,
                    vy: (Math.random() - 0.85) * 15,
                    gravity: 0.34,
                    angle: Math.random() * 360,
                    spin: (Math.random() - 0.5) * 10,
                    alpha: 1
                });
            }

            let frame = 0;
            function animate() {
                ctx.clearRect(0, 0, canvas.width, canvas.height);
                let activeCount = 0;

                pieces.forEach(function (p) {
                    p.x += p.vx;
                    p.y += p.vy;
                    p.vy += p.gravity;
                    p.vx *= 0.985;
                    p.angle += p.spin;
                    if (frame > 75) p.alpha -= 0.015;

                    if (p.alpha > 0 && p.y < canvas.height + 30) {
                        activeCount++;
                        ctx.save();
                        ctx.globalAlpha = Math.max(0, p.alpha);
                        ctx.translate(p.x, p.y);
                        ctx.rotate((p.angle * Math.PI) / 180);
                        ctx.fillStyle = p.color;
                        ctx.fillRect(-p.w / 2, -p.h / 2, p.w, p.h);
                        ctx.restore();
                    }
                });

                frame++;
                if (activeCount > 0) {
                    requestAnimationFrame(animate);
                }
            }

            animate();
        })();
    </script>

</body>
</html>