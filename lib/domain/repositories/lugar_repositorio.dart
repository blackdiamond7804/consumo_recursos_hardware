import '../entities/lugar_entidad.dart';

abstract class LugarRepositorio {
  Future<List<LugarEntidad>> buscarLugares(
    String consulta,
    String? categoria, {
    double? latitud,
    double? longitud,
  });
}
