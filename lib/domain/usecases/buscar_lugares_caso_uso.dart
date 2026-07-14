import '../entities/lugar_entidad.dart';
import '../repositories/lugar_repositorio.dart';

class BuscarLugaresCasoUso {
  final LugarRepositorio repositorio;

  BuscarLugaresCasoUso(this.repositorio);

  Future<List<LugarEntidad>> execute(
    String consulta,
    String? categoria, {
    double? latitud,
    double? longitud,
  }) {
    return repositorio.buscarLugares(
      consulta,
      categoria,
      latitud: latitud,
      longitud: longitud,
    );
  }
}
