package com.food.utility;

import java.math.BigDecimal;
import java.util.List;

import com.food.dao.MenuDAO;
import com.food.dao.OrderDAO;
import com.food.dao.OrderItemDAO;
import com.food.dao.RestaurantDAO;
import com.food.dao.UserDAO;
import com.food.daoimpl.MenuDAOImpl;
import com.food.daoimpl.OrderDAOImpl;
import com.food.daoimpl.OrderItemDAOImpl;
import com.food.daoimpl.RestaurantDAOImpl;
import com.food.daoimpl.UserDAOImpl;
import com.food.model.Menu;
import com.food.model.Order;
import com.food.model.OrderItem;
import com.food.model.Restaurant;
import com.food.model.User;

public class Launch {

	public static void main(String[] args)
	{
     // User user = new User("Arun","arun@gmail.com","3456","6364320980","Silkboard","customer");
     // UserDAO userDAO = new UserDAOImpl();
     // userDAO.addUser(user);
      //System.out.println("User Added Successfully");
      
        
        
     //User u = userDAO.getUser(2);
     //u.setEmail("john123@gmail.com");
     
//    userDAO.deleteUser(3);
//  System.out.println(u);

//      List<User> users = userDAO.getAllUser();
//
//      for (User user : users) {
//          System.out.println(user);
//      }
     
		//RestaurantDAO restaurantDAO = new RestaurantDAOImpl();

//		Restaurant restaurant = new Restaurant("Crevora Kitchen", "Indian", 30, "Bengaluru", new BigDecimal("4.5"),
//				true, "img/restaurant(1).png");
//
//		restaurantDAO.addRestaurant(restaurant);
//		
		
//		RestaurantDAO restaurantDAO = new RestaurantDAOImpl();
//
//		Restaurant restaurant = restaurantDAO.getRestaurantByID(1);
//
//		System.out.println(restaurant);
//		
//		
		
//		RestaurantDAO restaurantDAO = new RestaurantDAOImpl();
//
//		restaurantDAO.updateRestaurant(1, "SpiceGarden");
//		System.out.println("updated");
		
		
//		Restaurant restaurant = restaurantDAO.getRestaurantByID(2);
//
//		System.out.println(restaurant);
//
//		restaurant.setName("SpiceGarden");
//
//		restaurantDAO.updateRestaurant(restaurant);
//
//		System.out.println(restaurant);
		
//		restaurantDAO.deleteRestaurant(3);
//
//		System.out.println("Deleted");
		
//		RestaurantDAO restaurantDAO = new RestaurantDAOImpl();
//
//		List<Restaurant> restaurants = restaurantDAO.getAllRestaurant();
//
//		for (Restaurant restaurant : restaurants) {
//		    System.out.println(restaurant);
		
		
//		MenuDAO menudao = new MenuDAOImpl();
//		Menu menu = new Menu( 1, "Chicken Biryani","Spicy chicken biryani",new BigDecimal("250.00"),true,"img/menu(1).png");
//
//			menudao.addMenu(menu);
//		}
//	
//	    Menu menu = menuDAO.getMenu(1);
//	    System.out.println(menu);
	    
//		MenuDAO menuDAO = new MenuDAOImpl();
//		Menu menu = menuDAO.getMenu(1);
//		menu.setRestaurantID(2);
//		menuDAO.updateMenu(menu);
		
//		List<Menu> menus = menuDAO.getAllMenu();
//
//		for (Menu menu : menus) {
//		    System.out.println(menu);
//		}
		
//		Order order = new Order();

//		order.setId(1);
//		order.setRestaurantID(1);
//		order.setTotalAmount(new BigDecimal("500.00"));
//		order.setStatus("PLACED");
//		order.setPaymentMethod("UPI");
//
//		OrderDAO orderDAO = new OrderDAOImpl();
//
//		orderDAO.addOrder(order);
		
//		List<Order> orders = orderDAO.getAllOrder();
//
//		for (Order order : orders) {
//		    System.out.println(order);
//		}
		
		OrderItemDAO orderItemDAO = new OrderItemDAOImpl();
	

//		orderItem.setOrderID(1);
//		orderItem.setMenuID(1);
//		orderItem.setQuantity(2);
//		orderItem.setItemTotal(new BigDecimal("500.00"));
//
//		orderItemDAO.addOrderItem(orderItem);
//		
		
		List<OrderItem> orderItems = orderItemDAO.getAllOrderItem();

		for (OrderItem orderItem : orderItems) {
		    System.out.println(orderItem);
		}
	}
}
	
	
	


