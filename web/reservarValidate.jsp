<%@ page import="java.sql.*, dbHelper.DatabaseHelper, ClassPackage.Usuario, java.util.Random" %>
<%@ page contentType="text/html; charset=UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 1. Verificar que el usuario esté logueado
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int idUsuario = usuario.getId_usuario(); // ⚠️ Ajustar si tu método se llama diferente

    // 2. Leer parámetros del formulario
    String idEventoStr = request.getParameter("id_evento");
    String cantidadStr = request.getParameter("cantidad");

    if (idEventoStr == null || cantidadStr == null ||
        idEventoStr.trim().isEmpty() || cantidadStr.trim().isEmpty()) {

        response.sendRedirect("EventosPage.jsp?msg=param_error");
        return;
    }

    int idEvento = 0;
    int cantidad = 0;

    try {
        idEvento = Integer.parseInt(idEventoStr);
        cantidad = Integer.parseInt(cantidadStr);
        if (cantidad <= 0) {
            response.sendRedirect("EventosPage.jsp?msg=cant_invalida");
            return;
        }
    } catch (NumberFormatException ex) {
        response.sendRedirect("EventosPage.jsp?msg=cant_invalida");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        // 3. Obtener conexión a la BD
        DatabaseHelper db = new DatabaseHelper();
        con = db.getConnection();

        // 4. Verificar entradas disponibles del evento
        String sqlCupo = "SELECT entradas_disponibles FROM Eventos WHERE id_evento = ?";
        ps = con.prepareStatement(sqlCupo);
        ps.setInt(1, idEvento);
        rs = ps.executeQuery();

        if (!rs.next()) {
            response.sendRedirect("EventosPage.jsp?msg=evento_no_encontrado");
            return;
        }

        int disponibles = rs.getInt("entradas_disponibles");

        if (cantidad > disponibles) {
            response.sendRedirect("EventosPage.jsp?msg=sin_cupo");
            return;
        }

        // 5. Generar código aleatorio
        Random rnd = new Random();
        String codigo = "EVT-" + (100000 + rnd.nextInt(900000)); 

        // 6. Insertar la reserva
        String sqlInsert = "INSERT INTO Reservas (id_usuario, id_evento, cantidad, fecha_reserva, codigo_confirmacion) "
                         + "VALUES (?, ?, ?, NOW(), ?)";

        ps.close();
        ps = con.prepareStatement(sqlInsert);
        ps.setInt(1, idUsuario);
        ps.setInt(2, idEvento);
        ps.setInt(3, cantidad);
        ps.setString(4, codigo);

        int filasInsertadas = ps.executeUpdate();
        if (filasInsertadas <= 0) {
            response.sendRedirect("EventosPage.jsp?msg=error_insert");
            return;
        }

        // 7. Actualizar cupo del evento
        String sqlUpdate = "UPDATE Eventos SET entradas_disponibles = entradas_disponibles - ? WHERE id_evento = ?";
        ps.close();
        ps = con.prepareStatement(sqlUpdate);
        ps.setInt(1, cantidad);
        ps.setInt(2, idEvento);

        int filasUpdate = ps.executeUpdate();
        if (filasUpdate <= 0) {
            response.sendRedirect("EventosPage.jsp?msg=error_update");
            return;
        }

        // 8. Éxito
        response.sendRedirect("EventosPage.jsp?msg=ok");

    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("EventosPage.jsp?msg=excepcion");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ex) {}
        try { if (ps != null) ps.close(); } catch (Exception ex) {}
        try { if (con != null) con.close(); } catch (Exception ex) {}
    }
%>
