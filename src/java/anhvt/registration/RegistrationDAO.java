/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package anhvt.registration;

import anhvt.util.DBHelper;
import java.io.Serializable;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author anhvt
 */
public class RegistrationDAO implements Serializable {
//    public boolean checkLogin(String username, String password) 
//           throws SQLException, ClassNotFoundException {
        public RegistrationDTO checkLogin(String username, String password) 
           throws SQLException, ClassNotFoundException {
//        boolean result = false;
        RegistrationDTO result = null;
        Connection con = null;
        PreparedStatement stm = null;
        ResultSet rs = null;
        
        try {
        //1. Model connect DB
        con = DBHelper.makeConnection();
        if (con != null){
            //2. Model query DB
            //2.1. Tạo ra câu lệnh SQL String (Create SQL String)
            String sql = "Select lastname, isAdmin "
                    + "From Registration "
                    + "Where username = ? "
                    + "And password = ?"; // dấu ? đại diện cho 1 tham số
            //2.2. Tạo Statement Object là quá trình nạp câu lệnh vào SQL (Create Statement Object)
            stm = con.prepareStatement(sql);
            stm.setString(1, username);
            stm.setString(2, password);
            //2.3. Execute Query
            rs = stm.executeQuery();
            //3. Model get dữ liệu từ resultset và set dữ liệu vào chính nó. (Model get data from DB, then Model sets into properties of Model)
            if (rs.next()) {
                String fullname = rs.getString("lastname");
                boolean role = rs.getBoolean("isAdmin");
                
                result = new RegistrationDTO(username, null, fullname, role);
                }//user is existed in DB
            }//check connection is an available
        } finally {
            if (rs != null) {
                rs.close();
            }
            if (stm != null ){
                stm.close();
            }
            if (con != null){
                con.close();
            }
        }
        return result;
    }
    
    private List<RegistrationDTO> accounts;

    public List<RegistrationDTO> getAccounts() {
        return accounts;
    }
    
    public void searchLastname(String searchValue) throws ClassNotFoundException, SQLException{
        Connection con = null;
        PreparedStatement stm = null;
        ResultSet rs = null;
        
        try {
        //1. Model connect DB
        con = DBHelper.makeConnection();
        if (con != null){
            //2. Model query DB
            //2.1. Tạo ra câu lệnh SQL String (Create SQL String)
            String sql = "Select username, password, lastname, isAdmin "
                    + "From Registration "
                    + "Where lastname Like ?"; // dấu ? đại diện cho 1 tham số lay tat ca cac cot trong ban registration voi dieu kien gia tri lastname thoa man searchstring
            //2.2. Tạo Statement Object là quá trình nạp câu lệnh vào SQL (Create Statement Object)
            stm = con.prepareStatement(sql);
            stm.setString(1,"%" + searchValue + "%");
            //2.3. Execute Query
            rs = stm.executeQuery();
            //3. Model get dữ liệu từ ResultSet
            while(rs.next()){
                String username = rs.getString("username");
                String password = rs.getString("password");
                String lastname = rs.getString("lastname");
                boolean role = rs.getBoolean("isAdmin");
                
                RegistrationDTO dto = new RegistrationDTO(
                        username, password, lastname, role);
                //set
                if(this.accounts ==null){
                    this.accounts = new ArrayList<>();
                
                }//end account is NOT available
                this.accounts.add(dto);
                
            }//traverse each row in table
           
            }//check connection is an available
        } finally {
            if (rs != null) {
                rs.close();
            }
            if (stm != null ){
                stm.close();
            }
            if (con != null){
                con.close();
            }
        }
    }
    
    
    public boolean deleteAccount(String username) throws ClassNotFoundException, SQLException{
          boolean result = false;
        Connection con = null;
        PreparedStatement stm = null;
        
        try {
        //1. Model connect DB
        con = DBHelper.makeConnection();
        if (con != null){
            //2. Model query DB
            //2.1. Tạo ra câu lệnh SQL String (Create SQL String)
            String sql = "Delete from Registration"
                    + " Where username =?"; // dấu ? đại diện cho 1 tham số
            //2.2. Tạo Statement Object là quá trình nạp câu lệnh vào SQL (Create Statement Object)
            stm = con.prepareStatement(sql);
            stm.setString(1, username);       
            //2.3. Execute Query
            int effectRow = stm.executeUpdate();                  
            //3. check effect row la bao nhieu dong anh huong, neu dong > 0  thif dong do co hieu luc
            if(effectRow >0){
                result = true;
            } else{
                
            }
        }
        } finally {
            if (stm != null ){
                stm.close();
            }
            if (con != null){
                con.close();
            }
        }
        return result;
    }
    
    public boolean updateAccount(String username,String password,boolean role) throws ClassNotFoundException, SQLException{
          boolean result = false;
        Connection con = null;
        PreparedStatement stm = null;
        
        try {
        //1. Model connect DB
            con = DBHelper.makeConnection();
            if (con != null) {
                //2. Model query DB
                //2.1. Tạo ra câu lệnh SQL String (Create SQL String)
                String sql = "UPDATE Registration "
                        + "SET password = ?, isAdmin = ? "
                        + "WHERE username = ?"; // dấu ? đại diện cho 1 tham số
                //2.2. Tạo Statement Object là quá trình nạp câu lệnh vào SQL (Create Statement Object)
                stm = con.prepareStatement(sql);
                stm.setString(1, password);
                stm.setBoolean(2, role);
                stm.setString(3, username);
                //2.3. Execute Query
                int effectRow = stm.executeUpdate();
                //3. check effect row la bao nhieu dong anh huong, neu dong > 0  thif dong do co hieu luc
                if (effectRow > 0) {
                    result = true;
                } else {
                    
                }
            }
        } finally {
            if (stm != null) {
                stm.close();
            }
            if (con != null) {
                con.close();
            }
        }
        return result;
    }
    
    public boolean createAccount(RegistrationDTO account)
            throws SQLException, ClassNotFoundException {
        boolean result = false;
        Connection con = null;
        PreparedStatement stm = null;

        try {
            //1. Model connect DB
            con = DBHelper.makeConnection();
            if (con != null) {
                //2. Model query DB
                //2.1. Tạo ra câu lệnh SQL String (Create SQL String)
                String sql = "INSERT INTO Registration("
                        + "username, password, lastname, isAdmin"
                        + ") Values("
                        + "?,?,?,?"
                        + ")"; // dấu ? đại diện cho 1 tham số
                //2.2. Tạo Statement Object là quá trình nạp câu lệnh vào SQL (Create Statement Object)
                stm = con.prepareStatement(sql);
                stm.setString(1, account.getUsername());
                stm.setString(2, account.getPassword());
                stm.setString(3, account.getFullname());
                stm.setBoolean(4, account.isRole());

                //2.3. Execute Query
                int effectRows = stm.executeUpdate();
                //3. Model get dữ liệu từ resultset và set dữ liệu vào chính nó. (Model get data from DB, then Model sets into properties of Model)
                if (effectRows > 0) {
                    result = true;
                }
            }//user is existed in DB
            //check connection is an available
        } finally {
            if(stm != null){
                stm.close();
            }
            if (con != null) {
                con.close();
            }
        }
        return result;
    }
}
