<%@page import="dbHelper.DatabaseHelper"%>
<%@ page import="java.sql.*, ClassPackage.Usuario" %>


<%
    //Capturamos los datos del form
    String txtEmail = request.getParameter("txtEmail");
    String txtPassword = request.getParameter("txtPassword");

    //Validamos con la BD 
    DatabaseHelper db = new DatabaseHelper();

    ResultSet rs = null;
    try {
        rs = db.validarLogin(txtEmail, txtPassword);

if (rs != null && rs.next()) {
    //Tomamos datos desde la BD
    int idDB = rs.getInt("id_usuario");
    String nombreDB = rs.getString("nombre");
    String rolDB = rs.getString("rol");
    String passDB = rs.getString("contraseña");

    //Creamos el objeto Usuario con el constructor COMPLETO
    Usuario user = new Usuario(idDB, txtEmail, nombreDB, passDB, rolDB);

    //Guardamos en sesión
    session.setAttribute("usuario", user);

    RequestDispatcher rd = request.getRequestDispatcher("/EventosPage.jsp");
    rd.forward(request, response);

        }
    } catch (SQLException ex) {
        throw new RuntimeException("Error al validar login", ex);
    } finally {
        if (rs != null) try {
            rs.close();
        } catch (SQLException e) {
        }
    }
%>
