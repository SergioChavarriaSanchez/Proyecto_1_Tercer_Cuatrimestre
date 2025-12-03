<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="java.sql.*"%>
<%
  String sId = request.getParameter("id_evento");
  if (sId != null && !sId.isBlank()) {
    DatabaseHelper db = new DatabaseHelper();
    db.deleteEvento(Integer.parseInt(sId));
  }
  response.sendRedirect("EventosPage.jsp");
%>

