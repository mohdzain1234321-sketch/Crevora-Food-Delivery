package com.food.daoimpl;

import java.util.ArrayList;
import java.util.List;

import com.food.dao.OrderItemDAO;
import com.food.model.OrderItem;
import com.food.utility.DBConnection;

import java.sql.Connection;
import java.sql.Statement;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class OrderItemDAOImpl implements OrderItemDAO {

	@Override
	public void addOrderItem(OrderItem orderItem) {
		try {
            Connection con = DBConnection.getConnection();

            String INSERT_QUERY = "INSERT INTO `orderItem`(orderID, menuID, quantity, itemTotal) VALUES(?,?,?,?)";

            PreparedStatement pstmt = con.prepareStatement(INSERT_QUERY);

            pstmt.setInt(1, orderItem.getOrderID());
            pstmt.setInt(2, orderItem.getMenuID());
            pstmt.setInt(3, orderItem.getQuantity());
            pstmt.setBigDecimal(4, orderItem.getItemTotal());

            pstmt.executeUpdate();

            System.out.println("Order item added successfully");

        } catch (Exception e) {
            e.printStackTrace();
        }
	}

	@Override
	public OrderItem getOrderItem(int orderItemID) {
		OrderItem orderItem = null;

        try {
            Connection con = DBConnection.getConnection();

            String SELECT_QUERY = "SELECT * FROM orderItem WHERE orderItemID=?";

            PreparedStatement pstmt = con.prepareStatement(SELECT_QUERY);

            pstmt.setInt(1, orderItemID);

            ResultSet res = pstmt.executeQuery();

            while (res.next()) {
                orderItem = getResultSet(res);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return orderItem;
    }

    public OrderItem getResultSet(ResultSet res) throws SQLException {

        OrderItem orderItem = null;

        int orderItemID = res.getInt("orderItemID");
        int orderID = res.getInt("orderID");
        int menuID = res.getInt("menuID");
        int quantity = res.getInt("quantity");
        java.math.BigDecimal itemTotal = res.getBigDecimal("itemTotal");

        orderItem = new OrderItem(orderItemID, orderID, menuID,
                quantity, itemTotal);

        return orderItem;
	}

	@Override
	public void updateOrderItem(OrderItem orderItem) {
		 try {
	            Connection con = DBConnection.getConnection();

	            String UPDATE_QUERY = "UPDATE orderItem SET orderID=?, menuID=?, quantity=?, itemTotal=? WHERE orderItemID=?";

	            PreparedStatement pstmt = con.prepareStatement(UPDATE_QUERY);

	            pstmt.setInt(1, orderItem.getOrderID());
	            pstmt.setInt(2, orderItem.getMenuID());
	            pstmt.setInt(3, orderItem.getQuantity());
	            pstmt.setBigDecimal(4, orderItem.getItemTotal());
	            pstmt.setInt(5, orderItem.getOrderItemID());

	            pstmt.executeUpdate();

	            System.out.println("Order item updated successfully");

	        } catch (Exception e) {
	            e.printStackTrace();
	        }
	}

	@Override
	public void deleteOrderItem(int orderItemID) {
		try {
            Connection con = DBConnection.getConnection();

            String DELETE_QUERY = "DELETE FROM orderItem WHERE orderItemID=?";

            PreparedStatement pstmt = con.prepareStatement(DELETE_QUERY);

            pstmt.setInt(1, orderItemID);

            pstmt.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
		
	}

	@Override
	public List<OrderItem> getAllOrderItem() {
		OrderItem orderItem = null;

        List<OrderItem> orderItems = new ArrayList<OrderItem>();

        try {
            Connection con = DBConnection.getConnection();

            String SELECTALL_QUERY = "SELECT * FROM orderItem";

            Statement stmt = con.createStatement();

            ResultSet res = stmt.executeQuery(SELECTALL_QUERY);

            while (res.next()) {

                orderItem = getResultSet(res);

                orderItems.add(orderItem);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return orderItems;
	}
	
	@Override
	public List<OrderItem> getOrderItemsByOrderId(int orderID) {
	    List<OrderItem> orderItems = new ArrayList<>();
	    try {
	        Connection con = DBConnection.getConnection();
	        String SELECT_BY_ORDER = "SELECT * FROM orderitem WHERE orderID = ?";
	        PreparedStatement pstmt = con.prepareStatement(SELECT_BY_ORDER);
	        pstmt.setInt(1, orderID);

	        ResultSet res = pstmt.executeQuery();
	        while (res.next()) {
	            orderItems.add(getResultSet(res));
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	    return orderItems;
	}

  }