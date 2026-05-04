import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mysql1/mysql1.dart';
import '../utils/utils.dart';

class Equipo extends ModelClass {
  int? idEquipoLocal; 
  int? apiId;      
  String nombre;
  String? pais;
  int? fundado;       
  String? estadio;

  @override
  String tableName = "equipos";
  @override
  String primaryKey = "idequipo";

  static const String _apiToken = "5b4cadbd437c441f81367b30e84ef95a";

  static Map<String, String> _getHeaders() {
    return {
      "X-Auth-Token": _apiToken,
    };
  }

  // Constructor normal
  Equipo({
    this.idEquipoLocal,
    required this.apiId,
    required this.nombre,
    this.pais,
    this.fundado,
    this.estadio,
  });

  // Constructor desde la API 
  Equipo.fromApi(Map<String, dynamic> data) : nombre = "" {
    apiId   = data['id']      ?? -1;
    nombre  = data['name']    ?? "Desconocido";
    pais    = data['area']?['name'] ?? "Desconocido";
    fundado = data['founded'];
    estadio = data['venue'];
  }

  // Constructor desde base de datos 
  Equipo.fromDataBase(ResultRow row) : nombre = "" {
    idEquipoLocal = row['idequipo'] ?? -1;
    apiId         = row['api_id']   ?? -1;
    nombre        = row['nombre']   ?? "";
    pais          = row['pais']     ?? "";
    fundado       = row['fundado'];
    estadio       = row['estadio'];
  }

  @override
  Equipo fromDataBase(ResultRow row) => Equipo.fromDataBase(row);

  // BUSCAR EQUIPO EN LA API 
  static Future<List<Equipo>> buscarEnApi(String nombreEquipo) async {
    var url = Uri(
      scheme: "https",
      host: "api.football-data.org",
      path: "/v4/teams",
      queryParameters: {"name": nombreEquipo},
    );

    print("   Llamando a: $url");

    var response = await http.get(url, headers: _getHeaders());

    if (response.statusCode == 403) {
      print("Error 403: Token inválido o sin permisos.");
      print("Comprueba que tu token de football-data.org es correcto.");
      return [];
    }

    if (response.statusCode != 200) {
      print("Error de conexion. Codigo: ${response.statusCode}");
      print("Respuesta: ${response.body}");
      return [];
    }

    var data = jsonDecode(response.body);

    var resultados = data['teams'] as List? ?? [];

    if (resultados.isEmpty) {
      print("La API no encontro ningun equipo con ese nombre.");
    }

    List<Equipo> equipos = [];
    for (var item in resultados) {
      equipos.add(Equipo.fromApi(item));
    }
    return equipos;
  }

  //  VER PARTIDOS DE UN EQUIPO 
  static Future<List<String>> obtenerPartidos(int apiIdEquipo, {int cantidad = 5}) async {
    var url = Uri(
      scheme: "https",
      host: "api.football-data.org",
      path: "/v4/teams/$apiIdEquipo/matches",
      queryParameters: {
        "limit": cantidad.toString(),
      },
    );

    var response = await http.get(url, headers: _getHeaders());

    if (response.statusCode != 200) {
      print("Error al obtener partidos: ${response.statusCode}");
      return [];
    }

    var data    = jsonDecode(response.body);
    var matches = data['matches'] as List? ?? [];

    List<String> partidos = [];
    for (var match in matches) {
      String local     = match['homeTeam']?['name'] ?? "?";
      String visitante = match['awayTeam']?['name'] ?? "?";

      // El marcador está en score.fullTime.home y score.fullTime.away
      var fullTime        = match['score']?['fullTime'];
      int? golesLocal     = fullTime?['home'];
      int? golesVisitante = fullTime?['away'];

      // La fecha viene en UTC: "2024-10-05T19:00:00Z" → solo los primeros 10 chars
      String fecha  = (match['utcDate'] ?? "").toString().substring(0, 10);
      String estado = match['status'] ?? "?";

      String resultado = (golesLocal != null && golesVisitante != null)
          ? "$golesLocal - $golesVisitante"
          : "Por jugar";

      partidos.add("[$fecha]  $local  vs  $visitante  ->  $resultado  ($estado)");
    }

    return partidos;
  }

  Future<int?> guardarEnBD() async {
    MySqlConnection conn = await DataBase.obtenerConexion();

    var existente = await conn.query(
      "SELECT idequipo FROM equipos WHERE api_id = ?",
      [apiId],
    );

    if (existente.isNotEmpty) {
      await conn.close();
      return existente.first['idequipo'] as int;
    }

    var resultado = await conn.query(
      "INSERT INTO equipos (api_id, nombre, pais, fundado, estadio) VALUES (?, ?, ?, ?, ?)",
      [apiId, nombre, pais, fundado, estadio],
    );
    await conn.close();
    return resultado.insertId;
  }

  @override
  String toString() {
    return """
  Equipo: $nombre
     Pais:     ${pais    ?? "Desconocido"}
     Fundado:  ${fundado ?? "Desconocido"}
     Estadio:  ${estadio ?? "Desconocido"}""";
  }
}