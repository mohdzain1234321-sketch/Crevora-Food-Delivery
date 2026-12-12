package com.food.dao;

import java.util.List;

import com.food.model.Order;

public interface OrderDAO
{
    int addOrder(Order order);
    Order getOrder(int orderID);
    void updateOrder(Order order);
    void deleteOrder(int orderID);
    List<Order> getAllOrder();
    List<Order> getOrdersByUserId(int userId);
    void updateOrderStatus(int orderID, String status);
    
}