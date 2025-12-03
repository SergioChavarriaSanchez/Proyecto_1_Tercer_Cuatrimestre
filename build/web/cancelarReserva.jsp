<%@ page import="java.sql.*, dbHelper.DatabaseHelper, ClassPackage.Usuario" %>
<%@ page contentType="text/html; charset=UTF-8" %>

<%
    // Verificar sesión
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String idReservaStr = request.getParameter("id_reserva");

    if (idReservaStr == null || idReservaStr.trim().isEmpty()) {
        response.sendRedirect("misReservas.jsp?msg=error_param");
        return;
    }

    int idReserva = Integer.parseInt(idReservaStr);

    DatabaseHelper db = new DatabaseHelper();
    ResultSet rs = null;

    try {
        // 1. Buscar la reserva para saber cuántas entradas devolver y a qué evento
        PreparedStatement ps = db.getConnection().prepareStatement(
            "SELECT id_evento, cantidad FROM Reservas WHERE id_reserva = ?"
        );
        ps.setInt(1, idReserva);
        rs = ps.executeQuery();

        if (!rs.next()) {
            response.sendRedirect("misReservas.jsp?msg=no_existe");
            return;
        }

        int idEvento = rs.getInt("id_evento");
        int cantidad = rs.getInt("cantidad");

        // 2. Eliminar la reserva
        db.deleteReserva(idReserva);

        // 3. Devolver entradas al evento
        PreparedStatement ps2 = db.getConnection().prepareStatement(
            "UPDATE Eventos SET entradas_disponibles = entradas_disponibles + ? WHERE id_evento = ?"
        );
        ps2.setInt(1, cantidad);
        ps2.setInt(2, idEvento);
        ps2.executeUpdate();

        response.sendRedirect("misReservas.jsp?msg=cancel_ok");

    } catch (Exception ex) {
        ex.printStackTrace();
        response.sendRedirect("misReservas.jsp?msg=error_svr");
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException ignore) {}
    }
%>

