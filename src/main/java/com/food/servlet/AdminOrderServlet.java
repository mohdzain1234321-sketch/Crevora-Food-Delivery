package com.food.servlet;

import java.io.IOException;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.food.daoimpl.OrderDAOImpl;
import com.food.daoimpl.RestaurantDAOImpl;
import com.food.daoimpl.UserDAOImpl;
import com.food.model.Order;
import com.food.model.Restaurant;
import com.food.model.User;

@WebServlet("/admin-orders")
public class AdminOrderServlet extends HttpServlet {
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

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        List<Order> allOrders = orderDAO.getAllOrder();
        Collections.reverse(allOrders);

        RestaurantDAOImpl restDAO = new RestaurantDAOImpl();
        Map<Integer, String> restaurantNames = new HashMap<>();
        for (Restaurant r : restDAO.getAllRestaurant()) {
            restaurantNames.put(r.getRestaurantID(), r.getName());
        }

        UserDAOImpl userDAO = new UserDAOImpl();
        Map<Integer, User> customerMap = new HashMap<>();
        for (Order o : allOrders) {
            if (!customerMap.containsKey(o.getId())) {
                User customer = userDAO.getUser(o.getId());
                if (customer != null) customerMap.put(o.getId(), customer);
            }
        }

        req.setAttribute("orders", allOrders);
        req.setAttribute("restaurantNames", restaurantNames);
        req.setAttribute("customerMap", customerMap);
        req.getRequestDispatcher("admin_orders.jsp").forward(req, resp);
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

        int orderId = Integer.parseInt(req.getParameter("orderId"));
        String newStatus = req.getParameter("status");

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        orderDAO.updateOrderStatus(orderId, newStatus);

        resp.sendRedirect("admin-orders");
    }
}