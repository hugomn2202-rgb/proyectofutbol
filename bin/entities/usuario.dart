import 'package:mysql1/mysql1.dart';
import '../utils/utils.dart';

class Usuario extends ModelClass {
  int? idusuario;
  String? nombre;
  String? nick;
  String? password;
  int monedas = 0; 

  // Nombre de la tabla en la BD y clave primaria 
  @override
  String tableName = "users";
  @override
  String primaryKey = "idusers";

  // Constructor normal
  Usuario(this.idusuario, this.nombre, this.nick, this.password, this.monedas);

  // Constructor que crea un Usuario a partir de una fila de la base de datos
  Usuario.fromDataBase(ResultRow row) {
    idusuario = row['idusers'] ?? -1;
    nombre    = row['nombre']   ?? "";
    nick      = row['nick']     ?? "";
    password  = row['password'] ?? "";
    monedas   = row['monedas']  ?? 0;
  }

  @override
  Usuario fromDataBase(ResultRow row) => Usuario.fromDataBase(row);

  // REGISTRO
  static Future<bool> registro(Map<String, String> datos) async {
    MySqlConnection conn = await DataBase.obtenerConexion();

    // Comprobamos si ya existe ese nick
    var respuesta = await conn.query(
      'SELECT * FROM users WHERE nick = ?',
      [datos['nick']],
    );

    if (respuesta.isNotEmpty) {
      // El nick ya está en uso, no registramos
      await conn.close();
      return false;
    }

    await conn.query(
      'INSERT INTO users (nombre, nick, password, monedas) VALUES (?, ?, ?, ?)',
      [datos['nombre'], datos['nick'], datos['password'], 100],
    );
    await conn.close();
    return true;
  }

  // Actualiza los datos del usuario en la base de datos
  Future<void> save() async {
    MySqlConnection conn = await DataBase.obtenerConexion();
    await conn.query(
      'UPDATE users SET monedas = ? WHERE idusers = ?',
      [monedas, idusuario],
    );
    await conn.close();
  }
}