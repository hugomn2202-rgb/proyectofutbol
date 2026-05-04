import 'dart:io';                          
import 'utils/utils.dart';       

void main() async {
  // Primero instalamos la base de datos 
  await DataBase.instalacion();

  // Empezamos siempre en la pantalla "principal" 
  String menu = Navegacion.inicio;

  while (true) {
    switch (menu) {
      case "principal":
        menu = Navegacion.principal(); // Pantalla de bienvenida
        break;

      case "registro":
        menu = await Navegacion.registro(); // Pantalla de registro de usuario
        break;

      case "login":
        menu = await Navegacion.login(); // Pantalla de inicio de sesión
        break;

      case "home":
        menu = Navegacion.home(); // Menú principal 
        break;

      case "buscarEquipo":
        menu = await Navegacion.buscarEquipo(); // Buscar un equipo por nombre
        break;

      case "partidos":
        menu = await Navegacion.verPartidos(); // Ver partidos de un equipo
        break;

      case "favoritos":
        menu = await Navegacion.verFavoritos(); // Ver mis equipos favoritos guardados
        break;
    }

    // Si el menú devuelve "salir" la app termina
    if (menu == "salir") {
      print("¡Hasta la próxima!");
      break;
    }
  }
}