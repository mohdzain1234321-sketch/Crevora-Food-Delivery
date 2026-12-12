package com.food.daoimpl;

import java.util.ArrayList;
import java.util.List;

import com.food.dao.OrderDAO;
import com.food.model.Order;
import com.food.utility.DBConnection;

import java.sql.Connection;
import java.sql.Statement;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;

public class OrderDAOImpl implements OrderDAO {

	
	@Override
	public int addOrder(Order order) {
	    int generatedOrderId = -1;
	    try {
	        Connection con = DBConnection.getConnection();
	        String INSERT_QUERY = "INSERT INTO `order`(id, restaurantID, orderDate, totalAmount, status, paymentMethod) VALUES(?,?,?,?,?,?)";

	        PreparedStatement pstmt = con.prepareStatement(INSERT_QUERY, Statement.RETURN_GENERATED_KEYS);
	        pstmt.setInt(1, order.getId());
	        pstmt.setInt(2, order.getRestaurantID());
	        pstmt.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
	        pstmt.setBigDecimal(4, order.getTotalAmount());
	        pstmt.setString(5, order.getStatus());
	        pstmt.setString(6, order.getPaymentMethod());

	        int affectedRows = pstmt.executeUpdate();
	        if (affectedRows > 0) {
	            ResultSet rs = pstmt.getGeneratedKeys();
	            if (rs.next()) {
	                generatedOrderId = rs.getInt(1);
	            }
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	    return generatedOrderId;
	}
	
    @Override
    public Order getOrder(int orderID) {

        Order order = null;

        try {
            Connection con = DBConnection.getConnection();

            String SELECT_QUERY = "SELECT * FROM `order` WHERE orderID=?";

            PreparedStatement pstmt = con.prepareStatement(SELECT_QUERY);

            pstmt.setInt(1, orderID);

            ResultSet res = pstmt.executeQuery();

            while (res.next()) {
                order = getResultSet(res);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return order;
    }

    public Order getResultSet(ResultSet res) throws SQLException {

        Order order = null;

        int orderID = res.getInt("orderID");
        int id = res.getInt("id");
        int restaurantID = res.getInt("restaurantID");
        Timestamp orderDate = res.getTimestamp("orderDate");
        java.math.BigDecimal totalAmount = res.getBigDecimal("totalAmount");
        String status = res.getString("status");
        String paymentMethod = res.getString("paymentMethod");

        order = new Order(orderID, id, restaurantID,
                orderDate, totalAmount, status, paymentMethod);

        return order;
    }

    @Override
    public void updateOrder(Order order) {

        try {
            Connection con = DBConnection.getConnection();

            String UPDATE_QUERY = "UPDATE `order` SET userID=?, restaurantID=?, orderDate=?, totalAmount=?, status=?, paymentMethod=? WHERE orderID=?";

            PreparedStatement pstmt = con.prepareStatement(UPDATE_QUERY);

            pstmt.setInt(1, order.getId());
            pstmt.setInt(2, order.getRestaurantID());
            pstmt.setTimestamp(3, order.getOrderDate());
            pstmt.setBigDecimal(4, order.getTotalAmount());
            pstmt.setString(5, order.getStatus());
            pstmt.setString(6, order.getPaymentMethod());
            pstmt.setInt(7, order.getOrderID());

            pstmt.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteOrder(int orderID) {

        try {
            Connection con = DBConnection.getConnection();

            String DELETE_QUERY = "DELETE FROM `order` WHERE orderID=?";

            PreparedStatement pstmt = con.prepareStatement(DELETE_QUERY);

            pstmt.setInt(1, orderID);

            pstmt.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Order> getAllOrder() {

        Order order = null;

        List<Order> orders = new ArrayList<Order>();

        try {
            Connection con = DBConnection.getConnection();

            String SELECTALL_QUERY = "SELECT * FROM `order`";

            Statement stmt = con.createStatement();

            ResultSet res = stmt.executeQuery(SELECTALL_QUERY);

            while (res.next()) {

                order = getResultSet(res);

                orders.add(order);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return orders;
    }
    
    
    @Override
    public List<Order> getOrdersByUserId(int userId) {
        List<Order> orders = new ArrayList<>();
        try {
            Connection con = DBConnection.getConnection();
            String SELECT_USER_ORDERS = "SELECT * FROM `order` WHERE id = ? ORDER BY orderDate DESC";
            PreparedStatement pstmt = con.prepareStatement(SELECT_USER_ORDERS);
            pstmt.setInt(1, userId);

            ResultSet res = pstmt.executeQuery();
            while (res.next()) {
                orders.add(getResultSet(res));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return orders;
    }
    
    @Override
    public void updateOrderStatus(int orderID, String status) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement pstmt = con.prepareStatement("UPDATE `order` SET status = ? WHERE orderID = ?")) {
            pstmt.setString(1, status);
            pstmt.setInt(2, orderID);
            pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}