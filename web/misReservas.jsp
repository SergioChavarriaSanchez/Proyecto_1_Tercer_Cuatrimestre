<%@ page import="java.sql.*, dbHelper.DatabaseHelper, ClassPackage.Usuario" %>
<%@ page contentType="text/html; charset=UTF-8" %>

<%
    // Seguridad: debe estar logueado
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int idUsuario = usuario.getId_usuario();

    DatabaseHelper db = new DatabaseHelper();
    ResultSet rs = null;

    try {
        rs = db.getReservasDeUsuario(idUsuario);
%>

<!DOCTYPE html>
<html lang="es" data-bs-theme="dark">
    <head>
        <title>Mis reservas – GSJ System</title>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />
    </head>
    <body class="bg-dark text-white">

        <!-- NAVBAR (mismo estilo que EventosPage) -->
        <nav class="navbar navbar-expand-lg bg-body border-bottom">
            <div class="container">
                <a class="navbar-brand fw-bold" href="EventosPage.jsp">GSJ System</a>

                <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navMain">
                    <span class="navbar-toggler-icon"></span>
                </button>

                <div id="navMain" class="collapse navbar-collapse">
                    <div class="d-flex align-items-center gap-3 ms-auto">
                        <span class="small text-secondary">
                            Hola, <strong><%= usuario.getNombre()%></strong>
                        </span>
                        <span class="badge text-bg-secondary"><%= usuario.getRol()%></span>

                        <a href="misReservas.jsp" class="btn btn-outline-light btn-sm disabled">
                            <i class="bi bi-ticket-perforated"></i> Mis reservas
                        </a>

                        <a href="logout.jsp" class="btn btn-danger btn-sm">
                            <i class="bi bi-box-arrow-right"></i> Cerrar sesión
                        </a>
                    </div>
                </div>
            </div>
        </nav>

        <!-- CONTENIDO -->
        <div class="container py-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h3 class="m-0">Mis reservas</h3>
                <a href="EventosPage.jsp" class="btn btn-secondary btn-sm">
                    <i class="bi bi-arrow-left"></i> Volver a eventos
                </a>
            </div>

            <%-- Mensajes de estado (cancelación, errores, etc.) --%>
            <%
                String msg = request.getParameter("msg");
                if ("cancel_ok".equals(msg)) {
            %>
                <div class="alert alert-success">
                    <i class="bi bi-check-circle-fill"></i>
                    Reserva cancelada correctamente.
                </div>
            <%
                } else if ("no_existe".equals(msg)) {
            %>
                <div class="alert alert-danger">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                    La reserva seleccionada no existe.
                </div>
            <%
                } else if ("error_svr".equals(msg)) {
            %>
                <div class="alert alert-danger">
                    <i class="bi bi-x-octagon-fill"></i>
                    Ocurrió un error al procesar la cancelación.
                </div>
            <%
                } else if ("error_param".equals(msg)) {
            %>
                <div class="alert alert-warning text-dark">
                    <i class="bi bi-exclamation-circle-fill"></i>
                    Parámetros inválidos para cancelar la reserva.
                </div>
            <%
                }
            %>

            <div class="card bg-body border-0 shadow-sm mt-3">
                <div class="card-body">
                    <%
                        boolean hayReservas = false;
                        if (rs != null) {
                    %>
                    <div class="table-responsive">
                        <table class="table table-dark table-striped align-middle mb-0">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Evento</th>
                                    <th>Cantidad</th>
                                    <th>Fecha de reserva</th>
                                    <th>Código de confirmación</th>
                                    <th>Acciones</th> <!-- nueva columna -->
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    int contador = 1;
                                    while (rs.next()) {
                                        hayReservas = true;
                                        int idReserva = rs.getInt("id_reserva");
                                        String evento = rs.getString("evento");
                                        int cantidad = rs.getInt("cantidad");
                                        Timestamp fechaReserva = rs.getTimestamp("fecha_reserva");
                                        String codigo = rs.getString("codigo_confirmacion");
                                %>
                                <tr>
                                    <td><%= contador++ %></td>
                                    <td><%= evento %></td>
                                    <td><%= cantidad %></td>
                                    <td><%= fechaReserva %></td>
                                    <td><span class="badge bg-success"><%= codigo %></span></td>
                                    <td>
                                        <a href="cancelarReserva.jsp?id_reserva=<%= idReserva %>"
                                           class="btn btn-danger btn-sm"
                                           onclick="return confirm('¿Seguro que deseas cancelar esta reserva?');">
                                            <i class="bi bi-x-circle"></i> Cancelar
                                        </a>
                                    </td>
                                </tr>
                                <%
                                    } // fin while
                                %>
                            </tbody>
                        </table>
                    </div>

                    <%
                        }

                        if (!hayReservas) {
                    %>
                    <div class="alert alert-warning text-white alert-dismissible fade show mt-3 mb-0">
                        <i class="bi bi-info-circle-fill"></i>
                        Aún no has realizado ninguna reserva.
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
                    </div>

                    <%
                        }
                    %>
                </div>
            </div>
        </div>

    </body>
</html>

<%
    } catch (Exception e) {
        e.printStackTrace();
        out.println("<div class='container py-5'><div class='alert alert-danger'>Ocurrió un error al cargar tus reservas.</div></div>");
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException ignore) {}
        try { db.Close(); } catch (SQLException ignore) {}
    }
%>
