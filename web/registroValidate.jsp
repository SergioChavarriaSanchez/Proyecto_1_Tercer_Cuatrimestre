<%@page import="dbHelper.DatabaseHelper"%>
<%@ page import="java.sql.*, ClassPackage.Usuario" %>



<%
    String txtName = request.getParameter("txtName");
    String txtEmail = request.getParameter("txtEmail");
    String txtPassword = request.getParameter("txtPassword");
    String txtRol = request.getParameter("txtRol");

    if (txtRol == null || txtRol.isBlank()) {
        txtRol = "usuario";
    }

    DatabaseHelper db = new DatabaseHelper();

    boolean existe = db.correoExiste(txtEmail);
    if (existe) {
        request.setAttribute("modalError", "El correo ya está registrado");
        RequestDispatcher rd = request.getRequestDispatcher("/registro.jsp");
        rd.forward(request, response);
        return;
    }

//Validar contraseña segura
    boolean passwordSegura = true;

    if (txtPassword == null || txtPassword.isBlank()) {
        passwordSegura = false;
    } else {
        passwordSegura = txtPassword.length() >= 8
                && txtPassword.matches(".*[A-Z].*") // alguna mayúscula
                && txtPassword.matches(".*[a-z].*") // alguna minúscula
                && txtPassword.matches(".*\\d.*");    // algún número
    }

    if (!passwordSegura) {
        request.setAttribute("modalError",
                "La contraseña debe tener mínimo 8 caracteres, una mayúscula, una minúscula y un número.");
        RequestDispatcher rd = request.getRequestDispatcher("/registro.jsp");
        rd.forward(request, response);
        return;
    }
    //Crear Usuario y guardar
    Usuario nuevo = new Usuario(txtEmail, txtName, txtPassword);
    nuevo.setRol(txtRol);

    db.insertUsuario(nuevo); //método que ya definimos

    RequestDispatcher rd = request.getRequestDispatcher("/login.jsp");
    rd.forward(request, response);
%>

