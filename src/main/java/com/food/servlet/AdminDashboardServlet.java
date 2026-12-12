package com.food.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.food.daoimpl.MenuDAOImpl;
import com.food.daoimpl.OrderDAOImpl;
import com.food.daoimpl.RestaurantDAOImpl;
import com.food.daoimpl.UserDAOImpl;
import com.food.model.Order;
import com.food.model.Restaurant;
import com.food.model.User;

@WebServlet("/admin-dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        User admin = (User) session.getAttribute("user");

        if (admin == null || admin.getRole() == null || !admin.getRole().toLowerCase().contains("admin")) {
            resp.sendRedirect("login.jsp");
            return;
        }

        RestaurantDAOImpl restDAO = new RestaurantDAOImpl();
        MenuDAOImpl menuDAO = new MenuDAOImpl();
        OrderDAOImpl orderDAO = new OrderDAOImpl();
        UserDAOImpl userDAO = new UserDAOImpl();

        List<Restaurant> restaurants = restDAO.getAllRestaurant();
        List<Order> orders = orderDAO.getAllOrder();
        List<User> allUsers = userDAO.getAllUser();

        Map<Integer, Integer> menuCounts = new HashMap<>();
        int activeRestaurants = 0;
        for (Restaurant r : restaurants) {
            if (r.isActive()) activeRestaurants++;
            menuCounts.put(r.getRestaurantID(), menuDAO.getMenusByRestaurant(r.getRestaurantID()).size());
        }

        double totalRevenue = 0.0;
        // Group real orders chronologically by date (yyyy-MM-dd)
        Map<String, Double> dailyRevenueMap = new TreeMap<>();
        Map<String, Integer> dailyCountMap = new TreeMap<>();
        SimpleDateFormat keyFmt = new SimpleDateFormat("yyyy-MM-dd");

        for (Order o : orders) {
            double amt = (o.getTotalAmount() != null) ? o.getTotalAmount().doubleValue() : 0.0;
            totalRevenue += amt;

            String dayKey = (o.getOrderDate() != null) ? keyFmt.format(o.getOrderDate()) : "Order #" + o.getOrderID();
            dailyRevenueMap.put(dayKey, dailyRevenueMap.getOrDefault(dayKey, 0.0) + amt);
            dailyCountMap.put(dayKey, dailyCountMap.getOrDefault(dayKey, 0) + 1);
        }

        // Format labels (e.g., "12 Dec") for the chart
        SimpleDateFormat displayFmt = new SimpleDateFormat("dd MMM");
        List<String> chartLabels = new ArrayList<>();
        List<Double> chartRevenues = new ArrayList<>();
        List<Integer> chartCounts = new ArrayList<>();

        for (Map.Entry<String, Double> entry : dailyRevenueMap.entrySet()) {
            String rawKey = entry.getKey();
            try {
                chartLabels.add(displayFmt.format(keyFmt.parse(rawKey)));
            } catch (Exception e) {
                chartLabels.add(rawKey);
            }
            chartRevenues.add(entry.getValue());
            chartCounts.add(dailyCountMap.get(rawKey));
        }

        int activeRiders = 0;
        for (User u : allUsers) {
            if (u.getRole() != null && (u.getRole().toLowerCase().contains("delivery") || u.getRole().toLowerCase().contains("agent"))) {
                activeRiders++;
            }
        }

        req.setAttribute("restaurants", restaurants);
        req.setAttribute("menuCounts", menuCounts);
        req.setAttribute("activeRestaurants", activeRestaurants);
        req.setAttribute("totalOrders", orders.size());
        req.setAttribute("totalRevenue", totalRevenue);
        req.setAttribute("activeRiders", activeRiders);
        req.setAttribute("allUsers", allUsers);

        req.setAttribute("chartLabels", chartLabels);
        req.setAttribute("chartRevenues", chartRevenues);
        req.setAttribute("chartCounts", chartCounts);

        req.getRequestDispatcher("admin_dashboard.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        User admin = (User) session.getAttribute("user");
        if (admin == null || admin.getRole() == null || !admin.getRole().toLowerCase().contains("admin")) {
            resp.sendRedirect("login.jsp");
            return;
        }

        String action = req.getParameter("action");
        RestaurantDAOImpl restDAO = new RestaurantDAOImpl();

        if ("add".equalsIgnoreCase(action)) {
            Restaurant r = new Restaurant();
            r.setName(req.getParameter("name"));
            r.setCuisineType(req.getParameter("cuisineType"));
            r.setDeliveryTime(Integer.parseInt(req.getParameter("deliveryTime")));
            r.setAddress(req.getParameter("address"));
            r.setRating(new BigDecimal(req.getParameter("rating")));
            r.setActive(true);
            r.setImagePath(req.getParameter("imagePath"));
            restDAO.addRestaurant(r);
        } else if ("edit".equalsIgnoreCase(action)) {
            int id = Integer.parseInt(req.getParameter("restaurantId"));
            Restaurant r = restDAO.getRestaurantByID(id);
            if (r != null) {
                r.setName(req.getParameter("name"));
                r.setCuisineType(req.getParameter("cuisineType"));
                r.setDeliveryTime(Integer.parseInt(req.getParameter("deliveryTime")));
                r.setAddress(req.getParameter("address"));
                r.setRating(new BigDecimal(req.getParameter("rating")));
                r.setImagePath(req.getParameter("imagePath"));
                restDAO.updateRestaurant(r);
            }
        } else if ("toggle".equalsIgnoreCase(action)) {
            int id = Integer.parseInt(req.getParameter("restaurantId"));
            Restaurant r = restDAO.getRestaurantByID(id);
            if (r != null) {
                r.setActive(!r.isActive());
                restDAO.updateRestaurant(r);
            }
        } else if ("delete".equalsIgnoreCase(action)) {
            int id = Integer.parseInt(req.getParameter("restaurantId"));
            restDAO.deleteRestaurant(id);
        }

        resp.sendRedirect("admin-dashboard");
    }
}