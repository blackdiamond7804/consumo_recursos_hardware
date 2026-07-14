import 'dart:math';

import '../../domain/entities/lugar_entidad.dart';
import '../../domain/repositories/lugar_repositorio.dart';
import '../datasources/nominatim_fuente.dart';
import '../models/lugar_modelo.dart';

class LugarRepositorioImpl implements LugarRepositorio {
  final NominatimFuente fuente;

  LugarRepositorioImpl(this.fuente);

  @override
  Future<List<LugarEntidad>> buscarLugares(
    String consulta,
    String? categoria, {
    double? latitud,
    double? longitud,
  }) async {
    final busqueda = consulta.trim().isEmpty
        ? (categoria?.trim() ?? '')
        : categoria?.trim().isEmpty == true
            ? consulta
            : '$consulta ${categoria!.trim()}';

    if (busqueda.trim().isEmpty) {
      return [];
    }

    final raw = await fuente.buscarLugares(
      busqueda,
      latitud: latitud,
      longitud: longitud,
    );
    final lugares = raw.map(LugarModelo.desdeJson).toList();

    if (latitud != null && longitud != null) {
      lugares.sort((a, b) {
        final distanciaA = _distancia(latitud, longitud, a.latitud, a.longitud);
        final distanciaB = _distancia(latitud, longitud, b.latitud, b.longitud);
        return distanciaA.compareTo(distanciaB);
      });
    }

    if (categoria != null && categoria.trim().isNotEmpty) {
      final filtro = categoria.toLowerCase();
      return lugares
          .where((lugar) => lugar.categoria.toLowerCase().contains(filtro))
          .toList();
    }

    return lugares;
  }

  double _distancia(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const radioTierra = 6371e3;
    final phi1 = lat1 * pi / 180;
    final phi2 = lat2 * pi / 180;
    final deltaPhi = (lat2 - lat1) * pi / 180;
    final deltaLambda = (lon2 - lon1) * pi / 180;

    final a = sin(deltaPhi / 2) * sin(deltaPhi / 2) +
        cos(phi1) * cos(phi2) * sin(deltaLambda / 2) * sin(deltaLambda / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return radioTierra * c;
  }
}
