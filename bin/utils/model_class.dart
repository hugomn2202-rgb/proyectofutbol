import 'package:mysql1/mysql1.dart';
import 'utils.dart';

abstract class ModelClass {
  abstract String tableName;
  abstract String primaryKey;

  fromDataBase(ResultRow row);

  // Devuelve todos los registros de la tabla
  Future<List> all() async {
    MySqlConnection? conn;
    List listado = [];
    try {
      conn = await DataBase.obtenerConexion();
      var registros = await conn.query("SELECT * FROM $tableName");
      for (ResultRow registro in registros) {
        listado.add(
          fromDataBase(registro),
        ); 
      }
      return listado;
    } catch (error) {
      print("Error al obtener todos los registros: $error");
      return listado;
    } finally {
      conn?.close(); 
    }
  }

  Future get(int id) async {
    MySqlConnection? conn;
    try {
      conn = await DataBase.obtenerConexion();
      var registro = await conn.query(
        "SELECT * FROM $tableName WHERE $primaryKey = ?",
        [id],
      );
      if (registro.isEmpty) return null;
      return fromDataBase(registro.first);
    } catch (error) {
      print("Error al obtener el registro: $error");
      return null;
    } finally {
      conn?.close();
    }
  }
}
