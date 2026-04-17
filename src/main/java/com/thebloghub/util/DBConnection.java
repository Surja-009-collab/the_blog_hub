package com.thebloghub.util;



import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
	public static Connection getConnection() {
	    Connection con = null;
	    try {
	        Class.forName("com.mysql.cj.jdbc.Driver");
	        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/the_bloghub", "root", "");
	        System.out.println(" Connection Success!"); 
	    } catch (Exception e) {
	        
	        System.out.println("Connection Failed! Wajah: " + e.getMessage());
	        e.printStackTrace(); 
	    }
	    return con;
	}
}
