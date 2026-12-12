package com.food.utility;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
public class DBConnection 
{
	private static final String URL = "jdbc:mysql://localhost:3306/crevora_db";
	private static final String USERNAME = "root";
	private static final String PASSWORD = "YOUR_MYSQL_PASSWORD";
	static Connection con;
   public static Connection getConnection() throws ClassNotFoundException , SQLException
   {
	
		Class.forName("com.mysql.cj.jdbc.Driver");
		con = DriverManager.getConnection(URL, USERNAME, PASSWORD);
		return con;
	   
   }
}
