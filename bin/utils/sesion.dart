import 'package:mysql1/mysql1.dart';
import '../entities/entities.dart';
import 'utils.dart';

abstract class Sesion {
  // Esta variable guarda el usuario logueado.
  // Es "static" para que sea accesible desde cualquier parte de la app.
  static Usuario? usuario;

  // Este método intenta hacer login con nick y password.
  // Devuelve true si ha ido bien, false si nick o password son incorrectos.
  static Future<bool> login(String nick, String password) async {
    MySqlConnection conn = await DataBase.obtenerConexion();

    // Buscamos en la base de datos si existe ese nick
    var respuesta = await conn.query(
      'SELECT * FROM users WHERE nick = ?',
      [nick],
    );

    // Si no encontramos el nick, o la contraseña no coincide nos devuelve false
    bool noExiste = respuesta.isEmpty;
    if (noExiste || respuesta.first['password'] != password) {
      await conn.close();
      return false;
    }

    // Si todo está bien, creamos el objeto Usuario con los datos de la BD
    await conn.close();
    usuario = Usuario.fromDataBase(respuesta.first);
    return true;
  }

  // Cierra la sesión del usuario actual
  static void cerrarSesion() {
    usuario = null;
  }
}