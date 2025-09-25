<!--LOGIN PAGE CODE-->
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Login Page</title>
    </head>
    <body>
        <h1>Login Page</h1>
        <p style="color:red">${requestScope.ERROR}</p>
        <!--your code here-->
        <form action="MainController" method="POST">
            User ID: <input type="text" name="txtUserId" value="" required/></br>
            Password: <input type="text" name="txtPassword" value="" required/></br>
            <input type="submit" value="login" name="action" />
        </form>
    </body>
</html>

<!--LOGIN CODE SERVLET-->
<%
    public class LoginServlet extends HttpServlet {

//    private final String SEARCH_PAGE = "search.html";
    private final String SEARCH_PAGE = "search.jsp";
    private final String INVALID_PAGE = "login.jsp";

    /**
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
        String url = INVALID_PAGE;
        String username = request.getParameter("txtUsername");
        String password = request.getParameter("txtPassword");
        try {
            RegistrationDAO dao = new RegistrationDAO();
            RegistrationDTO result = dao.checkLogin(username, password);
            if (result != null) {
                HttpSession session = request.getSession();
                session.setAttribute("USER_INFO", result);
                url = SEARCH_PAGE;
                //write cookie
                System.out.println("Server time: " + java.time.ZonedDateTime.now());

                    Cookie cookie = new Cookie(username, password);
                    cookie.setMaxAge(60*60*4);
                    response.addCookie(cookie);
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        } catch (ClassNotFoundException ex) {
            ex.printStackTrace();
        } finally {
            RequestDispatcher rd = request.getRequestDispatcher(url);
            rd.forward(request, response);
        }
    }
%>

<!--LOGIN CODE IN DAO (CHECKLOGIN)-->
<%
    public class RegistrationDAO implements Serializable {
        public RegistrationDTO checkLogin(String username, String password) 
           throws SQLException, ClassNotFoundException {
        RegistrationDTO result = null;
        Connection con = null;
        PreparedStatement stm = null;
        ResultSet rs = null;
        
        try {
        con = DBHelper.makeConnection();
        if (con != null){
            String sql = "Select lastname, isAdmin "
                    + "From Registration "
                    + "Where username = ? "
                    + "And password = ?";
            stm = con.prepareStatement(sql);
            stm.setString(1, username);
            stm.setString(2, password);
            rs = stm.executeQuery();
            if (rs.next()) {
                String fullname = rs.getString("lastname");
                boolean role = rs.getBoolean("isAdmin");
                result = new RegistrationDTO(username, null, fullname, role);
                }
            }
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
%>  

<!--SEARCH PAGE CODE-->
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Search</title>
    </head>
    <body>
        <font color="red">
        Welcome, ${sessionScope.USER_INFO.fullname}
        <form action="MainController" method="POST">
            <input type="submit" value="logout" name="action" />
        </form>
        </font>
        <h1>Search Page</h1>
        <form action="MainController">
            Search Value <input type="text" name="txtSearchValue" 
                                value="${param.txtSearchValue}" /> <br/>
            <input type="submit" value="Search" name="action" />
        </form> <br/>
        <c:set var="searchValue" value="${param.txtSearchValue}"/>
        <c:if test="${not empty searchValue}">
            <c:set var="result" value="${requestScope.SEARCH_RESULT}"/>
            <c:if test="${not empty result}">
                <table border="1">
                    <thead>
                        <tr>
                            <th>No.</th>
                            <th>Username</th>
                            <th>Password</th>
                            <th>Full name</th>
                            <th>Role</th>
                            <th>Delete</th>
                            <th>Update</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="dto" items="${result}" varStatus="counter">
                        <form action="MainController" method="POST">
                        
                            <tr>
                                <td>
                                    ${counter.count}
                                    .</td>
                                <td>
                                    ${dto.username}
                                    <input type="hidden" name="txtUsername" 
                                           value="${dto.username}" />
                                </td>
                                <td>
                                    <input type="text" name="txtPassword" 
                                           value="${dto.password}" />
                                </td>
                                <td>
                                    ${dto.fullname}
                                </td>
                                <td>
                                    <input type="checkbox" name="chkAdmin" value="ON" 
                                           <c:if test="${dto.role}">
                                               checked="checked";
                                           </c:if>
                                           
                                           />
                                </td>
                                <td>
                                    <c:url var="deletelink" value="DispatchServlet">
                                        <c:param name="action" value="delete"/>
                                        <c:param name="pk" value="${dto.username}"/>
                                        <c:param name="lastSearchValue" value="${param.txtSearchValue}"/>
                                    </c:url>
                                    <a href="${deletelink}">Delete</a>
                                </td>
                                <td>
                                    <input type="submit" value="update" name="action" />
                                    <input type="hidden" name="lastSearchValue" value="${param.txtSearchValue}" />
                                </td>
                            </tr>
                          </form>  
                        </c:forEach>
                    </tbody>
                </table>
            </c:if>
            <c:if test="${empty result}">
                <h2>
                    <font color="red">
                    No record is matched!!!
                    </font>
                </h2>
            </c:if>
        </c:if>
    </body>
</html>

<!--SEARCH CODE SERVLET-->
<% @WebServlet(name = "SearchLastnameServlet", urlPatterns = {"/SearchLastnameServlet"})
public class SearchLastnameServlet extends HttpServlet {

    private final String SEARCH_PAGE = "search.html";
    private final String SEARCH_RESULT_PAGE = "search.jsp";

    /**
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
        String searchValue = request.getParameter("txtSearchValue");
        String url = SEARCH_PAGE;
        try {
            if (!searchValue.trim().isEmpty()) {
                RegistrationDAO dao = new RegistrationDAO();
                dao.searchLastname(searchValue);
                List<RegistrationDTO> result = dao.getAccounts();
                request.setAttribute("SEARCH_RESULT", result);
                url = SEARCH_RESULT_PAGE;
            }
        } catch (ClassNotFoundException ex) {
            ex.printStackTrace();
        } catch (SQLException ex) {
            ex.printStackTrace();
        } finally {
            RequestDispatcher rd = request.getRequestDispatcher(url);
            rd.forward(request, response);
        }
    }
%>

<!--SEARCH CODE IN DAO-->
<%
    public void searchLastname(String searchValue) throws ClassNotFoundException, SQLException{
        Connection con = null;
        PreparedStatement stm = null;
        ResultSet rs = null;
        try {
        con = DBHelper.makeConnection();
        if (con != null){
            String sql = "Select username, password, lastname, isAdmin "
                    + "From Registration "
                    + "Where lastname Like ?";
            stm = con.prepareStatement(sql);
            stm.setString(1,"%" + searchValue + "%");
            rs = stm.executeQuery();
            while(rs.next()){
                String username = rs.getString("username");
                String password = rs.getString("password");
                String lastname = rs.getString("lastname");
                boolean role = rs.getBoolean("isAdmin");
                
                RegistrationDTO dto = new RegistrationDTO(username, password, lastname, role);
                if(this.accounts ==null){
                    this.accounts = new ArrayList<>();
                this.accounts.add(dto);
            }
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
    %>
    
<!--LOGOUT CODE SERVLET    -->
<%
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
        HttpSession session = request.getSession(false);
        try {
            if (session != null) {
                RegistrationDTO dto = (RegistrationDTO) session.getAttribute("USER_INFO");
                if (dto != null) {
                    username = dto.getUsername();
                }
                session.invalidate();                        
            }
            Cookie[] cookies = request.getCookies();
            if (cookies != null && username != null) {
                for (Cookie cookie : cookies) {                         
                    if (username.equals(cookie.getName())) {
                        cookie.setMaxAge(0);
                        response.addCookie(cookie);
                    }
                }
            }
        } catch (Exception e) {
            log("Error at LogoutServlet: " + e.getMessage());   
        } finally{
            response.sendRedirect(url);
        }
    }
%>

<!--UPDATE CODE SERVLET-->
<%
    @WebServlet(name = "UpdateAccountServlet", urlPatterns = {"/UpdateAccountServlet"})
public class UpdateAccountServlet extends HttpServlet {
    private final String ERROR_PAGE = "error.html";
    /**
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
        String username = request.getParameter("txtUsername");
        String searchValue = request.getParameter("lastSearchValue");
        String password = request.getParameter("txtPassword");
        boolean role = request.getParameter("chkAdmin")!=null;
        String url = ERROR_PAGE;
        try {
            RegistrationDAO dao = new RegistrationDAO();
            boolean result = dao.updateAccount(username,password,role);
            if (result) {
                url = "DispatchServlet"
                        + "?btAction=Search"
                        + "&txtSearchValue="+searchValue;
            }
        } catch (SQLException ex) {
            log("SQL: " + ex.getMessage());
        } catch (ClassNotFoundException ex) {
            log("Class Not Found: " + ex.getMessage());
        } finally {
            response.sendRedirect(url);
        }
    }
%>

<!--UPDATE CODE IN DAO-->
<%
    public boolean updateAccount(String username,String password,boolean role) throws ClassNotFoundException, SQLException{
          boolean result = false;
        Connection con = null;
        PreparedStatement stm = null;
        
        try {
            con = DBHelper.makeConnection();
            if (con != null) {
                String sql = "UPDATE Registration "
                        + "SET password = ?, isAdmin = ? "
                        + "WHERE username = ?";
                stm = con.prepareStatement(sql);
                stm.setString(1, password);
                stm.setBoolean(2, role);
                stm.setString(3, username);
                int effectRow = stm.executeUpdate();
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
%>

<!--DELETE CODE SERVLET-->
<%
@WebServlet(name = "DeleteAccountServlet", urlPatterns = {"/DeleteAccountServlet"})
public class DeleteAccountServlet extends HttpServlet {
    private final String ERROR_PAGE = "error.html";
    /**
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
        String username = request.getParameter("txtUsername");
        String searchValue = request.getParameter("lastSearchValue");
        String url = ERROR_PAGE;
        try {
            RegistrationDAO dao = new RegistrationDAO();
            boolean result = dao.deleteAccount(username);
            if (result) {
                url = "DispatchServlet"
                        + "?btAction=Search"
                        + "&txtSearchValue="+searchValue;
            }
        } catch (SQLException ex) {
            log("SQL: " + ex.getMessage());
        } catch (ClassNotFoundException ex) {
            log("Class Not Found: " + ex.getMessage());
        } finally {
            response.sendRedirect(url);
        }
    }
%> 

<!--DELETE CODE IN DAO-->
<%
    public boolean deleteAccount(String username) throws ClassNotFoundException, SQLException{
          boolean result = false;
        Connection con = null;
        PreparedStatement stm = null;
        try {
        con = DBHelper.makeConnection();
        if (con != null){
            String sql = "Delete from Registration"
                    + " Where username =?";
            stm = con.prepareStatement(sql);
            stm.setString(1, username);
            int effectRow = stm.executeUpdate();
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
%>

<!--CHECK COOKIE SERVLET-->
<%
@WebServlet(name = "CheckAccountServlet", urlPatterns = {"/CheckAccountServlet"})
public class CheckAccountServlet extends HttpServlet {
    private final String SEARCH_PAGE = "search.jsp";
    private final String LOGIN_PAGE = "login.html";

    /**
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
        //1. get all cookie
        Cookie[] cookies = request.getCookies();
        String url = LOGIN_PAGE;
        try {
            if (cookies != null) {
                Cookie recentCookie = cookies[cookies.length - 1];
               
                    String username = recentCookie.getName();
                    String password = recentCookie.getValue();
                    RegistrationDAO dao = new RegistrationDAO();
                    RegistrationDTO result = dao.checkLogin(username, password);
                    if(result != null){
                        url = SEARCH_PAGE;
                        HttpSession session = request.getSession();
                        session.setAttribute("USER_INFO", result);
                    }
            }
        } catch(SQLException ex){
            log("SQL:" +ex.getMessage());
        } catch(ClassNotFoundException ex){
            log("Class not found:" +ex.getMessage());
        } finally {
            response.sendRedirect(url);
        }
    } 
%>

<!--REGISTER JSP-->
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Register Page</title>
    </head>
    <body>
        <h1>Create New Account</h1>
        <form action="DispatchServlet" method="POST">
            <c:set var="errors" value="${requestScope.CREATE_ERRORS}"/>
            Username*<input type="text" name="txtUsername" value="${param.txtUsername}" /> (6-12 chars)<br/>
            <c:if test="${not empty errors.usernameLengthError}">
                <font color="red">
                ${errors.usernameLengthError}
                </font><br/>
            </c:if>
            Password* <input type="text" name="txtPassword" value="" /> (8-20 chars) <br/>
            <c:if test="${not empty errors.passwordLengthError}">
                <font color="red">
                ${errors.passwordLengthError}
                </font><br/>
            </c:if>
            Confirm* <input type="text" name="txtConfirm" value="" /><br/>
            <c:if test="${not empty errors.confirmNotMatched}">
                <font color="red">
                ${errors.confirmNotMatched}
                </font><br/>
            </c:if>
            Full name* <input type="text" name="txtFullName" value="${param.txtFullName}" /> (2-40 chars)<br/>
            <c:if test="${not empty errors.fullnameLengthError}">
                <font color="red">
                ${errors.fullnameLengthError}
                </font><br/>
            </c:if>
            <input type="reset" value="Reset">
            <input type="submit" value="register" name="action">
        </form>
    </body>
</html>

<!--REGISTER MORE OBJECT SERVLET-->
<%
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
            if (foundError) {
                request.setAttribute("CREATE_ERRORS", errors);
            } else {
                RegistrationDAO dao = new RegistrationDAO();
                RegistrationDTO account = new RegistrationDTO(username, password, fullName, false);
                boolean result = dao.createAccount(account);
                if(result){
                    url = LOGIN_PAGE;
                }
            }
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
%>

<!--REGISTER IN DAO-->
<%
    public boolean createAccount(RegistrationDTO account)
            throws SQLException, ClassNotFoundException {
        boolean result = false;
        Connection con = null;
        PreparedStatement stm = null;
        try {
            con = DBHelper.makeConnection();
            if (con != null) {
                String sql = "INSERT INTO Registration("
                        + "username, password, lastname, isAdmin"
                        + ") Values("
                        + "?,?,?,?"
                        + ")";
                stm = con.prepareStatement(sql);
                stm.setString(1, account.getUsername());
                stm.setString(2, account.getPassword());
                stm.setString(3, account.getFullname());
                stm.setBoolean(4, account.isRole());
                int effectRows = stm.executeUpdate();
                if (effectRows > 0) {
                    result = true;
                }
            }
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
%>

<!--ERROR GETTER FOR REGISTER hoặc đm có thể sài cho các error khác được -->
<%
public class RegistrationCreateError implements Serializable{
    private String usernameLengthError;
    private String passwordLengthError;
    private String fullnameLengthError;
    private String confirmNotMatched;
    private String usernameIsExisted;

    public RegistrationCreateError() {
    }

    public String getUsernameLengthError() {
        return usernameLengthError;
    }

    public void setUsernameLengthError(String usernameLengthError) {
        this.usernameLengthError = usernameLengthError;
    }

    public String getPasswordLengthError() {
        return passwordLengthError;
    }

    public void setPasswordLengthError(String passwordLengthError) {
        this.passwordLengthError = passwordLengthError;
    }

    public String getFullnameLengthError() {
        return fullnameLengthError;
    }

    public void setFullnameLengthError(String fullnameLengthError) {
        this.fullnameLengthError = fullnameLengthError;
    }

    public String getConfirmNotMatched() {
        return confirmNotMatched;
    }

    public void setConfirmNotMatched(String confirmNotMatched) {
        this.confirmNotMatched = confirmNotMatched;
    }

    public String getUsernameIsExisted() {
        return usernameIsExisted;
    }

    public void setUsernameIsExisted(String usernameIsExisted) {
        this.usernameIsExisted = usernameIsExisted;
    }
%>

<!--INVALID HTML-->
<html>
    <head>
        <title>Invalid</title>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
    </head>
    <body>
        <h1 style="color: red">Invalid username or password!!!!</h1>
        <form action="Invalid" method="POST">
            <a style="color: purple" href="http://localhost:8084/MVC2SE1825/login.html">Click here to try again</a>
            <br/><a href="register.jsp">register</a>
        </form>
    </body>
</html>

<!--PE CREATE HOUSE-->
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>House List</title>
    </head>
    <body>
        <font color="red">
        Welcome, ${sessionScope.USER_INFO.name}
        <form action="MainController" method="POST">
            <input type="submit" value="logout" name="action" />
        </form>
        </font>
        <h1>Welcome to create house</h1>
        <c:if test="${not empty successMessage}">
            <p style="color:green">${successMessage}</p>
        </c:if>
        <form action="MainController" method="POST">
            <c:set var="errors" value="${requestScope.CREATE_ERRORS}" />

            House ID: 
            <input type="text" name="txtHouseId" value="${param.txtHouseId}" /><br/>
            <c:if test="${not empty errors.houseIdIsExisted}">
                <font color="red">${errors.houseIdIsExisted}</font><br/>
            </c:if>
                <c:if test="${not empty CREATE_ERRORS.houseIdWrongFormat}">
                    <font color="red">${CREATE_ERRORS.houseIdWrongFormat}</font><br/>
                </c:if>

            House Name: 
            <input type="text" name="txtHouseName" value="${param.txtHouseName}" /><br/>

            Description: 
            <input type="text" name="txtDescription" value="${param.txtDescription}" /><br/>

            Price: 
            <input type="text" name="txtHousePrice" value="${param.txtHousePrice}" /><br/>
            <c:if test="${not empty errors.priceIsNotFloat}">
                <font color="red">${errors.priceIsNotFloat}</font><br/>
            </c:if>

            Size: 
            <input type="text" name="txtHouseSize" value="${param.txtHouseSize}" /><br/>
            <c:if test="${not empty errors.sizeIsNotFloat}">
                <font color="red">${errors.sizeIsNotFloat}</font><br/>
            </c:if>
            <c:if test="${not empty errors.lowSize}">
                <font color="red">${errors.lowSize}</font><br/>
            </c:if>
            <c:if test="${not empty errors.highSize}">
                <font color="red">${errors.highSize}</font><br/>
            </c:if>

            <input type="submit" value="create" name="action" />
        </form>
    </body>
</html>

<!--CREATE HOUSE SERVLET-->
<%
@WebServlet(name = "CreateHouseServlet", urlPatterns = {"/CreateHouseServlet"})
public class CreateHouseServlet extends HttpServlet {

    private final String CREATE_HOUSE = "createHouse.jsp";

    /**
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
        String id = request.getParameter("txtHouseId");
        String name = request.getParameter("txtHouseName");
        String description = request.getParameter("txtDescription");
        String priceStr = request.getParameter("txtHousePrice");
        String sizeStr = request.getParameter("txtHouseSize");
        String url = CREATE_HOUSE;

        CreateHouseError errors = new CreateHouseError();
        boolean foundError = false;

        float price = 0;
        float size = 0;

        try {
            if (id == null || !id.matches("^H-\\d{3}$")) {
                foundError = true;
                errors.setHouseIdWrongFormat("House ID must follow format H-XXX (e.g., H-001)");
            }
            try {
                price = Float.parseFloat(priceStr);
            } catch (NumberFormatException e) {
                foundError = true;
                errors.setPriceIsNotFloat("Price must be a valid number");
            }
            try {
                size = Float.parseFloat(sizeStr);
            } catch (NumberFormatException e) {
                foundError = true;
                errors.setSizeIsNotFloat("Size must be a valid number");
            }
            if (!foundError) {
                if (size < 20) {
                    foundError = true;
                    errors.setLowSize("Size is lower than acceptable (min: 20)");
                }
                if (size > 500) {
                    foundError = true;
                    errors.setHighSize("Size is higher than acceptable (max: 500)");
                }
            }
            

            if (foundError) {
                request.setAttribute("CREATE_ERRORS", errors);
            } else {
                HouseDAO dao = new HouseDAO();
                HouseDTO house = new HouseDTO(id, name, description, price, size, true);
                boolean result = dao.createHouse(house);
                if (result) {
                    url = CREATE_HOUSE;
                    request.setAttribute("successMessage", "House created successfully");

                }
            }

        } catch (SQLException ex) {
            String msg = ex.getMessage();
            log("SQL:" + msg);
            if (msg.contains("duplicate")) {
                errors.setHouseIdIsExisted(id + " is EXISTED");
                request.setAttribute("CREATE_ERRORS", errors);
            }
        } catch (ClassNotFoundException ex) {
            log("Class not found:" + ex.getMessage());
        } finally {
            RequestDispatcher rd = request.getRequestDispatcher(url);
            rd.forward(request, response);
        }
    }

%>

<!--ALLOW WHEN USER ALREADY LOGIN-->
<%
HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("USER_INFO") == null) {
                response.sendRedirect("login.jsp");
                return;
            }
            %>
            
                    <%
    if (session.getAttribute("USER_INFO") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
        %>
        
<!--FILTER-->
<%
   package anhvt.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter(filterName = "AuthFilter", urlPatterns = {"/admin.jsp", "/MainController"})
public class AuthFilter implements Filter {

    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
        throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);

        boolean loggedIn = (session != null && session.getAttribute("USER_INFO") != null);

        if (loggedIn) {
            chain.doFilter(request, response); // cho qua
        } else {
            res.sendRedirect("login.html"); // chưa đăng nhập -> về login
        }
    }
}
 
%>
