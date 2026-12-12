package com.food.servlet;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.food.daoimpl.MenuDAOImpl;
import com.food.daoimpl.OrderDAOImpl;
import com.food.daoimpl.OrderItemDAOImpl;
import com.food.daoimpl.RestaurantDAOImpl;
import com.food.model.Menu;
import com.food.model.Order;
import com.food.model.OrderItem;
import com.food.model.Restaurant;
import com.food.model.User;

@WebServlet("/orders")
public class OrderHistoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect("login.html");
            return;
        }

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        OrderItemDAOImpl orderItemDAO = new OrderItemDAOImpl();
        RestaurantDAOImpl restaurantDAO = new RestaurantDAOImpl();
        MenuDAOImpl menuDAO = new MenuDAOImpl();

        // 1. Get all orders placed by this user
        List<Order> userOrders = orderDAO.getOrdersByUserId(user.getId());

        // 2. Fetch order items for each order
        Map<Integer, List<OrderItem>> orderItemsMap = new HashMap<>();
        for (Order order : userOrders) {
            orderItemsMap.put(order.getOrderID(), orderItemDAO.getOrderItemsByOrderId(order.getOrderID()));
        }

        // 3. Build lookup maps for restaurant names and menu item names
        Map<Integer, String> restaurantNames = new HashMap<>();
        for (Restaurant r : restaurantDAO.getAllRestaurant()) {
            restaurantNames.put(r.getRestaurantID(), r.getName());
        }

        Map<Integer, String> menuNames = new HashMap<>();
        for (Menu m : menuDAO.getAllMenu()) {
            menuNames.put(m.getMenuID(), m.getItemName());
        }

        req.setAttribute("userOrders", userOrders);
        req.setAttribute("orderItemsMap", orderItemsMap);
        req.setAttribute("restaurantNames", restaurantNames);
        req.setAttribute("menuNames", menuNames);

        req.getRequestDispatcher("orders.jsp").forward(req, resp);
    }
}