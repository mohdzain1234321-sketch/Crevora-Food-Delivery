package com.food.dao;

import java.util.List;

import com.food.model.OrderItem;

public interface OrderItemDAO 
{
	void addOrderItem(OrderItem orderItem);
	OrderItem getOrderItem(int orderItemID);
	void updateOrderItem(OrderItem orderItem);
	void deleteOrderItem(int orderItemID);
	List<OrderItem> getAllOrderItem();
	List<OrderItem> getOrderItemsByOrderId(int orderID);
}