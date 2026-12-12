package com.food.servlet;

import java.io.IOException;
import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.food.daoimpl.UserDAOImpl;
import com.food.model.User;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email = req.getParameter("email");
        String password = req.getParameter("password");

        UserDAOImpl userDAOImpl = new UserDAOImpl();
        User user = userDAOImpl.getUserByEmail(email);

        boolean isValidPassword = false;
        if (user != null && user.getPassword() != null && user.getPassword().startsWith("$2a$")) {
            isValidPassword = BCrypt.checkpw(password, user.getPassword());
        }

        if (isValidPassword) {
            userDAOImpl.updateLastLogin(user.getId());

            HttpSession session = req.getSession();
            session.setAttribute("user", user);
            String role = user.getRole() != null ? user.getRole().trim().toLowerCase() : "customer";
            if (role.contains("admin")) {
                resp.sendRedirect("admin-dashboard");
            } else if (role.contains("delivery") || role.contains("agent")) {
                resp.sendRedirect("delivery-orders");
            } else {
                resp.sendRedirect("home");
            }

           
        } else {
        	req.setAttribute("errorMsg", "Invalid email or password. Please try again.");
        	req.getRequestDispatcher("login.jsp").forward(req, resp);
        	return;
        }
    }
}