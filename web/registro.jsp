<!DOCTYPE html>
<html lang="es" data-bs-theme="dark">
    <head>
        <title>Sign up - Project 1</title>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />
    </head>

    <body class="bg-dark text-white d-flex justify-content-center align-items-center vh-100">
        <div class="container text-center">
            <div class="row justify-content-center">
                <div class="col-md-5">

                    <div class="card bg-body border-0 shadow-lg rounded-4">
                        <div class="card-body p-5">

                            <!-- Icono -->
                            <div class="mb-4">
                                <span class="bg-primary bg-gradient rounded-circle d-inline-flex align-items-center justify-content-center p-3">
                                    <i class="bi bi-person-plus fs-2 text-white"></i>
                                </span>
                            </div>

                            <h3 class="fw-bold mb-2">Crear cuenta</h3>
                            <p class="text-secondary mb-4">Regístrate para acceder a tu panel</p>

                            <!-- Empieza el form -->
                            <form action="registroValidate.jsp" method="post">
                                <div class="form-floating mb-3">
                                    <input type="text" class="form-control" id="txtName" name="txtName" placeholder="Tu nombre" required>
                                    <label for="txtName">Nombre</label>
                                </div>

                                <div class="form-floating mb-3">
                                    <input type="email" class="form-control" id="txtEmail" name="txtEmail" placeholder="correo@dominio.com" required>
                                    <label for="txtEmail">Correo electrónico</label>
                                </div>

                                <div class="form-floating mb-4">
                                    <input type="password" class="form-control" id="txtPassword" name="txtPassword" placeholder="Contraseña" required>
                                    <label for="txtPassword">Contraseña</label>
                                </div>

                                <!-- Validar admin o no -->
                                <div class="mb-3 text-start">
                                    <label class="form-label d-block mb-2">Rol</label>

                                    <div class="form-check form-check-inline">
                                        <input class="form-check-input" type="radio" name="txtRol" id="rolUsuario" value="usuario" checked>
                                        <label class="form-check-label" for="rolUsuario">Usuario</label>
                                    </div>

                                    <div class="form-check form-check-inline">
                                        <input class="form-check-input" type="radio" name="txtRol" id="rolAdmin" value="admin">
                                        <label class="form-check-label" for="rolAdmin">Administrador</label>
                                    </div>
                                </div>

                                <button type="submit" class="btn btn-primary btn-lg w-100 rounded-pill">Registrarme</button>
                            </form>

                            <div class="mt-4">
                                <span class="text-secondary small">¿Ya tienes cuenta?</span>
                                <a href="login.jsp" class="small ms-1 text-decoration-none">Inicia sesión</a>
                            </div>
                        </div>
                    </div>

                    <div class="text-secondary small mt-4">© 2025 GSJ System</div>
                </div>
            </div>
        </div>
        <%
            String modalErr = (String) request.getAttribute("modalError");
        %>

        <!-- Modal Error -->
        <div class="modal fade" id="modalError" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content bg-body">
                    <div class="modal-header">
                        <h5 class="modal-title">Algo salió mal</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <%= (modalErr != null ? modalErr : "")%>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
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
