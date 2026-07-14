import 'dart:convert';

import 'package:http/http.dart' as http;

class NominatimFuente {
  final http.Client client;

  NominatimFuente([http.Client? client]) : client = client ?? http.Client();

  Future<List<Map<String, dynamic>>> buscarLugares(
    String consulta, {
    double? latitud,
    double? longitud,
  }) async {
    final baseParameters = {
      'format': 'json',
      'q': consulta,
      'limit': '20',
      'addressdetails': '1',
      'extratags': '1',
    };

    if (latitud != null && longitud != null) {
      final deltas = [0.01, 0.03, 0.07, 0.12, 0.2, 0.4];
      for (final delta in deltas) {
        final queryParameters = {
          ...baseParameters,
          'lat': latitud.toString(),
          'lon': longitud.toString(),
          'bounded': '1',
          'viewbox': _crearViewbox(latitud, longitud, delta),
        };

        final resultados = await _realizarConsulta(queryParameters);
        if (resultados.isNotEmpty) {
          return resultados;
        }
      }

      // Fallback: usar sesgo de ubicación sin una caja rígida si no hay resultados.
      final queryParameters = {
        ...baseParameters,
        'lat': latitud.toString(),
        'lon': longitud.toString(),
      };
      return await _realizarConsulta(queryParameters);
    }

    final uri = Uri.parse('https://nominatim.openstreetmap.org/search').replace(
      queryParameters: baseParameters,
    );
    return await _ejecutarUri(uri);
  }

  Future<List<Map<String, dynamic>>> _realizarConsulta(
      Map<String, String> queryParameters) async {
    final uri = Uri.parse('https://nominatim.openstreetmap.org/search').replace(
      queryParameters: queryParameters,
    );
    return await _ejecutarUri(uri);
  }

  Future<List<Map<String, dynamic>>> _ejecutarUri(Uri uri) async {
    final response = await client.get(uri, headers: {
      'User-Agent': 'FlutterAppPryExamenParcial2_Unique_Agent_v2',
      'Accept': 'application/json',
    });

    if (response.statusCode != 200) {
      throw Exception('Error en Nominatim: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    if (data is! List) {
      throw Exception('Respuesta inesperada de Nominatim');
    }

    return data.cast<Map<String, dynamic>>();
  }

  String _crearViewbox(double latitud, double longitud, double delta) {
    final latMin = latitud - delta;
    final latMax = latitud + delta;
    final lonMin = longitud - delta;
    final lonMax = longitud + delta;
    return '$lonMin,$latMax,$lonMax,$latMin';
  }
}
