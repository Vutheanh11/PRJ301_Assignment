/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package anhvt.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 *
 * @author anhvt
 */
//phải có thư viện jdbcdriver
public class DBHelper {
    public static Connection makeConnection()
    throws ClassNotFoundException, SQLException {
        //1. Muốn đọc phải load driver (Load Driver)
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        //2. Tạo connect string để kết nối với DB (Create connection String to connect DB)
        //jdbc:sqlserver://ip:port;databaseName=...
        String url = "jdbc:sqlserver://"
                + "localhost:1433;" 
                + "databaseName=SinhVien2K17";
        //3. Open connection using DriverManager
        Connection con = DriverManager.getConnection(url, "sa", "12345");
        
        return con;
    }
}