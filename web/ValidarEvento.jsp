<%@ page import="dbHelper.DatabaseHelper" %>
<%
    String sId = request.getParameter("id_evento");
    String nombre = request.getParameter("nombre");
    String descripcion = request.getParameter("descripcion");
    String fechaStr = request.getParameter("fecha");
    String foto = request.getParameter("foto");
    String ubicacion = request.getParameter("ubicacion");
    int entradasTot = Integer.parseInt(request.getParameter("entradas_totales"));
    int entradasDisp = Integer.parseInt(request.getParameter("entradas_disponibles"));
    double precio = Double.parseDouble(request.getParameter("precio"));
    
    //Por si ocurre un error al intentar guardar un evento.
    if (entradasDisp > entradasTot) {
        request.setAttribute("modalError", "Las entradas disponibles no pueden superar las totales.");
        request.getRequestDispatcher("/formPage.jsp" + (sId != null ? ("?id_evento=" + sId) : "")).forward(request, response);
        return;
    }

    String fechaSql = fechaStr.replace('T', ' ') + ":00";

    DatabaseHelper db = new DatabaseHelper();

    if (sId == null || sId.isBlank()) {
        //INSERT
        db.insertEvento(nombre, descripcion, fechaSql, foto, ubicacion, entradasTot, entradasDisp, precio);
    } else {
        //UPDATE
        int idEvento = Integer.parseInt(sId);
        db.updateEvento(idEvento, nombre, descripcion, fechaSql, foto, ubicacion, entradasTot, entradasDisp, precio);
    }

    response.sendRedirect("EventosPage.jsp");
%>
