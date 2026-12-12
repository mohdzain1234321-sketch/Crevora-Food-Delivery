package com.food.servlet;

import java.io.IOException;
import java.util.ArrayList;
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

@WebServlet("/delivery-orders")
public class DeliveryOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        User agent = (User) session.getAttribute("user");

        if (agent == null || agent.getRole() == null ||
                (!agent.getRole().toLowerCase().contains("delivery") && !agent.getRole().toLowerCase().contains("agent"))) {
            resp.sendRedirect("login.jsp");
            return;
        }

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        List<Order> allOrders = orderDAO.getAllOrder();
        Collections.reverse(allOrders);

        // Show ALL active & completed orders (Confirmed, Preparing, Ready for Pickup, Out for Delivery, Delivered)
        List<Order> deliveryQueue = new ArrayList<>();
        for (Order o : allOrders) {
            String st = o.getStatus() != null ? o.getStatus() : "";
            if (!"Cancelled".equalsIgnoreCase(st)) {
                deliveryQueue.add(o);
            }
        }

        RestaurantDAOImpl restDAO = new RestaurantDAOImpl();
        Map<Integer, Restaurant> restaurantMap = new HashMap<>();
        for (Restaurant r : restDAO.getAllRestaurant()) {
            restaurantMap.put(r.getRestaurantID(), r);
        }

        UserDAOImpl userDAO = new UserDAOImpl();
        Map<Integer, User> customerMap = new HashMap<>();
        for (Order o : deliveryQueue) {
            if (!customerMap.containsKey(o.getId())) {
                User customer = userDAO.getUser(o.getId());
                if (customer != null) {
                    customerMap.put(o.getId(), customer);
                }
            }
        }

        req.setAttribute("deliveryQueue", deliveryQueue);
        req.setAttribute("restaurantMap", restaurantMap);
        req.setAttribute("customerMap", customerMap);
        req.getRequestDispatcher("delivery_orders.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        User agent = (User) session.getAttribute("user");

        if (agent == null || agent.getRole() == null ||
                (!agent.getRole().toLowerCase().contains("delivery") && !agent.getRole().toLowerCase().contains("agent"))) {
            resp.sendRedirect("login.jsp");
            return;
        }

        int orderId = Integer.parseInt(req.getParameter("orderId"));
        String nextStatus = req.getParameter("status");

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        orderDAO.updateOrderStatus(orderId, nextStatus);

        resp.sendRedirect("delivery-orders?updated=" + orderId);
    }
}