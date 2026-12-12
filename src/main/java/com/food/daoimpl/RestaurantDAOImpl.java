package com.food.daoimpl;
import java.util.ArrayList;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

import com.food.dao.RestaurantDAO;
import com.food.model.Restaurant;
import com.food.model.User;
import com.food.utility.DBConnection;

public class RestaurantDAOImpl implements RestaurantDAO
{

	@Override
	public void addRestaurant(Restaurant restaurant) {
		try {
			Connection con = DBConnection.getConnection();
			String INSERT_QUERY="INSERT INTO Restaurant (name, cuisineType, deliveryTime, address, rating, isActive, imagePath) VALUES (?, ?, ?, ?, ?, ?, ?)";
		    PreparedStatement pstmt= con.prepareStatement(INSERT_QUERY);
		    pstmt.setString(1, restaurant.getName());
		    pstmt.setString(2, restaurant.getCuisineType());
		    pstmt.setInt(3, restaurant.getDeliveryTime());
		    pstmt.setString(4, restaurant.getAddress());
		    pstmt.setBigDecimal(5, restaurant.getRating());
		    pstmt.setBoolean(6, restaurant.isActive());
		    pstmt.setString(7, restaurant.getImagePath());
		   
		    pstmt.executeUpdate();
		
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	@Override
	public Restaurant getRestaurantByID(int restaurantID) {
		Restaurant restaurant=null;
		 try {
			Connection con= DBConnection.getConnection();
			String SELECT_QUERY="SELECT * from Restaurant where restaurantId=?";
			PreparedStatement pstmt= con.prepareStatement(SELECT_QUERY);
		    pstmt.setInt(1,restaurantID);
		    ResultSet res = pstmt.executeQuery();
		    while(res.next())
		    {
		    restaurant = getResultSet(res);
		    }
			
			
		 } catch (Exception e) {
			e.printStackTrace();
		 }
		return restaurant;
	}
	

	public Restaurant getResultSet(ResultSet res) throws SQLException
	{
		User user=null;
		
		int restaurantID = res.getInt("restaurantID");
		String name = res.getString("name");
		String cuisineType = res.getString("cuisineType");
		int deliveryTime = res.getInt("deliveryTime");
		String address = res.getString("address");
		BigDecimal rating = res.getBigDecimal("rating");
		boolean isActive = res.getBoolean("isActive");
		String imagePath = res.getString("imagePath");
		Restaurant restaurant = new Restaurant( restaurantID, name, cuisineType, deliveryTime, address, rating, isActive, imagePath );
		
		return restaurant;
	}


	@Override
	public void updateRestaurant(Restaurant restaurant) {

	    String UPDATE_QUERY = "UPDATE restaurant SET name = ?, cuisineType = ?, deliveryTime = ?, address = ?, rating = ?, isActive = ?, imagePath = ? WHERE restaurantID = ?";

	    try (Connection con = DBConnection.getConnection();
	         PreparedStatement pstmt = con.prepareStatement(UPDATE_QUERY)) {

	        pstmt.setString(1, restaurant.getName());
	        pstmt.setString(2, restaurant.getCuisineType());
	        pstmt.setInt(3, restaurant.getDeliveryTime());
	        pstmt.setString(4, restaurant.getAddress());
	        pstmt.setBigDecimal(5, restaurant.getRating());
	        pstmt.setBoolean(6, restaurant.isActive());
	        pstmt.setString(7, restaurant.getImagePath());
	        pstmt.setInt(8, restaurant.getRestaurantID());

	        int rows = pstmt.executeUpdate();
	    } catch (Exception e) {
			e.printStackTrace();
		 }

	}

	@Override
	public void deleteRestaurant(int restaurantID)
	{
		try {
			Connection con= DBConnection.getConnection();
			String DELETE_QUERY="DELETE FROM restaurant WHERE restaurantID=?";
			PreparedStatement pstmt= con.prepareStatement(DELETE_QUERY);
		    pstmt.setInt(1,restaurantID);
		    pstmt.executeUpdate();
		 }
	        catch (Exception e) {
				e.printStackTrace();
			 }
	}

	@Override
	public List<Restaurant> getAllRestaurant() {
		 List<Restaurant> restaurants = new ArrayList<Restaurant>();

		    String SELECT_QUERY = "SELECT * FROM restaurant";

		    try (Connection con = DBConnection.getConnection();
		         PreparedStatement pstmt = con.prepareStatement(SELECT_QUERY);
		         ResultSet resultSet = pstmt.executeQuery()) {

		        while (resultSet.next()) {
		        	 Restaurant restaurant = getResultSet(resultSet);
		        	 restaurants.add(restaurant);
			    }
				
				
			 } catch (Exception e) {
				e.printStackTrace();
			 }
			return restaurants;
		        }
		        	
		     
	}
  

