import 'package:mysql1/mysql1.dart';

abstract class DataBase {
  // Datos de conexión a MySQL
  static final String _host = "localhost"; // Dirección del servidor MySQL
  static final int _port = 3306; // Puerto por defecto de MySQL
  static final String _user = "root"; // Usuario de MySQL
  static final String _dbName = "futbol_db"; // Nombre de nuestra base de datos

  // Este método se llama al arrancar la app.
  // Crea la base de datos y todas las tablas si no existen todavía.
  static Future<void> instalacion() async {
    // Nos conectamos sin especificar base de datos todavía
    var settings = ConnectionSettings(host: _host, port: _port, user: _user);
    var conn = await MySqlConnection.connect(settings);

    // Creamos la base de datos si no existe
    await conn.query("CREATE DATABASE IF NOT EXISTS $_dbName");
    await conn.query("USE $_dbName");

    // Creamos cada tabla
    await _crearTablaUsers(conn);
    await _crearTablaEquipos(conn);
    await _crearTablaFavoritos(conn);

    await conn.close();
  }

  static Future<MySqlConnection> obtenerConexion() async {
    var settings = ConnectionSettings(
      host: _host,
      port: _port,
      user: _user,
      db: _dbName,
    );
    return await MySqlConnection.connect(settings);
  }

  // Tabla de usuarios
  static Future<void> _crearTablaUsers(MySqlConnection conn) async {
    await conn.query("""
      CREATE TABLE IF NOT EXISTS users (
        idusers   INT PRIMARY KEY AUTO_INCREMENT,
        nombre    VARCHAR(50)  NOT NULL,
        nick      VARCHAR(20)  NOT NULL UNIQUE,
        password  VARCHAR(20)  NOT NULL,
        monedas   INT          DEFAULT 100
      );
    """);
  }

  // Tabla de equipos
  static Future<void> _crearTablaEquipos(MySqlConnection conn) async {
    await conn.query("""
      CREATE TABLE IF NOT EXISTS equipos (
        idequipo    INT PRIMARY KEY AUTO_INCREMENT,
        api_id      INT          NOT NULL UNIQUE,
        nombre      VARCHAR(100) NOT NULL,
        pais        VARCHAR(50),
        fundado     INT,
        estadio     VARCHAR(100)
      );
    """);
  }

  // Tabla de favoritos
  static Future<void> _crearTablaFavoritos(MySqlConnection conn) async {
    await conn.query("""
      CREATE TABLE IF NOT EXISTS favoritos (
        idfavorito  INT PRIMARY KEY AUTO_INCREMENT,
        idusers     INT NOT NULL,
        idequipo    INT NOT NULL
      );
    """);
  }
}
