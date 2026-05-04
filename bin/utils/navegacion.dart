import 'dart:io';
import '../entities/entities.dart';
import 'utils.dart';

abstract class Navegacion {
  //pantalla "principal
  static String inicio = "principal";

  // PANTALLA PRINCIPAL: Login o Registro
  static String principal() {
    String opcion;

    do {
      stdout.writeln("""

  ¿Qué quieres hacer?    

  1. Iniciar sesión           
  2. Registrarse              
  3. Salir                    

Elige una opción:""");

      opcion = stdin.readLineSync() ?? "Error";

      if (_opcionInvalida(opcion, 3)) {
        stdout.writeln(" Opción no válida, inténtalo de nuevo.");
      }
    } while (_opcionInvalida(opcion, 3));

    // Según lo que eligió, decimos cuál es la siguiente pantalla
    if (opcion == "1") return "login";
    if (opcion == "2") return "registro";
    return "salir";
  }

  // PANTALLA DE REGISTRO
  static Future<String> registro() async {
    stdout.writeln(" REGISTRO DE NUEVO USUARIO");
    String nombre;
    String nick;
    String password;

    // Pedimos los datos y los validamos antes de continuar
    do {
      stdout.writeln("Introduce tu nombre completo:");
      nombre = stdin.readLineSync() ?? "";

      stdout.writeln("Elige un nombre de usuario (nick):");
      nick = stdin.readLineSync() ?? "";

      stdout.writeln("Elige una contraseña (mínimo 6 caracteres):");
      password = stdin.readLineSync() ?? "";

      // ningún campo puede estar vacío y la contraseña mínimo 6 letras
      if (nombre.isEmpty || nick.isEmpty || password.isEmpty) {
        stdout.writeln(" Ningún campo puede estar vacío.");
      } else if (password.length < 6) {
        stdout.writeln("La contraseña debe tener al menos 6 caracteres.");
      }
    } while (nombre.isEmpty ||
        nick.isEmpty ||
        password.isEmpty ||
        password.length < 6);

    // Intentamos registrar al usuario en la base de datos
    bool registrado = await Usuario.registro({
      "nombre": nombre,
      "nick": nick,
      "password": password,
    });

    if (registrado) {
      print(" ¡Registro exitoso! ");
      return "principal"; // Volvemos a la pantalla de login
    } else {
      print("Ese nick ya está en uso. Elige otro.");
      return "registro"; // Repetimos el registro
    }
  }

  // PANTALLA DE LOGIN
  static Future<String> login() async {
    stdout.writeln(" INICIO DE SESIÓN");

    String nick;
    String password;

    do {
      stdout.writeln("Tu nick:");
      nick = stdin.readLineSync() ?? "";

      stdout.writeln("Tu contraseña:");
      password = stdin.readLineSync() ?? "";

      if (nick.isEmpty || password.isEmpty) {
        stdout.writeln(" Ningún campo puede estar vacío.");
      } else if (password.length < 6) {
        stdout.writeln(" La contraseña debe tener al menos 6 caracteres.");
      }
    } while (nick.isEmpty || password.isEmpty || password.length < 6);

    // Comprobamos nick y password en la base de datos
    bool logeado = await Sesion.login(nick, password);

    if (logeado) {
      // Sesion.usuario ya tiene los datos del usuario que ha entrado
      print(" ¡Bienvenido, ${Sesion.usuario!.nombre}! ");
      return "home"; // Vamos al menú principal
    } else {
      print(" Nick o contraseña incorrectos.");
      return "principal"; // Volvemos al principio
    }
  }

  // PANTALLA HOME
  static String home() {
    String opcion;

    do {
      stdout.writeln("""

             MENÚ PRINCIPAL  

  Hola, ${Sesion.usuario!.nombre!.padRight(28)}
  1.  Buscar equipo                 
  2.  Ver partidos de un equipo      
  3.  Mis equipos favoritos         
  4.  Cerrar sesión        

Elige una opción:""");

      opcion = stdin.readLineSync() ?? "Error";

      if (_opcionInvalida(opcion, 4)) {
        stdout.writeln(" Opción no válida.");
      }
    } while (_opcionInvalida(opcion, 4));

    switch (opcion) {
      case "1":
        return "buscarEquipo";
      case "2":
        return "partidos";
      case "3":
        return "favoritos";
      default:
        Sesion.cerrarSesion(); // Limpiamos la sesión
        return "principal";
    }
  }

  // PANTALLA BUSCAR EQUIPO
  static Future<String> buscarEquipo() async {
    stdout.writeln(" BUSCAR EQUIPO");
    stdout.writeln("Escribe el nombre de un país para ver sus equipos:");
    String nombre = stdin.readLineSync() ?? "";

    if (nombre.isEmpty) {
      print(" Debes escribir algo.");
      return "buscarEquipo";
    }

    List<Equipo> equipos = await Equipo.buscarEnApi(nombre);

    if (equipos.isEmpty) {
      print(" No se encontraron equipos con ese nombre.");
      return "home";
    }

    // Mostramos los resultados numerados
    stdout.writeln(" Resultados encontrados:");
    for (int i = 0; i < equipos.length; i++) {
      stdout.writeln("  ${i + 1}. ${equipos[i]}");
    }

    // El usuario elige cuál quiere ver en detalle
    stdout.writeln("¿Cuál te interesa? (escribe el número, o 0 para volver)");
    String respuesta = stdin.readLineSync() ?? "0";
    int indice = (int.tryParse(respuesta) ?? 0) - 1;

    if (indice < 0 || indice >= equipos.length) {
      return "home";
    }

    Equipo equipoElegido = equipos[indice];

    //si quiere guardarlo como favorito
    stdout.writeln("""
¿Qué quieres hacer con ${equipoElegido.nombre}?
  1.  Guardar como favorito
  2.  Ver sus últimos partidos
  3.  Volver al menú
Elige:""");

    String accion = stdin.readLineSync() ?? "3";

    if (accion == "1") {
      // Guardamos el equipo en la BD y luego lo añadimos a favoritos del usuario
      int? idEquipoLocal = await equipoElegido.guardarEnBD();
      if (idEquipoLocal != null) {
        await _guardarFavorito(Sesion.usuario!.idusuario!, idEquipoLocal);
        print(" ¡${equipoElegido.nombre} añadido a tus favoritos!");
      }
      return "home";
    } else if (accion == "2") {
      // Mostramos los partidos directamente
      await _mostrarPartidosDeEquipo(equipoElegido);
      return "home";
    }

    return "home";
  }

  // PANTALLA VER PARTIDOS
  static Future<String> verPartidos() async {
    stdout.writeln(" VER PARTIDOS DE UN EQUIPO");
    stdout.writeln("Escribe el nombre de un pais para ver sus equipos:");
    String nombre = stdin.readLineSync() ?? "";

    if (nombre.isEmpty) {
      print(" Debes escribir algo.");
      return "home";
    }

    print(" Buscando equipo...");
    List<Equipo> equipos = await Equipo.buscarEnApi(nombre);

    if (equipos.isEmpty) {
      print(" No se encontraron equipos con ese nombre.");
      return "home";
    }

    // Si hay varios, el usuario elige uno
    Equipo equipoElegido;
    if (equipos.length == 1) {
      equipoElegido = equipos[0];
    } else {
      stdout.writeln("Se encontraron varios equipos:");
      for (int i = 0; i < equipos.length; i++) {
        stdout.writeln("  ${i + 1}. ${equipos[i].nombre} (${equipos[i].pais})");
      }
      stdout.writeln("¿Cuál quieres ver? (número)");
      String resp = stdin.readLineSync() ?? "1";
      int idx = (int.tryParse(resp) ?? 1) - 1;
      if (idx < 0 || idx >= equipos.length) idx = 0;
      equipoElegido = equipos[idx];
    }

    await _mostrarPartidosDeEquipo(equipoElegido);
    return "home";
  }

  // PANTALLA FAVORITOS
  static Future<String> verFavoritos() async {
    stdout.writeln("MIS EQUIPOS FAVORITOS");
    List<Equipo> favoritos = await _obtenerFavoritos(
      Sesion.usuario!.idusuario!,
    );

    if (favoritos.isEmpty) {
      print("Todavía no tienes equipos favoritos.");
      print("Busca un equipo y guárdalo desde el menú de búsqueda.");
      return "home";
    }

    stdout.writeln("Tus equipos favoritos son:");
    for (int i = 0; i < favoritos.length; i++) {
      stdout.writeln("\n  ${i + 1}. ${favoritos[i]}");
    }

    // Preguntamos si quiere ver los partidos de alguno de ellos
    stdout.writeln("""
¿Qué quieres hacer?
  1. Ver partidos de un favorito
  2. Volver al menú
Elige:""");

    String opcion = stdin.readLineSync() ?? "2";

    if (opcion == "1") {
      stdout.writeln("¿De cuál? (escribe el número)");
      String resp = stdin.readLineSync() ?? "1";
      int idx = (int.tryParse(resp) ?? 1) - 1;
      if (idx >= 0 && idx < favoritos.length) {
        await _mostrarPartidosDeEquipo(favoritos[idx]);
      }
    }

    return "home";
  }

  // Muestra los últimos partidos de un equipo por pantalla
  static Future<void> _mostrarPartidosDeEquipo(Equipo equipo) async {
    print("\n⏳ Obteniendo partidos de ${equipo.nombre}...");
    List<String> partidos = await Equipo.obtenerPartidos(equipo.apiId!);

    stdout.writeln(" Últimos partidos de ${equipo.nombre}:");
    if (partidos.isEmpty) {
      print("No se encontraron partidos recientes.");
    } else {
      for (String partido in partidos) {
        stdout.writeln("  $partido");
      }
    }
  }

  // Guarda un favorito en la base de datos
  static Future<void> _guardarFavorito(int idUsuario, int idEquipo) async {
    var conn = await DataBase.obtenerConexion();

    // Comprobamos que no esté ya en favoritos
    var existe = await conn.query(
      "SELECT * FROM favoritos WHERE idusers = ? AND idequipo = ?",
      [idUsuario, idEquipo],
    );

    if (existe.isEmpty) {
      await conn.query(
        "INSERT INTO favoritos (idusers, idequipo) VALUES (?, ?)",
        [idUsuario, idEquipo],
      );
    } else {
      print("Este equipo ya estaba en tus favoritos.");
    }

    await conn.close();
  }

  // Obtiene la lista de equipos favoritos del usuario desde la BD
  static Future<List<Equipo>> _obtenerFavoritos(int idUsuario) async {
    var conn = await DataBase.obtenerConexion();

    // Hacemos un JOIN para obtener los datos del equipo junto con la relación de favorito
    var filas = await conn.query(
      """
      SELECT e.* FROM equipos e
      INNER JOIN favoritos f ON e.idequipo = f.idequipo
      WHERE f.idusers = ?
    """,
      [idUsuario],
    );

    await conn.close();

    List<Equipo> lista = [];
    for (var fila in filas) {
      lista.add(Equipo.fromDataBase(fila));
    }
    return lista;
  }

  // Comprueba si una opción introducida por el usuario es válida
  // Por ejemplo, si hay 3 opciones, acepta "1", "2" o "3" y nada más
  static bool _opcionInvalida(String opcion, int maximo) {
    int? num = int.tryParse(opcion);
    if (num == null) return true; // Si no es número, es inválida
    return num < 1 || num > maximo; // Si está fuera de rango, también
  }
}
