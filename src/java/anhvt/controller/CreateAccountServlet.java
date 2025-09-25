/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package anhvt.controller;

import anhvt.registration.RegistrationCreateError;
import anhvt.registration.RegistrationDAO;
import anhvt.registration.RegistrationDTO;
import jakarta.servlet.RequestDispatcher;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.sql.SQLException;

/**
 *
 * @author anhvt
 */
@WebServlet(name = "CreateAccountServlet", urlPatterns = {"/CreateAccountServlet"})
public class CreateAccountServlet extends HttpServlet {

    private final String ERROR_PAGE = "register.jsp";
    private final String LOGIN_PAGE = "login.html";

    /**s
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        //1. get all user information
        String username = request.getParameter("txtUsername");
        String password = request.getParameter("txtPassword");
        String confirm = request.getParameter("txtConfirm");
        String fullName = request.getParameter("txtFullName");
        
        RegistrationCreateError errors = new RegistrationCreateError();
        boolean foundError = false;
        String url = ERROR_PAGE;
        try {
            //1.1 verify user's errors
            if (username.trim().length() < 6 || username.trim().length() > 12) {
                foundError = true;
                errors.setUsernameLengthError("Username is required typing about 6 to 12 chars");
            }
            if (password.trim().length() < 8 || password.trim().length() > 20) {
                foundError = true;
                errors.setPasswordLengthError("Password is required typing about 8 to 20 chars");
            } else if (!confirm.trim().equals(password.trim())) {
                foundError = true;
                errors.setConfirmNotMatched("Confirm must be match password");
            }
            if (fullName.trim().length() < 2 || fullName.trim().length() > 40) {
                foundError = true;
                errors.setFullnameLengthError("Your name is required typing about 2 to 40 chars");
            }
            if (foundError) {///found user's error
                request.setAttribute("CREATE_ERRORS", errors);
            } else {//no error found
                //2.Controller calls method model 
                //2.1 New DAO object
                RegistrationDAO dao = new RegistrationDAO();
                RegistrationDTO account = new RegistrationDTO(username, password, fullName, false);
                boolean result = dao.createAccount(account);
                //2.2 Call methods of DAO object
                //3. process
                if(result){
                    url = LOGIN_PAGE;
            }
            }//end no error
            
        } catch (SQLException ex) {
            String msg = ex.getMessage();
            log("SQL:" + msg);
            if (msg.contains("duplicate")) {
                errors.setUsernameIsExisted(username + "is EXISTED");
                request.setAttribute("CREATE_ERRORS",errors);
            }
        } catch (ClassNotFoundException ex) {
            log("Class not found:" + ex.getMessage());
        } finally {
            RequestDispatcher rd = request.getRequestDispatcher(url);
            rd.forward(request, response);
            
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
