<%@ page import="java.sql.*, dbHelper.DatabaseHelper, ClassPackage.Usuario" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (!"admin".equalsIgnoreCase(usuario.getRol())) {
        response.sendRedirect("EventosPage.jsp");
        return;
    }

    String sId = request.getParameter("id_evento");
    boolean editMode = (sId != null && !sId.isBlank());

    String nombre = "", descripcion = "", fecha = "", foto = "", ubicacion = "";
    int entradas_totales = 0, entradas_disponibles = 0;
    double precio = 0;

    if (editMode) {
        DatabaseHelper db = new DatabaseHelper();
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            ps = db.getEventoById(Integer.parseInt(sId));
            rs = ps.executeQuery();
            if (!rs.next()) {
                response.sendRedirect("EventosPage.jsp");
                return;
            }

            nombre = rs.getString("nombre");
            descripcion = rs.getString("descripcion");
            java.sql.Timestamp ts = rs.getTimestamp("fecha");
            if (ts != null) {
                String ldt = ts.toLocalDateTime().toString();
                fecha = ldt.substring(0, 16);
            }
            foto = rs.getString("foto");
            ubicacion = rs.getString("ubicacion");
            entradas_totales = rs.getInt("entradas_totales");
            entradas_disponibles = rs.getInt("entradas_disponibles");
            precio = rs.getDouble("precio");
        } finally {
            if (rs != null) try {
                rs.close();
            } catch (SQLException ignore) {
            }
            if (ps != null) try {
                ps.close();
            } catch (SQLException ignore) {
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="es" data-bs-theme="dark">
    <head>
        <title>Nuevo evento ? GSJ System</title>
        <meta charset="UTF-8" />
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
                <div class="d-flex align-items-center gap-3 ms-auto">
                    <span class="badge text-bg-secondary"><%= usuario.getRol()%></span>
                    <a href="logout.jsp" class="btn btn-danger btn-sm">
                        <i class="bi bi-box-arrow-right"></i> Cerrar sesión
                    </a>
                </div>
            </div>
        </nav>

        <!-- FORMULARIO -->
        <div class="container py-4" style="max-width: 880px;">
            <div class="card bg-body border-0 shadow rounded-4">
                <div class="card-body p-4">
                    <h3 class="mb-3">Agregar nuevo evento</h3>

                    <form action="ValidarEvento.jsp" method="post">
                        <input type="hidden" name="id_evento" value="<%= (editMode ? sId : "")%>">

                        <div class="row g-3">
                            <div class="col-md-6">
                                <div class="form-floating">
                                    <input type="text" class="form-control" id="nombre" name="nombre" value="<%= nombre%>" placeholder="Nombre" required>
                                    <label for="nombre">Nombre</label>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="form-floating">
                                    <input type="text" class="form-control" id="ubicacion" name="ubicacion" value="<%= ubicacion%>" placeholder="Ubicación" required>
                                    <label for="ubicacion">Ubicación</label>
                                </div>
                            </div>

                            <div class="col-12">
                                <div class="form-floating">
                                    <textarea class="form-control" id="descripcion" name="descripcion" placeholder="Descripción" style="height: 100px" required><%= descripcion%></textarea>
                                    <label for="descripcion">Descripción</label>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="form-floating">
                                    <input type="datetime-local" class="form-control" id="fecha" name="fecha" value="<%= fecha%>" required>
                                    <label for="fecha">Fecha y hora</label>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="form-floating">
                                    <input type="url" class="form-control" id="foto" name="foto" value="<%= foto%>" placeholder="URL de imagen" required>
                                    <label for="foto">Foto (URL)</label>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="form-floating">
                                    <input type="number" class="form-control" id="entradas_totales" name="entradas_totales" value="<%= entradas_totales%>" min="1" required>
                                    <label for="entradas_totales">Entradas totales</label>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="form-floating">
                                    <input type="number" class="form-control" id="entradas_disponibles" name="entradas_disponibles" value="<%= entradas_disponibles%>" min="0" required>
                                    <label for="entradas_disponibles">Entradas disponibles</label>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="form-floating">
                                    <input type="number" step="0.01" min="0" class="form-control" id="precio" name="precio" value="<%= precio%>" required>
                                    <label for="precio">Precio</label>
                                </div>
                            </div>
                        </div>

                        <div class="d-flex gap-2 justify-content-end mt-4">
                            <a href="EventosPage.jsp" class="btn btn-outline-secondary">Cancelar</a>
                            <button type="submit" class="btn btn-primary">
                                <i class="bi bi-floppy me-1"></i> <%= (editMode ? "Actualizar" : "Guardar")%>
                            </button>
                        </div>
                    </form>



                </div>
            </div>
        </div>

        <%
            String modalErr = (String) request.getAttribute("modalError");
        %>

        <!-- Modal de Error -->
        <div class="modal fade" id="modalError" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content bg-body">
                    <div class="modal-header">
                        <h5 class="modal-title">No se pudo guardar el evento</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <%= (modalErr != null ? modalErr : "")%>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Intentar de nuevo</button>
                    </div>
                </div>
            </div>
        </div>

        <script>
            document.addEventListener("DOMContentLoaded", function () {
            <% if (modalErr != null) { %>
                new bootstrap.Modal(document.getElementById('modalError')).show();
            <% }%>
            });
        </script>

    </body>
</html>
