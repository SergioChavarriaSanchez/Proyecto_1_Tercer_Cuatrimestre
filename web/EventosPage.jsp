<%@ page import="java.sql.*, dbHelper.DatabaseHelper, ClassPackage.Usuario" %>
<%@ page contentType="text/html; charset=UTF-8" %>
<%
    // Seguridad mínima: debe estar logueado
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    boolean esAdmin = "admin".equalsIgnoreCase(usuario.getRol());
%>

<!DOCTYPE html>
<html lang="es" data-bs-theme="dark">
    <head>
        <title>Eventos – GSJ System</title>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />
    </head>
    <body class="bg-dark text-white">

        <!-- NAVBAR -->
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

                        <!-- Botón Mis reservas -->
                        <a href="misReservas.jsp" class="btn btn-outline-light btn-sm">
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
            <%
                String msg = request.getParameter("msg");

                if ("ok".equals(msg)) {
            %>
            <div class="alert alert-success text-white alert-dismissible fade show">
                <i class="bi bi-check-circle-fill"></i>
                ¡Reserva realizada con éxito!
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
            </div>
            <%
                } else if ("sin_cupo".equals(msg)) {
            %>
            <div class="alert alert-warning text-white alert-dismissible fade show">
                <i class="bi bi-exclamation-triangle-fill"></i>
                Lo sentimos, no hay suficientes espacios disponibles.
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
            </div>
            <%
                } else if ("param_error".equals(msg)) {
            %>
            <div class="alert alert-warning text-white alert-dismissible fade show">
                <i class="bi bi-info-circle-fill"></i>
                Datos de la reserva inválidos.
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
            </div>
            <%
                } else if ("error_insert".equals(msg)) {
            %>
            <div class="alert alert-danger text-white alert-dismissible fade show">
                <i class="bi bi-x-octagon-fill"></i>
                Hubo un problema al guardar la reserva. Intenta nuevamente.
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
            </div>
            <%
                } else if ("error_update".equals(msg)) {
            %>
            <div class="alert alert-danger text-white alert-dismissible fade show">
                <i class="bi bi-x-octagon-fill"></i>
                La reserva se creó pero no se pudo actualizar el cupo del evento.
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
            </div>
            <%
                } else if ("excepcion".equals(msg)) {
            %>
            <div class="alert alert-danger text-white alert-dismissible fade show">
                <i class="bi bi-bug-fill"></i>
                Error inesperado al procesar la reserva.
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
            </div>
            <%
                }
            %>

            <div class="d-flex justify-content-between align-items-center mb-3">
                <h3 class="m-0">Eventos</h3>

                <!-- Botón para el form (solo admin) -->
                <% if (esAdmin) { %>
                <a href="formPage.jsp" class="btn btn-primary">
                    <i class="bi bi-plus-lg"></i> Agregar evento
                </a>
                <% } %>
            </div>

            <div class="row g-4">
                <%
                    DatabaseHelper db = new DatabaseHelper();
                    ResultSet rs = null;
                    try {
                        rs = db.getEventos();
                        boolean hayEventos = false;

                        while (rs.next()) {
                            hayEventos = true;

                            int id = rs.getInt("id_evento");
                            String nombre = rs.getString("nombre");
                            String descripcion = rs.getString("descripcion");
                            String ubicacion = rs.getString("ubicacion");
                            java.sql.Timestamp fecha = rs.getTimestamp("fecha");
                            String foto = rs.getString("foto");
                            int tot = rs.getInt("entradas_totales");
                            int disp = rs.getInt("entradas_disponibles");
                            java.math.BigDecimal precio = rs.getBigDecimal("precio");

                            boolean agotado = (disp <= 0);
                %>

                <!-- CARD DEL EVENTO -->
                <div class="col-12 col-sm-6 col-lg-4">
                    <div class="card h-100 bg-body border-0 shadow-sm">
                        <img src="<%= foto%>" class="card-img-top" alt="Foto del evento"
                             onerror="this.src='https://via.placeholder.com/600x300?text=Sin+imagen'">

                        <div class="card-body d-flex flex-column">
                            <h5 class="card-title mb-1"><%= nombre%></h5>

                            <small class="text-body-secondary d-block mb-2">
                                <i class="bi bi-geo-alt"></i> <%= ubicacion%>
                            </small>

                            <p class="text-body flex-grow-1"><%= descripcion%></p>

                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="badge text-bg-secondary">
                                    <i class="bi bi-calendar-event"></i>
                                    <%= fecha%>
                                </span>
                                <span class="fw-semibold">₡<%= precio%></span>
                            </div>

                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <small class="text-body-secondary">Disp: <%= disp%> / <%= tot%></small>
                                <% if (agotado) { %>
                                <span class="badge text-bg-danger">Agotado</span>
                                <% } %>
                            </div>

                            <!-- FORMULARIO DE RESERVA -->
                            <form class="mt-auto" action="reservarValidate.jsp" method="post">
                                <input type="hidden" name="id_evento" value="<%= id%>">

                                <div class="input-group">
                                    <input type="number" name="cantidad" min="1" class="form-control"
                                           placeholder="Cantidad" <%= agotado ? "disabled" : "required"%>>

                                    <button type="submit"
                                            class="btn btn-success"
                                            <%= agotado ? "disabled" : ""%>>
                                        <i class="bi bi-ticket-perforated"></i> Reservar
                                    </button>
                                </div>
                            </form>

                            <% if (esAdmin) { %>
                            <!-- CRUD admin -->
                            <div class="d-flex justify-content-between mt-3">

                                <a href="formPage.jsp?id_evento=<%= id%>"
                                   class="btn btn-sm btn-primary">
                                    <i class="bi bi-pencil-square me-1"></i> Editar
                                </a>

                                <a class="btn btn-sm btn-danger"
                                   data-bs-toggle="modal"
                                   data-bs-target="#modalConfirmar"
                                   onclick="loadModal(<%= id %>, '<%= nombre.replace("\\", "\\\\").replace("'", "\\'") %>')">
                                    <i class="bi bi-trash-fill me-1"></i> Eliminar
                                </a>

                            </div>
                            <% } %>

                        </div>
                    </div>
                </div>

                <%
                        }
                        if (!hayEventos) {
                %>

                <div class="col-12">
                    <div class="alert alert-secondary border-0 bg-opacity-75">
                        No hay eventos por el momento.
                    </div>
                </div>

                <%
                        }
                    } catch (SQLException e) {
                        e.printStackTrace();
                    } finally {
                        if (rs != null) rs.close();
                    }
                %>

            </div>
        </div>

        <!-- MODAL ELIMINAR -->
        <div class="modal fade" id="modalConfirmar" data-bs-backdrop="static" tabindex="-1">
            <div class="modal-dialog">
                <div class="modal-content bg-body">
                    <div class="modal-header">
                        <h1 class="modal-title fs-5">Confirmar acción</h1>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>

                    <div class="modal-body">
                        ¿Deseas borrar el evento:
                        <strong id="lblEventoNombre"></strong>
                        (ID: <strong id="lblEventoId"></strong>)?
                    </div>

                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <a id="linkEliminarEvento" class="btn btn-danger">Borrar</a>
                    </div>
                </div>
            </div>
        </div>

        <script>
            function loadModal(idEvento, nombre) {
                document.getElementById("lblEventoId").textContent = idEvento;
                document.getElementById("lblEventoNombre").textContent = nombre || "";
                document.getElementById("linkEliminarEvento")
                        .setAttribute("href", "eliminarEvento.jsp?id_evento=" + idEvento);
            }
        </script>

    </body>
</html>
