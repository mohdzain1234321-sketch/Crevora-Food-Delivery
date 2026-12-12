package com.food.servlet;

import java.io.IOException;

import org.mindrot.jbcrypt.BCrypt;

import com.food.daoimpl.UserDAOImpl;
import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String name = req.getParameter("username");
        String phone = req.getParameter("phone");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String address = req.getParameter("address");
        String role = req.getParameter("role");

        String hashpwd = BCrypt.hashpw(password, BCrypt.gensalt());

        User user = new User(name, email, hashpwd, phone, address, role);

        UserDAOImpl userDAOImpl = new UserDAOImpl();
        userDAOImpl.addUser(user);

        // Fetch the saved user (with generated ID) and log them into session
        User savedUser = userDAOImpl.getUserByEmail(email);
        HttpSession session = req.getSession();
        session.setAttribute("user", savedUser != null ? savedUser : user);

        // Redirect directly based on selected role
        String normalizedRole = (role != null) ? role.trim().toLowerCase() : "customer";
        if (normalizedRole.contains("admin")) {
            resp.sendRedirect(req.getContextPath() + "/admin-dashboard");
        } else if (normalizedRole.contains("delivery") || normalizedRole.contains("agent")) {
            resp.sendRedirect(req.getContextPath() + "/delivery-orders");
        } else {
            resp.sendRedirect(req.getContextPath() + "/home");
        }
    }
}