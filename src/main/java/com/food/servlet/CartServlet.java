package com.food.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.food.dao.MenuDAO;
import com.food.daoimpl.MenuDAOImpl;
import com.food.model.Cart;
import com.food.model.CartItem;
import com.food.model.Menu;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        String action = req.getParameter("action");

        if ("add".equals(action)) {
            int newRestaurantId = Integer.parseInt(req.getParameter("restaurantId"));
            Integer currentRestaurantId = (Integer) session.getAttribute("restaurantId");

            if (cart == null || currentRestaurantId == null || currentRestaurantId != newRestaurantId) {
                cart = new Cart();
                session.setAttribute("cart", cart);
                session.setAttribute("restaurantId", newRestaurantId);
            }
            addItemToCart(req, cart);

        } else if ("update".equals(action) && cart != null) {
            updateItemInCart(req, cart);

        } else if ("delete".equals(action) && cart != null) {
            deleteItemInCart(req, cart);
        }

        // Redirect back to menu if requested, otherwise go to cart.jsp
        String redirectTo = req.getParameter("redirectTo");
        if (redirectTo != null && !redirectTo.isEmpty()) {
            resp.sendRedirect(redirectTo);
        } else {
            resp.sendRedirect("cart.jsp");
        }
    }

    private void addItemToCart(HttpServletRequest req, Cart cart) {
        int menuId = Integer.parseInt(req.getParameter("menuId"));
        int restaurantId = Integer.parseInt(req.getParameter("restaurantId"));
        int quantity = Integer.parseInt(req.getParameter("quantity"));

        MenuDAO menuDAO = new MenuDAOImpl();
        Menu menu = menuDAO.getMenu(menuId);

        if (menu != null) {
            CartItem item = new CartItem(
                menuId,
                restaurantId,
                menu.getItemName(),
                menu.getPrice().doubleValue(),
                quantity
            );
            cart.addItem(item);
        }
    }

    private void updateItemInCart(HttpServletRequest req, Cart cart) {
        int menuId = Integer.parseInt(req.getParameter("menuId"));
        int quantity = Integer.parseInt(req.getParameter("quantity"));
        cart.updateItem(menuId, quantity);
    }

    private void deleteItemInCart(HttpServletRequest req, Cart cart) {
        int menuId = Integer.parseInt(req.getParameter("menuId"));
        cart.removeItem(menuId);
    }
}