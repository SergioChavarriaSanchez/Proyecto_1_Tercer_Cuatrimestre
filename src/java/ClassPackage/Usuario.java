package ClassPackage;

public class Usuario {

    // ===== Atributos =====
    private int id_usuario;     // <-- AGREGADO
    private String nombre;
    private String correo;
    private String password;
    private String rol;

    // ===== Constructores =====

    // Constructor COMPLETO (cuando lo obtienes desde la BD)
    public Usuario(int id_usuario, String correo, String nombre, String password, String rol) {
        this.id_usuario = id_usuario;
        this.correo = correo;
        this.nombre = nombre;
        this.password = password;
        this.rol = rol;
    }

    // Constructor básico (si lo usas en registros manuales)
    public Usuario(String correo, String nombre, String password) {
        this.correo = correo;
        this.nombre = nombre;
        this.password = password;
        this.rol = "usuario"; // por defecto
    }

    // ===== Getters y Setters =====

    public int getId_usuario() {   // <-- NECESARIO PARA LAS RESERVAS
        return id_usuario;
    }

    public void setId_usuario(int id_usuario) {
        this.id_usuario = id_usuario;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getCorreo() {
        return correo;
    }

    public void setCorreo(String correo) {
        this.correo = correo;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRol() {
        return rol;
    }

    public void setRol(String rol) {
        this.rol = rol;
    }
}
