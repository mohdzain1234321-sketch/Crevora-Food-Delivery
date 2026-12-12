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

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email = req.getParameter("email").trim();
        String phone = req.getParameter("phone").trim();
        String newPassword = req.getParameter("newPassword");

        UserDAOImpl userDAO = new UserDAOImpl();
        User user = userDAO.getUserByEmail(email);

        if (user == null || user.getPhone() == null || !user.getPhone().trim().equals(phone)) {
            req.setAttribute("errorMsg", "Email and registered phone number do not match our records.");
            req.getRequestDispatcher("forgot_password.jsp").forward(req, resp);
            return;
        }

        String hashedPwd = BCrypt.hashpw(newPassword, BCrypt.gensalt());
        userDAO.updatePassword(email, hashedPwd);

        req.setAttribute("successMsg", "Password updated! You can now sign in with your new password.");
        req.getRequestDispatcher("forgot_password.jsp").forward(req, resp);
    }
}