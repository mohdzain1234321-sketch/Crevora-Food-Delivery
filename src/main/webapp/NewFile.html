package com.food.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Timestamp;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.food.daoimpl.OrderDAOImpl;
import com.food.daoimpl.OrderItemDAOImpl;
import com.food.model.Cart;
import com.food.model.CartItem;
import com.food.model.Order;
import com.food.model.OrderItem;
import com.food.model.User;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        Cart cart = (Cart) session.getAttribute("cart");

        if (user == null) {
            resp.sendRedirect("login.html");
            return;
        }

        if (cart == null || cart.getItems() == null || cart.getItems().isEmpty()) {
            resp.sendRedirect("cart.jsp");
            return;
        }

        String paymentMethod = req.getParameter("paymentMethod");
        if (paymentMethod == null || paymentMethod.trim().isEmpty()) {
            paymentMethod = "Cash on Delivery";
        }

        // Extract restaurantID from the first item in the cart
        int restaurantID = cart.getItems().values().iterator().next().getRestaurantId();

        // Calculate total amount (subtotal + 40 delivery fee)
        double grandTotalDouble = cart.getTotalPrice() + 40.00;
        BigDecimal totalAmount = BigDecimal.valueOf(grandTotalDouble);

        // 1. Create and save the main Order
        Order order = new Order();
        order.setId(user.getId());
        order.setRestaurantID(restaurantID);
        order.setOrderDate(new Timestamp(System.currentTimeMillis()));
        order.setTotalAmount(totalAmount);
        order.setStatus("Confirmed");
        order.setPaymentMethod(paymentMethod);

        OrderDAOImpl orderDAO = new OrderDAOImpl();
        int generatedOrderId = orderDAO.addOrder(order);

        if (generatedOrderId > 0) {
            // 2. Save each CartItem into the orderitem table
            OrderItemDAOImpl orderItemDAO = new OrderItemDAOImpl();
            for (CartItem item : cart.getItems().values()) {
                BigDecimal itemTotal = BigDecimal.valueOf(item.getPrice() * item.getQuantity());
                OrderItem orderItem = new OrderItem(
                    0,
                    generatedOrderId,
                    item.getMenuId(),
                    item.getQuantity(),
                    itemTotal
                );
                orderItemDAO.addOrderItem(orderItem);
            }

            // 3. Clear the cart and store order details for the receipt page
            session.removeAttribute("cart");
            session.setAttribute("lastOrderId", generatedOrderId);
            session.setAttribute("lastOrderTotal", grandTotalDouble);
            session.setAttribute("lastPaymentMethod", paymentMethod);

            resp.sendRedirect("order_confirmation.jsp");
        } else {
            resp.sendRedirect("checkout.jsp?error=failed");
        }
    }
}