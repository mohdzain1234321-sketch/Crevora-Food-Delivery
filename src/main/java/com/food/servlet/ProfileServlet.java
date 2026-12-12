package com.food.servlet;

import java.io.IOException;
import java.util.List;

import com.food.daoimpl.OrderDAOImpl;
import com.food.daoimpl.UserDAOImpl;
import com.food.model.Order;
import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            resp.sendRedirect("login.jsp");
            return;
        }

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        List<Order> userOrders = orderDAO.getOrdersByUserId(user.getId());
        int totalOrders = (userOrders != null) ? userOrders.size() : 0;

        req.setAttribute("totalOrders", totalOrders);
        req.getRequestDispatcher("profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            resp.sendRedirect("login.jsp");
            return;
        }

        String name = req.getParameter("name").trim();
        String phone = req.getParameter("phone").trim();
        String address = req.getParameter("address").trim();

        user.setName(name);
        user.setPhone(phone);
        user.setAddress(address);

        UserDAOImpl userDAO = new UserDAOImpl();
        userDAO.updateUser(user);

        // Keep HttpSession synced with updated User object
        session.setAttribute("user", user);

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        List<Order> userOrders = orderDAO.getOrdersByUserId(user.getId());
        int totalOrders = (userOrders != null) ? userOrders.size() : 0;

        req.setAttribute("totalOrders", totalOrders);
        req.setAttribute("successMsg", "Profile details updated successfully!");
        req.getRequestDispatcher("profile.jsp").forward(req, resp);
    }
}