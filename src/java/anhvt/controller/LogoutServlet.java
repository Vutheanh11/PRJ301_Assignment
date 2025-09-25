/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package anhvt.controller;

import anhvt.registration.RegistrationDAO;
import anhvt.registration.RegistrationDTO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.sql.SQLException;

/**
 *
 * @author anhvt
 */
@WebServlet(name="LogoutServlet", urlPatterns={"/LogoutServlet"})
public class LogoutServlet extends HttpServlet {
    private final String LOGIN_PAGE = "login.html";
    
    /** 
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code> methods.
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        String url = LOGIN_PAGE;
        String username = null;
        HttpSession session = request.getSession(false); //Lay session hien tai (neu co) ma khong tao moi
        
        try {
            //1.Huy session neu ton tai
            if (session != null) {
                RegistrationDTO dto = (RegistrationDTO) session.getAttribute("USER_INFO"); //get object chua user's infor trong session
                if (dto != null) {
                    username = dto.getUsername(); //get username de xoa cookie
                }

                session.invalidate(); //Huy session                        
            } //session exist

            //2.Xoa username neu co
            Cookie[] cookies = request.getCookies();
            if (cookies != null && username != null) {
                for (Cookie cookie : cookies) {                         
                    if (username.equals(cookie.getName())) {
                        cookie.setMaxAge(0); //set thoi gian ton tai = 0 de xoa cookie
                        response.addCookie(cookie); //Send cookie da xoa ve lai Client
                    }
                }
            }

            //3. Chuyen ve Login Page
        } catch (Exception e) {
            log("Error at LogoutServlet: " + e.getMessage());   
        } finally{
            response.sendRedirect(url);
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
