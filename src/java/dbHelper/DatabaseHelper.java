package dbHelper;

import ClassPackage.Usuario;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DatabaseHelper {

    Connection conn;

    //Conexion con la base de datos
    public DatabaseHelper() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost/reservasEventos", "root", "admin$1234");
        } catch (ClassNotFoundException ex) {
            throw new RuntimeException("Class not found", ex);
        } catch (SQLException ex) {
            throw new RuntimeException("SQL Exception", ex);
        }
    }

    public void Close() throws SQLException {
        try {
            conn.close();
        } catch (SQLException ex) {
            throw ex;
        }
    }

    //Usuarios
    //Método para guardar usuarios nuevos
    public void insertUsuario(Usuario usuario) {
        String sql = "INSERT INTO Usuarios (nombre, correo, `contraseña`, rol) VALUES (?, ?, ?, ?)";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, usuario.getNombre());
            ps.setString(2, usuario.getCorreo());
            ps.setString(3, usuario.getPassword());
            ps.setString(4, (usuario.getRol() == null || usuario.getRol().isBlank()) ? "usuario" : usuario.getRol());
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al insertar usuario", ex);
        }
    }

    //Método para validar el login
    public ResultSet validarLogin(String correo, String password) {
        try {
            String sql = "SELECT * FROM Usuarios WHERE correo = ? AND `contraseña` = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, correo);
            ps.setString(2, password);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al validar login", ex);
        }
    }

    //Metodo para verificar solo una existencia de usuario.
    public boolean correoExiste(String correo) {
        String sql = "SELECT 1 FROM Usuarios WHERE correo = ? LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, correo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException ex) {
            throw new RuntimeException("Error verificando correo", ex);
        }
    }

    //Eventos
    //Insertar nuevo evento
    public void insertEvento(String nombre, String descripcion, String fecha, String foto,
            String ubicacion, int entradasTotales, int entradasDisponibles, double precio) {
        String sql = "INSERT INTO Eventos (nombre, descripcion, fecha, foto, ubicacion, entradas_totales, entradas_disponibles, precio) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombre);
            ps.setString(2, descripcion);
            ps.setString(3, fecha);
            ps.setString(4, foto);
            ps.setString(5, ubicacion);
            ps.setInt(6, entradasTotales);
            ps.setInt(7, entradasDisponibles);
            ps.setDouble(8, precio);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al insertar evento", ex);
        }
    }

    //Obtener todos los eventos
    public ResultSet getEventos() {
        try {
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM Eventos");
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener eventos", ex);
        }
    }

    //Actualizar un evento
    public void updateEvento(int idEvento, String nombre, String descripcion, String fecha, String foto,
            String ubicacion, int entradasTotales, int entradasDisponibles, double precio) {
        String sql = "UPDATE Eventos SET nombre=?, descripcion=?, fecha=?, foto=?, ubicacion=?, "
                + "entradas_totales=?, entradas_disponibles=?, precio=? WHERE id_evento=?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombre);
            ps.setString(2, descripcion);
            ps.setString(3, fecha);
            ps.setString(4, foto);
            ps.setString(5, ubicacion);
            ps.setInt(6, entradasTotales);
            ps.setInt(7, entradasDisponibles);
            ps.setDouble(8, precio);
            ps.setInt(9, idEvento);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al actualizar evento", ex);
        }
    }

    //Eliminar un evento por ID
    public void deleteEvento(int idEvento) {
        try (PreparedStatement ps = conn.prepareStatement("DELETE FROM Eventos WHERE id_evento = ?")) {
            ps.setInt(1, idEvento);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al eliminar evento", ex);
        }
    }

    //Reservas
    //Insertar nueva reserva
    public void insertReserva(int idUsuario, int idEvento, int cantidad, String fechaReserva, String codigoConfirmacion) {
        String sql = "INSERT INTO Reservas (id_usuario, id_evento, cantidad, fecha_reserva, codigo_confirmacion) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ps.setInt(2, idEvento);
            ps.setInt(3, cantidad);
            ps.setString(4, fechaReserva);
            ps.setString(5, codigoConfirmacion);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al insertar reserva", ex);
        }
    }

    //Obtener todas las reservas
    public ResultSet getReservas() {
        try {
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM Reservas");
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener reservas", ex);
        }
    }

    //Obtener reservas de un usuario específico
    public ResultSet getReservasDeUsuario(int idUsuario) {
        try {
            PreparedStatement ps = conn.prepareStatement(
                    "SELECT r.id_reserva, e.nombre AS evento, r.cantidad, r.fecha_reserva, r.codigo_confirmacion "
                    + "FROM Reservas r JOIN Eventos e ON r.id_evento = e.id_evento "
                    + "WHERE r.id_usuario = ?");
            ps.setInt(1, idUsuario);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener reservas del usuario", ex);
        }
    }

    //Eliminar reserva por ID
    public void deleteReserva(int idReserva) {
        try (PreparedStatement ps = conn.prepareStatement("DELETE FROM Reservas WHERE id_reserva = ?")) {
            ps.setInt(1, idReserva);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al eliminar reserva", ex);
        }
    }
    
    public Connection getConnection() {
    return this.conn;
}

    
    public PreparedStatement getEventoById(int idEvento) {
    try {
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM Eventos WHERE id_evento=?");
        ps.setInt(1, idEvento);
        return ps;
    } catch (SQLException ex) {
        throw new RuntimeException("Error al preparar consulta por id", ex);
    }
}


}
