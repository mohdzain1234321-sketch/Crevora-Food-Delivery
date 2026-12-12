<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map, com.food.model.Restaurant, com.food.model.Cart, com.food.model.CartItem, com.food.model.User" %>
<%
    User loggedInUser = (User) session.getAttribute("user");
    Cart sessionCart = (Cart) session.getAttribute("cart");
    int totalCartItems = 0;
    if (sessionCart != null && sessionCart.getItems() != null) {
        for (CartItem ci : sessionCart.getItems().values()) {
            totalCartItems += ci.getQuantity();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Crevora — Artisan Street Kitchen & Food Delivery</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,700;0,800;0,900;1,600;1,700&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --terracotta: #A8380B;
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
            scroll-behavior: smooth;
        }

        body {
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: var(--cream);
            color: var(--ink);
            overflow-x: hidden;
        }

        body.intro-locked {
            overflow: hidden;
        }

        /* =========================================================================
           SEAMLESS 3-STAGE LOGO-TO-PLATE INTRO OVERLAY (CREVORA)
           ========================================================================= */
        .logo-intro-overlay {
            position: fixed;
            inset: 0;
            z-index: 9999;
            pointer-events: auto;
            overflow: hidden;
        }

        .logo-intro-overlay.is-complete {
            pointer-events: none;
            visibility: hidden;
        }

        .intro-backdrop {
            position: absolute;
            inset: 0;
            background: radial-gradient(circle at 50% 48%, #C44614 0%, var(--terracotta) 55%, var(--terracotta-dark) 100%);
            transition: opacity 0.85s cubic-bezier(0.22, 1, 0.36, 1);
            will-change: opacity;
        }

        .intro-backdrop-cream {
            position: absolute;
            inset: 0;
            background: radial-gradient(circle at 50% 52%, #FFFDF8 0%, var(--cream) 65%, var(--cream-deep) 100%);
            opacity: 0;
            transition: opacity 0.95s cubic-bezier(0.22, 1, 0.36, 1);
            will-change: opacity;
        }

        /* Top-Docked Crevora Brand Header */
        .intro-logo-origin {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) scale(1);
            z-index: 30;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
            color: #FFF8F0;
            transition: top 0.85s cubic-bezier(0.22, 1, 0.36, 1),
                        transform 0.85s cubic-bezier(0.22, 1, 0.36, 1),
                        color 0.75s ease,
                        opacity 0.65s ease;
            will-change: top, transform, opacity;
        }

        .intro-logo-origin.dock-top {
            top: 38px;
            transform: translate(-50%, 0%) scale(0.64);
        }

        .intro-logo-origin.cream-ink {
            color: var(--ink);
        }

        .intro-logo-ring {
            width: 88px;
            height: 88px;
            border-radius: 50%;
            background: rgba(255, 248, 240, 0.14);
            border: 2px solid rgba(255, 248, 240, 0.45);
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 18px 44px rgba(0, 0, 0, 0.32);
            animation: logoPulseIn 0.8s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        .intro-logo-origin.cream-ink .intro-logo-ring {
            background: rgba(168, 56, 11, 0.08);
            border-color: rgba(168, 56, 11, 0.25);
            box-shadow: 0 12px 28px rgba(28, 24, 21, 0.12);
        }

        .intro-brand-title {
            font-family: 'Playfair Display', serif;
            font-size: 36px;
            font-weight: 900;
            letter-spacing: 2.5px;
        }

        .intro-brand-sub {
            font-size: 10.5px;
            letter-spacing: 3.4px;
            text-transform: uppercase;
            opacity: 0.85;
            font-style: italic;
        }

        /* Realistic PNG Stage */
        .intro-png-stage {
            position: absolute;
            inset: 0;
            pointer-events: none;
        }

        /* Stage 1: Chopsticks + Noodles (01_hero_noodles_with_shrimp.png) */
        .intro-chopsticks {
            position: absolute;
            top: 56%;
            left: 50%;
            width: min(56vw, 475px);
            opacity: 0;
            transform: translate(-50%, -65%) scale(0.15) rotate(-14deg);
            filter: drop-shadow(0 38px 46px rgba(24, 6, 0, 0.52));
            will-change: transform, opacity;
        }

        .intro-chopsticks img {
            width: 100%;
            height: auto;
            display: block;
        }

        /* Stage 2: Twisting & Curling Noodle Roll (02_spiral_noodles.png) */
        .intro-spiral {
            position: absolute;
            top: 59.5%;
            left: 50%;
            width: min(35vw, 300px);
            opacity: 0;
            transform: translate(-50%, -50%) scale(0.35) rotate(-40deg);
            filter: drop-shadow(0 30px 38px rgba(45, 22, 8, 0.26));
            will-change: transform, opacity;
        }

        .intro-spiral img {
            width: 100%;
            height: auto;
            display: block;
        }

        /* Stage 2B: Orbiting Real Ingredients */
        .intro-ing {
            position: absolute;
            top: 59.5%;
            left: 50%;
            width: var(--sz, 104px);
            height: var(--sz, 104px);
            opacity: 0;
            transform: translate(-50%, -50%) scale(0.2);
            filter: drop-shadow(0 18px 24px rgba(28, 24, 21, 0.24));
            will-change: transform, opacity;
        }

        .intro-ing img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        /* Stage 3: Plated Pad Thai (09_plated_pad_thai.png) — Glides seamlessly into Hero Dish Slot */
        .intro-plated {
            position: fixed;
            top: 58%;
            left: 50%;
            width: min(74vw, 570px);
            opacity: 0;
            transform: translate(-50%, -42%) scale(0.76);
            filter: drop-shadow(0 34px 44px rgba(28, 24, 21, 0.26));
            will-change: top, left, width, transform, opacity;
            z-index: 25;
        }

        .intro-plated img {
            width: 100%;
            height: auto;
            display: block;
        }

        .intro-caption {
            position: absolute;
            bottom: 30px;
            left: 50%;
            transform: translateX(-50%);
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 3px;
            text-transform: uppercase;
            color: #FFE4CC;
            z-index: 35;
            white-space: nowrap;
            transition: color 0.5s ease, opacity 0.5s ease;
        }

        .intro-caption.cream-ink {
            color: var(--terracotta);
        }

        .skip-intro-btn {
            position: absolute;
            top: 22px;
            right: 26px;
            z-index: 40;
            background: rgba(28, 24, 21, 0.25);
            backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.35);
            color: #FFF8F0;
            padding: 8px 18px;
            border-radius: 30px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            cursor: pointer;
            transition: all 0.25s ease;
        }

        .skip-intro-btn.cream-ink {
            background: rgba(28, 24, 21, 0.08);
            border-color: rgba(28, 24, 21, 0.2);
            color: var(--ink);
        }

        @keyframes logoPulseIn {
            0% { opacity: 0; transform: scale(0.55); }
            70% { opacity: 1; transform: scale(1.06); }
            100% { opacity: 1; transform: scale(1); }
        }

        /* ================= ADAPTIVE EDITORIAL NAVBAR ================= */
        .navbar {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            padding: 18px 5%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            z-index: 1000;
            color: #FFF8F0;
            transition: background 0.3s ease, color 0.3s ease, padding 0.3s ease, box-shadow 0.3s ease;
        }

        .navbar.scrolled {
            background: rgba(250, 245, 232, 0.96);
            backdrop-filter: blur(18px);
            -webkit-backdrop-filter: blur(18px);
            color: var(--ink);
            padding: 13px 5%;
            box-shadow: 0 6px 26px rgba(28, 24, 21, 0.1);
            border-bottom: 1px solid rgba(28, 24, 21, 0.08);
        }

        .brand-logo {
            display: flex;
            align-items: center;
            gap: 11px;
            text-decoration: none;
            color: inherit;
        }

        .brand-wordmark {
            display: flex;
            flex-direction: column;
            line-height: 1;
        }

        .brand-wordmark strong {
            font-family: 'Playfair Display', serif;
            font-size: 27px;
            font-weight: 900;
            letter-spacing: 1px;
        }

        .brand-wordmark span {
            font-size: 9.5px;
            letter-spacing: 2.6px;
            text-transform: uppercase;
            opacity: 0.82;
            margin-top: 3px;
            font-style: italic;
        }

        .nav-links {
            display: flex;
            list-style: none;
            align-items: center;
            gap: 26px;
        }

        .nav-links a {
            text-decoration: none;
            color: inherit;
            font-size: 11.5px;
            font-weight: 700;
            letter-spacing: 1.8px;
            text-transform: uppercase;
            position: relative;
        }

        .nav-links a::after {
            content: '';
            position: absolute;
            bottom: -5px;
            left: 0;
            width: 0;
            height: 1.5px;
            background: currentColor;
            transition: width 0.3s ease;
        }

        .nav-links a:hover::after {
            width: 100%;
        }

        .nav-actions {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .pill-cta {
            border: 1.5px solid currentColor;
            padding: 8px 18px;
            border-radius: 30px;
            font-size: 11px !important;
            font-weight: 700;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            text-decoration: none;
            color: inherit;
            background: transparent;
            cursor: pointer;
            transition: all 0.25s ease;
        }

        .pill-cta:hover {
            background: #FFF8F0;
            color: var(--terracotta);
            border-color: #FFF8F0;
        }

        .navbar.scrolled .pill-cta:hover {
            background: var(--ink);
            color: var(--cream);
            border-color: var(--ink);
        }

        .cart-btn {
            background: var(--ink);
            color: #FFF8F0 !important;
            padding: 9px 14px;
            border-radius: 8px;
            font-size: 12px !important;
            font-weight: 700;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        /* ================= HERO SECTION WITH MULTI-DISH STUDIO CAROUSEL ================= */
        .act-hero {
            position: relative;
            min-height: 94vh;
            background: radial-gradient(circle at 74% 48%, #C44614 0%, var(--terracotta) 56%, var(--terracotta-dark) 100%);
            color: #FFF8F0;
            display: flex;
            align-items: center;
            padding: 120px 8% 70px;
            overflow: hidden;
        }

        .vertical-marker {
            position: absolute;
            left: 28px;
            top: 50%;
            transform: translateY(-50%);
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 14px;
            font-size: 10px;
            letter-spacing: 2.5px;
            text-transform: uppercase;
            opacity: 0.72;
        }

        .vertical-marker span {
            writing-mode: vertical-rl;
            transform: rotate(180deg);
        }

        .vertical-line {
            width: 1px;
            height: 75px;
            background: rgba(255, 248, 240, 0.45);
        }

        .hero-grid {
            max-width: 1280px;
            width: 100%;
            margin: 0 auto;
            display: grid;
            grid-template-columns: 0.92fr 1.08fr;
            align-items: center;
            gap: 28px;
            position: relative;
            z-index: 2;
        }

        .eyebrow {
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 3px;
            text-transform: uppercase;
            color: #FFD6BA;
            margin-bottom: 14px;
        }

        .hero-title {
            font-family: 'Playfair Display', serif;
            font-size: clamp(54px, 6.8vw, 88px);
            font-weight: 900;
            line-height: 0.96;
            letter-spacing: -1px;
            margin-bottom: 22px;
        }

        .hero-sub {
            font-size: 16px;
            line-height: 1.65;
            color: rgba(255, 248, 240, 0.9);
            max-width: 400px;
            margin-bottom: 28px;
        }

        .hero-search-bar {
            display: flex;
            background: rgba(255, 248, 240, 0.97);
            border-radius: 40px;
            padding: 5px;
            max-width: 470px;
            margin-bottom: 24px;
            box-shadow: 0 14px 34px rgba(35, 10, 2, 0.35);
        }

        .hero-search-bar input {
            flex: 1;
            border: none;
            background: transparent;
            padding: 12px 20px;
            font-size: 14px;
            color: var(--ink);
            outline: none;
            font-family: inherit;
        }

        .hero-search-bar button {
            background: var(--ink);
            color: #FFF8F0;
            border: none;
            padding: 11px 24px;
            border-radius: 30px;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            cursor: pointer;
            transition: background 0.25s ease;
        }

        .hero-search-bar button:hover {
            background: var(--terracotta-dark);
        }

        .btn-cream-solid {
            background: #FFF8F0;
            color: var(--terracotta-dark);
            text-decoration: none;
            padding: 14px 30px;
            border-radius: 40px;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1.8px;
            text-transform: uppercase;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            box-shadow: 0 14px 30px rgba(0, 0, 0, 0.26);
            transition: transform 0.25s ease;
        }

        .btn-cream-solid:hover {
            transform: translateY(-3px);
        }

        /* Multi-Dish Rotating Studio Showcase */
        .hero-dish-showcase {
            position: relative;
            height: 540px;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
        }

        .dish-orbit-ring {
            position: relative;
            width: 500px;
            height: 440px;
            max-width: 92vw;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .hero-dish-slide {
            position: absolute;
            inset: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transform: translateX(70px) scale(0.84) rotate(8deg);
            transition: opacity 0.85s cubic-bezier(0.22, 1, 0.36, 1),
                        transform 0.95s cubic-bezier(0.22, 1, 0.36, 1);
            pointer-events: none;
        }

        .hero-dish-slide.active {
            opacity: 1;
            transform: translateX(0) scale(1) rotate(0deg);
            pointer-events: auto;
        }

        .hero-dish-slide.exit-left {
            opacity: 0;
            transform: translateX(-70px) scale(0.84) rotate(-8deg);
        }

        /* Cutout Pad Thai Plate */
        .hero-dish-slide img.cutout-dish {
            width: 112%;
            max-width: 620px;
            height: auto;
            object-fit: contain;
            filter: drop-shadow(0 36px 42px rgba(32, 8, 0, 0.54));
            animation: gentleHover 4.8s ease-in-out infinite;
        }

        /* Studio Ceramic-Framed Gourmet Plates (Pizza, Biryani, Burger, Ramen) */
        .studio-plate-frame {
            width: 390px;
            height: 390px;
            max-width: 82vw;
            max-height: 82vw;
            border-radius: 50%;
            padding: 16px;
            background: radial-gradient(circle at 35% 30%, #FFFFFF 0%, #F4EFE4 72%, #D7CEBE 100%);
            box-shadow: 0 38px 65px rgba(32, 8, 0, 0.58), inset 0 2px 8px rgba(255, 255, 255, 0.95);
            animation: gentleHover 4.8s ease-in-out infinite;
        }

        .studio-plate-frame img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 50%;
            box-shadow: 0 10px 22px rgba(0, 0, 0, 0.18);
        }

        /* Dish Caption & Interactive Selector Pills */
        .dish-carousel-controls {
            margin-top: 14px;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 10px;
            z-index: 5;
        }

        .active-dish-caption {
            font-size: 11.5px;
            font-weight: 800;
            letter-spacing: 2.2px;
            text-transform: uppercase;
            color: #FFE4CC;
        }

        .dish-dots {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .dish-dot {
            width: 26px;
            height: 5px;
            border-radius: 4px;
            border: none;
            background: rgba(255, 248, 240, 0.32);
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .dish-dot.active {
            width: 44px;
            background: #FFF8F0;
        }

        /* ================= CREVORA FOOD CATEGORIES & RESTAURANTS ================= */
        .container {
            max-width: 1220px;
            margin: 55px auto;
            padding: 0 24px;
        }

        .section-title {
            font-family: 'Playfair Display', serif;
            font-size: 32px;
            font-weight: 900;
            margin-bottom: 26px;
            color: var(--ink);
            border-left: 5px solid var(--terracotta);
            padding-left: 16px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
        }

        .food-grid {
            display: grid;
            grid-template-columns: repeat(6, 1fr);
            gap: 18px;
            margin-bottom: 60px;
        }

        .food-card {
            background: #FFFFFF;
            border-radius: 20px;
            padding: 18px 12px;
            text-align: center;
            box-shadow: 0 8px 24px rgba(28, 24, 21, 0.06);
            border: 1.5px solid rgba(28, 24, 21, 0.06);
            cursor: pointer;
            transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .food-card:hover,
        .food-card.selected {
            transform: translateY(-7px);
            border-color: var(--terracotta);
            background: #FFF9F0;
            box-shadow: 0 16px 30px rgba(168, 56, 11, 0.14);
        }

        .food-card img {
            width: 88px;
            height: 88px;
            border-radius: 50%;
            object-fit: cover;
            margin-bottom: 12px;
            box-shadow: 0 6px 14px rgba(0, 0, 0, 0.12);
            transition: transform 0.35s ease;
        }

        .food-card:hover img {
            transform: rotate(8deg) scale(1.08);
        }

        .food-card h3 {
            font-size: 15px;
            font-weight: 700;
            color: var(--ink);
        }

        .restaurant-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 24px;
        }

        .restaurant-card {
            background: #FFFFFF;
            border: 1px solid rgba(28, 24, 21, 0.07);
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 10px 28px rgba(28, 24, 21, 0.06);
            display: flex;
            flex-direction: column;
            transition: transform 0.35s cubic-bezier(0.16, 1, 0.3, 1), box-shadow 0.35s ease;
            opacity: 0;
            transform: translateY(24px);
        }

        .restaurant-card.visible {
            opacity: 1;
            transform: translateY(0);
        }

        .restaurant-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 18px 36px rgba(168, 56, 11, 0.15);
        }

        .card-img-wrapper {
            position: relative;
            height: 185px;
            overflow: hidden;
        }

        .card-img-wrapper img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }

        .restaurant-card:hover .card-img-wrapper img {
            transform: scale(1.08);
        }

        .status-badge {
            position: absolute;
            top: 12px;
            right: 12px;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: #FFFFFF;
        }

        .status-open { background-color: #1E7E34; }
        .status-closed { background-color: #6C757D; }

        .card-body {
            padding: 18px;
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 8px;
            margin-bottom: 8px;
        }

        .restaurant-name {
            font-family: 'Playfair Display', serif;
            font-size: 20px;
            font-weight: 800;
            color: var(--ink);
        }

        .rating-badge {
            background-color: var(--cream);
            color: var(--terracotta);
            border: 1px solid rgba(168, 56, 11, 0.25);
            padding: 3px 9px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 800;
            white-space: nowrap;
        }

        .cuisine-type {
            color: var(--ink-muted);
            font-size: 13.5px;
            margin-bottom: 6px;
        }

        .restaurant-address {
            color: #8A7F73;
            font-size: 12.5px;
            margin-bottom: 14px;
        }

        .card-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-top: 12px;
            border-top: 1px solid #F0EAE0;
        }

        .delivery-time {
            font-size: 12.5px;
            font-weight: 700;
            color: var(--ink);
        }

        .view-menu-btn {
            background: var(--ink);
            color: var(--cream);
            text-decoration: none;
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            transition: background 0.25s ease, transform 0.2s ease;
        }

        .view-menu-btn:hover {
            background: var(--terracotta);
            transform: translateY(-2px);
        }

        .view-menu-btn.disabled {
            background: #CCC;
            pointer-events: none;
        }

        footer {
            background: var(--ink);
            color: #B8AFA6;
            text-align: center;
            padding: 32px 20px;
            margin-top: 70px;
            font-size: 13.5px;
        }

        footer span {
            color: #FF8C42;
            font-weight: 700;
        }

        @keyframes gentleHover {
            0%, 100% { transform: translateY(0px); }
            50% { transform: translateY(-13px); }
        }

        @media (max-width: 1050px) {
            .food-grid { grid-template-columns: repeat(3, 1fr); }
            .restaurant-grid { grid-template-columns: repeat(2, 1fr); }
        }

        @media (max-width: 860px) {
            .hero-grid { grid-template-columns: 1fr; text-align: center; }
            .hero-sub, .hero-search-bar { margin-left: auto; margin-right: auto; }
            .nav-links, .vertical-marker { display: none; }
            .food-grid { grid-template-columns: repeat(2, 1fr); }
            .restaurant-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body class="intro-locked">

    <!-- =========================================================================
         SEAMLESS 3-STAGE LOGO-TO-PLATE INTRO OVERLAY (CREVORA)
         ========================================================================= -->
    <div class="logo-intro-overlay" id="logoIntroOverlay">
        <div class="intro-backdrop" id="introBackdropTerra"></div>
        <div class="intro-backdrop-cream" id="introBackdropCream"></div>

        <button type="button" class="skip-intro-btn" id="skipIntroBtn">Skip Intro →</button>

        <!-- Origin: Crevora Emblem Logo -->
        <div class="intro-logo-origin" id="introLogoOrigin">
            <div class="intro-logo-ring">
                <svg width="50" height="50" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <defs>
                        <linearGradient id="introClocheGrad" x1="12" y1="14" x2="52" y2="54" gradientUnits="userSpaceOnUse">
                            <stop offset="0%" stop-color="#FF4518"/>
                            <stop offset="55%" stop-color="#FF7A00"/>
                            <stop offset="100%" stop-color="#FFB800"/>
                        </linearGradient>
                    </defs>
                    <circle cx="32" cy="14" r="3.2" fill="currentColor"/>
                    <circle cx="32" cy="36" r="20" fill="url(#introClocheGrad)" stroke="currentColor" stroke-width="2.6"/>
                    <path d="M11 39C20 41 28 36 35 29" stroke="#FFF8F0" stroke-width="3.6" stroke-linecap="round"/>
                    <path d="M53 33C44 31 36 36 29 43" stroke="#1C1815" stroke-width="3.4" stroke-linecap="round"/>
                </svg>
            </div>
            <div class="intro-brand-title">CREVORA</div>
            <div class="intro-brand-sub">street &amp; artisan kitchen</div>
        </div>

        <!-- Realistic Studio PNG Stage -->
        <div class="intro-png-stage">
            <!-- Stage 1: Chopsticks + Noodles (01_hero_noodles_with_shrimp.png) -->
            <div class="intro-chopsticks" id="introChopsticks">
                <img src="images/01_hero_noodles_with_shrimp.png" alt="Chopsticks lifting Pad Thai">
            </div>

            <!-- Stage 2: Twisting & Curling Noodle Roll (02_spiral_noodles.png) -->
            <div class="intro-spiral" id="introSpiral">
                <img src="images/02_spiral_noodles.png" alt="Twisting Pad Thai noodle roll">
            </div>

            <!-- Stage 2B: Orbiting Real Ingredients -->
            <div class="intro-ing" data-ox="-260" data-oy="-105" data-rot="-18" style="--sz: 108px;">
                <img src="images/03_single_cooked_shrimp.png" alt="Cooked Shrimp">
            </div>
            <div class="intro-ing" data-ox="255" data-oy="-115" data-rot="16" style="--sz: 90px;">
                <img src="images/07_fresh_lime_wedge.png" alt="Fresh Lime">
            </div>
            <div class="intro-ing" data-ox="280" data-oy="15" data-rot="-12" style="--sz: 106px;">
                <img src="images/05_roasted_crushed_peanuts.png" alt="Roasted Peanuts">
            </div>
            <div class="intro-ing" data-ox="235" data-oy="145" data-rot="22" style="--sz: 98px;">
                <img src="images/04_red_birdseye_chili.png" alt="Red Chili">
            </div>
            <div class="intro-ing" data-ox="-275" data-oy="20" data-rot="-14" style="--sz: 112px;">
                <img src="images/06_fresh_bean_sprouts.png" alt="Bean Sprouts">
            </div>
            <div class="intro-ing" data-ox="-230" data-oy="145" data-rot="15" style="--sz: 108px;">
                <img src="images/08_dark_wood_chopsticks.png" alt="Dark Wood Chopsticks">
            </div>

            <!-- Stage 3: Plated Pad Thai (09_plated_pad_thai.png) — Glides seamlessly into Hero Dish Slot -->
            <div class="intro-plated" id="introPlated">
                <img src="images/09_plated_pad_thai.png" alt="Plated Royal Pad Thai">
            </div>
        </div>

        <div class="intro-caption" id="introCaption">01 • EMERGING FROM CREVORA</div>
    </div>

    <!-- ================= ADAPTIVE EDITORIAL NAVBAR ================= -->
    <nav class="navbar" id="mainNavbar">
        <a href="home" class="brand-logo">
            <svg width="42" height="42" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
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
                <span>street &amp; artisan kitchen</span>
            </div>
        </a>

        <ul class="nav-links">
            <li><a href="home">Home</a></li>
            <li><a href="#foods">Foods</a></li>
            <li><a href="#restaurants">Restaurants</a></li>
            <li><a href="orders">My Orders</a></li>
            <li><a href="signup.html">Sign Up</a></li>
        </ul>

        <div class="nav-actions">
            <button type="button" class="pill-cta" id="replayLogoIntroBtn">↻ Replay Logo Intro</button>
            <a href="cart.jsp" class="cart-btn">🛒 <span id="cart-count"><%= totalCartItems %></span></a>
            <% if (loggedInUser != null) { %>
                <a href="profile" class="pill-cta">👤 <%= loggedInUser.getName() %></a>
            <% } else { %>
                <a href="login.jsp" class="pill-cta">Login</a>
            <% } %>
        </div>
    </nav>

    <!-- ================= MAIN HOMEPAGE WITH MULTI-DISH ROTATING SHOWCASE ================= -->
    <section class="act-hero" id="act-hero">
        <div class="vertical-marker">
            <span>01</span>
            <div class="vertical-line"></div>
            <span>CREVORA</span>
        </div>

        <div class="hero-grid">
            <div>
                <p class="eyebrow">FRESH FROM THE WOK</p>
                <h1 class="hero-title">LOVE AT<br>FIRST<br>BITE.</h1>
                <p class="hero-sub">Fired in a hot wok. Finished with fresh lime, crushed roasted peanuts, and delivered hot &amp; fresh to your door.</p>

                <div class="hero-search-bar">
                    <input type="text" id="searchInput" placeholder="Search for Pad Thai, pizza, biryani, or restaurants..." onkeyup="filterRestaurants()">
                    <button type="button" onclick="scrollToRestaurants()">Search</button>
                </div>

                <a href="#restaurants" class="btn-cream-solid">Explore Restaurants <span>→</span></a>
            </div>

            <!-- Multi-Dish Studio Carousel -->
            <div class="hero-dish-showcase" id="heroDishShowcase">
                <div class="dish-orbit-ring">
                    <!-- Dish 1: Served Royal Pad Thai -->
                    <div class="hero-dish-slide active" data-label="01 • Royal Tiger Shrimp Pad Thai">
                        <img class="cutout-dish" id="heroTargetPlate" src="images/09_plated_pad_thai.png" alt="Served Royal Pad Thai">
                    </div>

                    <!-- Dish 2: Wood-Fired Margherita Pizza -->
                    <div class="hero-dish-slide" data-label="02 • Wood-Fired Neapolitan Pizza">
                        <div class="studio-plate-frame">
                            <img src="https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=800&q=85" alt="Wood-Fired Neapolitan Pizza">
                        </div>
                    </div>

                    <!-- Dish 3: Hyderabadi Dum Biryani -->
                    <div class="hero-dish-slide" data-label="03 • Hyderabadi Saffron Dum Biryani">
                        <div class="studio-plate-frame">
                            <img src="https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=800&q=85" alt="Hyderabadi Saffron Dum Biryani">
                        </div>
                    </div>

                    <!-- Dish 4: Double Smash Gourmet Burger -->
                    <div class="hero-dish-slide" data-label="04 • Double Smash Cheddar Burger">
                        <div class="studio-plate-frame">
                            <img src="https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=800&q=85" alt="Double Smash Cheddar Burger">
                        </div>
                    </div>

                    <!-- Dish 5: Spicy Tonkotsu Ramen Bowl -->
                    <div class="hero-dish-slide" data-label="05 • Spicy Wok Ramen Bowl">
                        <div class="studio-plate-frame">
                            <img src="https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=800&q=85" alt="Spicy Wok Ramen Bowl">
                        </div>
                    </div>
                </div>

                <div class="dish-carousel-controls">
                    <span class="active-dish-caption" id="activeDishCaption">01 • Royal Tiger Shrimp Pad Thai</span>
                    <div class="dish-dots" id="dishDots">
                        <button type="button" class="dish-dot active" data-index="0" aria-label="Dish 1"></button>
                        <button type="button" class="dish-dot" data-index="1" aria-label="Dish 2"></button>
                        <button type="button" class="dish-dot" data-index="2" aria-label="Dish 3"></button>
                        <button type="button" class="dish-dot" data-index="3" aria-label="Dish 4"></button>
                        <button type="button" class="dish-dot" data-index="4" aria-label="Dish 5"></button>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- CREVORA POPULAR FOODS & RESTAURANTS -->
    <div class="container">
        <h2 class="section-title" id="foods">Explore Popular Foods</h2>
        <div class="food-grid">
            <div class="food-card" onclick="quickFilter('Pizza', this)">
                <img src="https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=300&q=80" alt="Pizza">
                <h3>Pizza</h3>
            </div>
            <div class="food-card" onclick="quickFilter('Biryani', this)">
                <img src="https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=300&q=80" alt="Biryani">
                <h3>Biryani</h3>
            </div>
            <div class="food-card" onclick="quickFilter('Burger', this)">
                <img src="https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=300&q=80" alt="Burgers">
                <h3>Burgers</h3>
            </div>
            <div class="food-card" onclick="quickFilter('South Indian', this)">
                <img src="https://images.unsplash.com/photo-1630383249896-424e482df921?auto=format&fit=crop&w=300&q=80" alt="South Indian">
                <h3>South Indian</h3>
            </div>
            <div class="food-card" onclick="quickFilter('Chinese', this)">
                <img src="https://images.unsplash.com/photo-1585032226651-759b368d7246?auto=format&fit=crop&w=300&q=80" alt="Chinese">
                <h3>Chinese</h3>
            </div>
            <div class="food-card" onclick="quickFilter('', this)">
                <img src="https://images.unsplash.com/photo-1551024601-bec78aea704b?auto=format&fit=crop&w=300&q=80" alt="All">
                <h3>Show All</h3>
            </div>
        </div>

        <%
            List<Restaurant> restaurantList = (List<Restaurant>) request.getAttribute("restaurantList");
            int totalKitchens = (restaurantList != null) ? restaurantList.size() : 0;
        %>

        <h2 class="section-title" id="restaurants">
            <span>Top Restaurants Near You</span>
            <span id="resultCount" style="font-size: 14px; font-weight: 700; color: var(--terracotta);">Showing all <%= totalKitchens %> kitchen(s)</span>
        </h2>

        <div class="restaurant-grid" id="restaurantList">
            <%
                if (restaurantList != null && !restaurantList.isEmpty()) {
                    for (Restaurant r : restaurantList) {
                        boolean active = r.isActive();
            %>
            <div class="restaurant-card" data-name="<%= r.getName() %>" data-cuisine="<%= r.getCuisineType() %>">
                <div class="card-img-wrapper">
                    <img src="<%= r.getImagePath() %>"
                         alt="<%= r.getName() %>">
                        
                    <span class="status-badge <%= active ? "status-open" : "status-closed" %>">
                        <%= active ? "Open" : "Closed" %>
                    </span>
                </div>
                <div class="card-body">
                    <div>
                        <div class="card-header">
                            <h3 class="restaurant-name"><%= r.getName() %></h3>
                            <span class="rating-badge">★ <%= r.getRating() %></span>
                        </div>
                        <p class="cuisine-type"><%= r.getCuisineType() %></p>
                        <p class="restaurant-address">📍 <%= r.getAddress() %></p>
                    </div>
                    <div class="card-footer">
                        <span class="delivery-time">⏱ <%= r.getDeliveryTime() %> mins</span>
                        <% if (active) { %>
                            <a href="menu?restaurantId=<%= r.getRestaurantID() %>" class="view-menu-btn">View Menu</a>
                        <% } else { %>
                            <a href="#" class="view-menu-btn disabled">Unavailable</a>
                        <% } %>
                    </div>
                </div>
            </div>
            <%
                    }
                } else {
            %>
                <p style="grid-column: 1 / -1; text-align: center; color: #666; font-size: 16px;">
                    No restaurants found in the database right now.
                </p>
            <%
                }
            %>
        </div>
    </div>

    <footer>
        <p>&copy; 2026 <span>Crevora</span> Food Delivery Application. All rights reserved.</p>
    </footer>

    <script>
        /* =====================================================================
           1. MULTI-DISH HERO CAROUSEL ENGINE
           ===================================================================== */
        const dishSlides = document.querySelectorAll('.hero-dish-slide');
        const dishDots = document.querySelectorAll('.dish-dot');
        const activeDishCaption = document.getElementById('activeDishCaption');
        let currentDishIdx = 0;
        let dishTimer = null;

        function showHeroDish(index) {
            if (index === currentDishIdx) return;
            const prevSlide = dishSlides[currentDishIdx];
            const nextSlide = dishSlides[index];

            prevSlide.classList.remove('active');
            prevSlide.classList.add('exit-left');
            setTimeout(function() { prevSlide.classList.remove('exit-left'); }, 950);

            nextSlide.classList.add('active');
            dishDots.forEach(function(dot, i) { dot.classList.toggle('active', i === index); });
            activeDishCaption.textContent = nextSlide.getAttribute('data-label');
            currentDishIdx = index;
        }

        function startDishRotation() {
            stopDishRotation();
            dishTimer = setInterval(function() {
                const next = (currentDishIdx + 1) % dishSlides.length;
                showHeroDish(next);
            }, 3400);
        }

        function stopDishRotation() {
            if (dishTimer) {
                clearInterval(dishTimer);
                dishTimer = null;
            }
        }

        dishDots.forEach(function(dot) {
            dot.addEventListener('click', function() {
                const idx = parseInt(dot.getAttribute('data-index'), 10);
                showHeroDish(idx);
                startDishRotation();
            });
        });

        /* =====================================================================
           2. SILKY-SMOOTH 3-STAGE LOGO-TO-PLATE-TO-HOMEPAGE ENGINE (JSP-EL SAFE)
           ===================================================================== */
        const overlay = document.getElementById('logoIntroOverlay');
        const backdropTerra = document.getElementById('introBackdropTerra');
        const backdropCream = document.getElementById('introBackdropCream');
        const logoOrigin = document.getElementById('introLogoOrigin');
        const introChopsticks = document.getElementById('introChopsticks');
        const introSpiral = document.getElementById('introSpiral');
        const introIngredients = document.querySelectorAll('.intro-ing');
        const introPlated = document.getElementById('introPlated');
        const introCaption = document.getElementById('introCaption');
        const skipIntroBtn = document.getElementById('skipIntroBtn');
        const replayIntroBtn = document.getElementById('replayLogoIntroBtn');
        const heroTargetPlate = document.getElementById('heroTargetPlate');

        let introStartTime = null;
        let introRafId = null;

        function clamp01(v) {
            return Math.max(0, Math.min(1, v));
        }

        function easeOutCubic(t) {
            return 1 - Math.pow(1 - t, 3);
        }

        function easeInOutCubic(t) {
            return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
        }

        function finishLogoIntro() {
            if (introRafId) {
                cancelAnimationFrame(introRafId);
                introRafId = null;
            }
            overlay.classList.add('is-complete');
            heroTargetPlate.style.opacity = '1';
            document.body.classList.remove('intro-locked');
            startDishRotation();
        }

        function runLogoIntroFrame(now) {
            if (!introStartTime) introStartTime = now;
            const t = (now - introStartTime) / 1000;
            const vpScale = Math.min(1, window.innerWidth / 1180);

            if (t >= 0.4) {
                logoOrigin.classList.add('dock-top');
            }

            const toCream = easeInOutCubic(clamp01((t - 1.85) / 0.75));
            const revealHome = easeInOutCubic(clamp01((t - 5.25) / 0.95));

            backdropCream.style.opacity = (toCream * (1 - revealHome)).toFixed(3);
            backdropTerra.style.opacity = (1 - revealHome).toFixed(3);

            if (toCream > 0.5 && revealHome < 0.5) {
                logoOrigin.classList.add('cream-ink');
                introCaption.classList.add('cream-ink');
                skipIntroBtn.classList.add('cream-ink');
            } else {
                logoOrigin.classList.remove('cream-ink');
                introCaption.classList.remove('cream-ink');
                skipIntroBtn.classList.remove('cream-ink');
            }

            logoOrigin.style.opacity = (1 - revealHome).toFixed(3);
            introCaption.style.opacity = (1 - revealHome).toFixed(3);
            skipIntroBtn.style.opacity = (1 - revealHome).toFixed(3);

            // Stage 1: Chopsticks emerge & descend
            const s1In = easeOutCubic(clamp01((t - 0.5) / 0.85));
            const s1Drift = easeInOutCubic(clamp01((t - 1.3) / 1.05));
            const s1Fade = easeInOutCubic(clamp01((t - 1.85) / 0.55));

            const chopScale = 0.16 + s1In * 0.84 - s1Fade * 0.22;
            const chopY = -110 * (1 - s1In) + s1Drift * 95;
            const chopRot = -15 * (1 - s1In) - s1Drift * 22;
            const chopOpacity = clamp01((t - 0.5) / 0.35) * (1 - s1Fade);

            introChopsticks.style.opacity = chopOpacity.toFixed(3);
            introChopsticks.style.transform =
                'translate(-50%, calc(-50% + ' + chopY + 'px)) scale(' + chopScale + ') rotate(' + chopRot + 'deg)';

            // Stage 2: Spiral roll twists, curls & coils down into plate
            const s2In = easeOutCubic(clamp01((t - 1.85) / 0.7));
            const twistProgress = clamp01((t - 2.0) / 2.25);
            const coilIntoPlate = easeInOutCubic(clamp01((t - 3.85) / 0.8));

            const twistAngle = -36 * (1 - s2In) + Math.sin(twistProgress * Math.PI * 2) * 28 + coilIntoPlate * 35;
            const curlX = (0.42 + s2In * 0.58) * (1 - Math.sin(twistProgress * Math.PI * 2) * 0.13) * (1 - coilIntoPlate * 0.45);
            const curlY = (0.42 + s2In * 0.58) * (1 + Math.sin(twistProgress * Math.PI * 2) * 0.08) * (1 - coilIntoPlate * 0.55);
            const spiralY = -36 * (1 - s2In) + coilIntoPlate * 64;
            const spiralOpacity = s2In * (1 - clamp01((t - 4.25) / 0.4));

            introSpiral.style.opacity = spiralOpacity.toFixed(3);
            introSpiral.style.transform =
                'translate(-50%, calc(-50% + ' + spiralY + 'px)) rotate(' + twistAngle + 'deg) scale(' + curlX + ', ' + curlY + ')';

            const orbitCurve = Math.sin(clamp01((t - 2.05) / 2.35) * Math.PI);
            introIngredients.forEach(function(el, idx) {
                const ox = parseFloat(el.getAttribute('data-ox')) * vpScale;
                const oy = parseFloat(el.getAttribute('data-oy')) * vpScale;
                const rot = parseFloat(el.getAttribute('data-rot'));

                const curX = ox * orbitCurve;
                const curY = oy * orbitCurve + Math.sin(t * 3.8 + idx) * 7 * orbitCurve + coilIntoPlate * 50;
                const curScale = 0.28 + orbitCurve * 0.74;
                const curRot = rot * orbitCurve + twistProgress * 24;

                const ingAlpha = clamp01(orbitCurve * 1.9) * (1 - clamp01((t - 4.1) / 0.35));
                el.style.opacity = ingAlpha.toFixed(3);
                el.style.transform =
                    'translate(calc(-50% + ' + curX + 'px), calc(-50% + ' + curY + 'px)) rotate(' + curRot + 'deg) scale(' + curScale + ')';
            });

            // Stage 3: Plate receives noodles & glides into Hero Dish 1 slot
            const plateAppear = easeOutCubic(clamp01((t - 3.95) / 0.85));
            const targetRect = heroTargetPlate.getBoundingClientRect();
            const targetCenterX = targetRect.left + targetRect.width / 2;
            const targetCenterY = targetRect.top + targetRect.height / 2;

            const startCenterX = window.innerWidth * 0.5;
            const startCenterY = window.innerHeight * 0.58;

            const curPlateX = startCenterX + (targetCenterX - startCenterX) * revealHome;
            const curPlateY = startCenterY + (targetCenterY - startCenterY) * revealHome + (1 - plateAppear) * 45;

            const startWidth = Math.min(window.innerWidth * 0.74, 570);
            const targetWidth = targetRect.width || startWidth;
            const curPlateWidth = startWidth + (targetWidth - startWidth) * revealHome;
            const plateScale = 0.84 + plateAppear * 0.16;

            introPlated.style.left = curPlateX + 'px';
            introPlated.style.top = curPlateY + 'px';
            introPlated.style.width = curPlateWidth + 'px';
            introPlated.style.opacity = plateAppear.toFixed(3);
            introPlated.style.transform = 'translate(-50%, -50%) scale(' + plateScale + ')';

            if (t < 1.95) {
                introCaption.textContent = '01 • EMERGING FROM CREVORA';
            } else if (t < 3.95) {
                introCaption.textContent = '02 • TWISTING & CURLING THE WOK';
            } else {
                introCaption.textContent = '03 • SERVED FRESH TO YOUR TABLE';
            }

            if (t >= 6.25) {
                finishLogoIntro();
                return;
            }

            introRafId = requestAnimationFrame(runLogoIntroFrame);
        }

        function startLogoIntro() {
            if (introRafId) cancelAnimationFrame(introRafId);
            stopDishRotation();
            dishSlides.forEach(function(s, i) {
                s.classList.remove('exit-left');
                s.classList.toggle('active', i === 0);
            });
            dishDots.forEach(function(d, i) { d.classList.toggle('active', i === 0); });
            currentDishIdx = 0;
            activeDishCaption.textContent = dishSlides[0].getAttribute('data-label');

            introStartTime = null;
            document.body.classList.add('intro-locked');
            heroTargetPlate.style.opacity = '0';
            overlay.classList.remove('is-complete');
            logoOrigin.classList.remove('dock-top', 'cream-ink');
            introCaption.classList.remove('cream-ink');
            skipIntroBtn.classList.remove('cream-ink');
            backdropTerra.style.opacity = '1';
            backdropCream.style.opacity = '0';
            introChopsticks.style.opacity = '0';
            introSpiral.style.opacity = '0';
            introPlated.style.opacity = '0';
            introIngredients.forEach(function(el) { el.style.opacity = '0'; });
            introRafId = requestAnimationFrame(runLogoIntroFrame);
        }

        skipIntroBtn.addEventListener('click', finishLogoIntro);
        replayIntroBtn.addEventListener('click', function() {
            window.scrollTo({ top: 0, behavior: 'instant' });
            startLogoIntro();
        });

        window.addEventListener('DOMContentLoaded', startLogoIntro);

        /* =====================================================================
           3. NAVBAR SCROLL & LIVE RESTAURANT SEARCH / FILTER
           ===================================================================== */
        const navbar = document.getElementById('mainNavbar');
        const searchInput = document.getElementById('searchInput');

        window.addEventListener('scroll', function() {
            if (window.scrollY > 30) {
                navbar.classList.add('scrolled');
            } else {
                navbar.classList.remove('scrolled');
            }
        });

        function filterRestaurants() {
            const query = searchInput.value.toLowerCase().trim();
            const cards = document.querySelectorAll('.restaurant-card');
            let visibleCount = 0;

            cards.forEach(function(card) {
                const name = card.getAttribute('data-name').toLowerCase();
                const cuisine = card.getAttribute('data-cuisine').toLowerCase();
                if (name.includes(query) || cuisine.includes(query)) {
                    card.style.display = 'flex';
                    visibleCount++;
                } else {
                    card.style.display = 'none';
                }
            });

            document.getElementById('resultCount').textContent = query
                ? 'Found ' + visibleCount + ' kitchen(s) for "' + searchInput.value + '"'
                : 'Showing all ' + visibleCount + ' kitchen(s)';
        }

        function scrollToRestaurants() {
            filterRestaurants();
            document.getElementById('restaurants').scrollIntoView({ behavior: 'smooth' });
        }

        function quickFilter(category, element) {
            searchInput.value = category;
            document.querySelectorAll('.food-card').forEach(function(c) { c.classList.remove('selected'); });
            if (element) element.classList.add('selected');
            scrollToRestaurants();
        }

        const revealObserver = new IntersectionObserver(function(entries) {
            entries.forEach(function(entry, index) {
                if (entry.isIntersecting) {
                    setTimeout(function() { entry.target.classList.add('visible'); }, index * 90);
                }
            });
        }, { threshold: 0.1 });

        document.querySelectorAll('.restaurant-card').forEach(function(card) { revealObserver.observe(card); });

        /* =====================================================================
           4. SIMPLE BACK-BUTTON REFRESH FOR LIVE CART COUNT
           ===================================================================== */
        window.addEventListener('pageshow', function(event) {
            if (event.persisted) {
                window.location.reload();
            }
        });
    </script>
</body>
</html>