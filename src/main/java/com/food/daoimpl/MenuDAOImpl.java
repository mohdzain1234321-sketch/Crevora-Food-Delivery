package com.food.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.food.dao.MenuDAO;
import com.food.model.Menu;
import com.food.utility.DBConnection;

public class MenuDAOImpl implements MenuDAO{

	@Override
	public void addMenu(Menu menu) {
		String q="INSERT INTO menu(restaurantID,itemName,description,price,isAvailable,imagePath) VALUES(?,?,?,?,?,?)";
		 try(Connection c=DBConnection.getConnection();
			PreparedStatement p=c.prepareStatement(q))
		 {
		 p.setInt(1,menu.getRestaurantID());
		 p.setString(2,menu.getItemName());
		 p.setString(3,menu.getDescription());
		 p.setBigDecimal(4,menu.getPrice());
		 p.setBoolean(5,menu.isAvailable());
		 p.setString(6,menu.getImagePath());
		 p.executeUpdate();
		 }catch(Exception e){
			 e.printStackTrace();		
		 }
	}

	@Override
	public Menu getMenu(int menuID)
	{
	    Menu menu = null;

        try {
            Connection con = DBConnection.getConnection();

            String SELECT_QUERY = "SELECT * FROM menu WHERE menuID=?";

            PreparedStatement pstmt = con.prepareStatement(SELECT_QUERY);

            pstmt.setInt(1,menuID);

            ResultSet res = pstmt.executeQuery();

            while (res.next()) {
                menu = getResultSet(res);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return menu;
    }

    public Menu getResultSet(ResultSet res) throws SQLException {

        Menu menu = null;

        int menuID = res.getInt("menuID");
        int restaurantID = res.getInt("restaurantID");
        String itemName = res.getString("itemName");
        String description = res.getString("description");
        java.math.BigDecimal price = res.getBigDecimal("price");
        boolean isAvailable = res.getBoolean("isAvailable");
        String imagePath = res.getString("imagePath");

		menu = new Menu(menuID, restaurantID, itemName, description, price, isAvailable, imagePath);

        return menu;
    }

    @Override
    public void updateMenu(Menu menu) {

        try {
            Connection con = DBConnection.getConnection();

            String UPDATE_QUERY = "UPDATE menu SET restaurantID=?, itemName=?, description=?, price=?, isAvailable=?, imagePath=? WHERE menuID=?";

            PreparedStatement pstmt = con.prepareStatement(UPDATE_QUERY);

            pstmt.setInt(1, menu.getRestaurantID());
            pstmt.setString(2, menu.getItemName());
            pstmt.setString(3, menu.getDescription());
            pstmt.setBigDecimal(4, menu.getPrice());
            pstmt.setBoolean(5, menu.isAvailable());
            pstmt.setString(6, menu.getImagePath());
            pstmt.setInt(7, menu.getMenuID());

            pstmt.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteMenu(int id) {

        try {
            Connection con = DBConnection.getConnection();

            String DELETE_QUERY = "DELETE FROM menu WHERE menuID=?";

            PreparedStatement pstmt = con.prepareStatement(DELETE_QUERY);

            pstmt.setInt(1, id);

            pstmt.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Menu> getAllMenu() {

        Menu menu = null;

        List<Menu> menus = new ArrayList<Menu>();

        try {
            Connection con = DBConnection.getConnection();

            String SELECTALL_QUERY = "SELECT * FROM menu";

            Statement stmt = con.createStatement();

            ResultSet res = stmt.executeQuery(SELECTALL_QUERY);

            while (res.next()) {

                menu = getResultSet(res);

                menus.add(menu);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return menus;
    }
    
    @Override
    public List<Menu> getMenusByRestaurant(int restaurantID) {
        List<Menu> menuList = new ArrayList<>();
        String sql = "SELECT * FROM menu WHERE restaurantID = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement pstmt = con.prepareStatement(sql)) {

            pstmt.setInt(1, restaurantID);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                Menu menu = new Menu(
                    rs.getInt("menuID"),
                    rs.getInt("restaurantID"),
                    rs.getString("itemName"),
                    rs.getString("description"),
                    rs.getBigDecimal("price"),
                    rs.getBoolean("isAvailable"),
                    rs.getString("imagePath")
                );
                menuList.add(menu);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } catch (ClassNotFoundException e1) {
			e1.printStackTrace();
		}
        return menuList;
    }

}
