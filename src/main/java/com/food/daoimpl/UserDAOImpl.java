package com.food.daoimpl;

import java.util.ArrayList;
import java.util.List;

import com.food.dao.UserDAO;
import com.food.model.User;
import com.food.utility.DBConnection;

import java.sql.Connection;
import java.sql.Statement;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;

public class UserDAOImpl implements UserDAO {

	@Override
	public int addUser(User user) {
		int i = 0;
		try {
			Connection con = DBConnection.getConnection();
			String INSERT_QUERY = "INSERT INTO user(name, email, password, phone, address, role, createdDate, lastLoginDate) values(?,?,?,?,?,?,?,?)";
			PreparedStatement pstmt = con.prepareStatement(INSERT_QUERY);
			pstmt.setString(1, user.getName());
			pstmt.setString(2, user.getEmail());
			pstmt.setString(3, user.getPassword());
			pstmt.setString(4, user.getPhone());
			pstmt.setString(5, user.getAddress());
			pstmt.setString(6, user.getRole());
			pstmt.setTimestamp(7, new Timestamp(System.currentTimeMillis()));
			pstmt.setTimestamp(8, new Timestamp(System.currentTimeMillis()));

			i = pstmt.executeUpdate();

		} catch (Exception e) {
			e.printStackTrace();
		}
		return i;
	}

	@Override
	public User getUser(int id) {
		User user = null;
		try {
			Connection con = DBConnection.getConnection();
			String SELECT_QUERY = "SELECT * from user where id=?";
			PreparedStatement pstmt = con.prepareStatement(SELECT_QUERY);
			pstmt.setInt(1, id);
			ResultSet res = pstmt.executeQuery();
			while (res.next()) {
				user = getResultSet(res);
			}

		} catch (Exception e) {
			e.printStackTrace();
		}
		return user;
	}

	@Override
	public User getUserByEmail(String email) {
		User user = null;
		try {
			Connection con = DBConnection.getConnection();
			String SELECT_QUERY = "SELECT * from user where email=?";
			PreparedStatement pstmt = con.prepareStatement(SELECT_QUERY);
			pstmt.setString(1, email);
			ResultSet res = pstmt.executeQuery();
			while (res.next()) {
				user = getResultSet(res);
			}

		} catch (Exception e) {
			e.printStackTrace();
		}
		return user;
	}

	public User getResultSet(ResultSet res) throws SQLException {
		User user = null;

		int id = res.getInt("id");
		String name = res.getString("name");
		String email = res.getString("email");
		String password = res.getString("password");
		String phone = res.getString("phone");
		String address = res.getString("address");
		String role = res.getString("role");
		Timestamp createdDate = res.getTimestamp("createdDate");
		Timestamp lastLoginDate = res.getTimestamp("lastLoginDate");
		user = new User(id, name, email, password, phone, address, role, createdDate, lastLoginDate);

		return user;
	}

	@Override
	public void updateUser(User user) {
		try {
			Connection con = DBConnection.getConnection();
			String UPDATE_QUERY = "UPDATE user SET name=?, email=?, password=?, phone=?, address=?, role=?, lastLoginDate=? "
					+ "WHERE id = ?";
			PreparedStatement pstmt = con.prepareStatement(UPDATE_QUERY);
			pstmt.setString(1, user.getName());
			pstmt.setString(2, user.getEmail());
			pstmt.setString(3, user.getPassword());
			pstmt.setString(4, user.getPhone());
			pstmt.setString(5, user.getAddress());
			pstmt.setString(6, user.getRole());
			pstmt.setTimestamp(7, new Timestamp(System.currentTimeMillis()));
			pstmt.setInt(8, user.getId());

			pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	@Override
	public void updateLastLogin(int userId) {
		try {
			Connection con = DBConnection.getConnection();
			String UPDATE_QUERY = "UPDATE user SET lastLoginDate=? WHERE id=?";
			PreparedStatement pstmt = con.prepareStatement(UPDATE_QUERY);
			pstmt.setTimestamp(1, new Timestamp(System.currentTimeMillis()));
			pstmt.setInt(2, userId);

			pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	@Override
	public void deleteUser(int id) {
		try {
			Connection con = DBConnection.getConnection();
			String DELETE_QUERY = "DELETE FROM user WHERE id=?";
			PreparedStatement pstmt = con.prepareStatement(DELETE_QUERY);
			pstmt.setInt(1, id);
			pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	@Override
	public List<User> getAllUser() {
		User user = null;
		List<User> users = new ArrayList<User>();
		try {
			Connection con = DBConnection.getConnection();
			String SELECTALL_QUERY = "SELECT * from user";
			Statement stmt = con.createStatement();

			ResultSet res = stmt.executeQuery(SELECTALL_QUERY);
			while (res.next()) {
				user = getResultSet(res);
				users.add(user);
			}

		} catch (Exception e) {
			e.printStackTrace();
		}

		return users;
	}
	
	
	@Override
	public boolean updatePassword(String email, String hashedPassword) {
	    boolean updated = false;
	    try {
	        Connection con = DBConnection.getConnection();
	        String UPDATE_PWD = "UPDATE user SET password = ? WHERE email = ?";
	        PreparedStatement pstmt = con.prepareStatement(UPDATE_PWD);
	        pstmt.setString(1, hashedPassword);
	        pstmt.setString(2, email);
	        updated = pstmt.executeUpdate() > 0;
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	    return updated;
	}

}