package com.food.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.food.daoimpl.MenuDAOImpl;
import com.food.daoimpl.RestaurantDAOImpl;
import com.food.model.Menu;
import com.food.model.Restaurant;
import com.food.model.User;

@WebServlet("/admin-menu")
public class AdminMenuServlet extends HttpServlet {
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

        int restaurantId = Integer.parseInt(req.getParameter("restaurantId"));
        RestaurantDAOImpl restDAO = new RestaurantDAOImpl();
        MenuDAOImpl menuDAO = new MenuDAOImpl();

        Restaurant restaurant = restDAO.getRestaurantByID(restaurantId);
        List<Menu> menus = menuDAO.getMenusByRestaurant(restaurantId);

        req.setAttribute("restaurant", restaurant);
        req.setAttribute("menus", menus);
        req.getRequestDispatcher("admin_menu.jsp").forward(req, resp);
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
        int restaurantId = Integer.parseInt(req.getParameter("restaurantId"));
        MenuDAOImpl menuDAO = new MenuDAOImpl();

        if ("add".equalsIgnoreCase(action)) {
            Menu m = new Menu();
            m.setRestaurantID(restaurantId);
            m.setItemName(req.getParameter("itemName"));
            m.setDescription(req.getParameter("description"));
            m.setPrice(new BigDecimal(req.getParameter("price")));
            m.setAvailable(true);
            m.setImagePath(req.getParameter("imagePath"));
            menuDAO.addMenu(m);
        } else if ("edit".equalsIgnoreCase(action)) {
            int menuId = Integer.parseInt(req.getParameter("menuId"));
            Menu m = menuDAO.getMenu(menuId);
            if (m != null) {
                m.setItemName(req.getParameter("itemName"));
                m.setDescription(req.getParameter("description"));
                m.setPrice(new BigDecimal(req.getParameter("price")));
                m.setImagePath(req.getParameter("imagePath"));
                menuDAO.updateMenu(m);
            }
        } else if ("toggle".equalsIgnoreCase(action)) {
            int menuId = Integer.parseInt(req.getParameter("menuId"));
            Menu m = menuDAO.getMenu(menuId);
            if (m != null) {
                m.setAvailable(!m.isAvailable());
                menuDAO.updateMenu(m);
            }
        } else if ("delete".equalsIgnoreCase(action)) {
            int menuId = Integer.parseInt(req.getParameter("menuId"));
            menuDAO.deleteMenu(menuId);
        }

        resp.sendRedirect("admin-menu?restaurantId=" + restaurantId);
    }
}