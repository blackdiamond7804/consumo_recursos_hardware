import '../../domain/entities/ubicacion_entity.dart';
import '../../domain/repositories/ubicacion_repository.dart';
import '../datasources/gps_datasource.dart';
import '../models/ubicacion_model.dart';

class UbicacionRepositoryImpl implements UbicacionRepository {
  final GpsDataSource dataSource;

  UbicacionRepositoryImpl(this.dataSource);

  @override
  Future<UbicacionEntity> getCurrentLocation() async {
    final position = await dataSource.getCurrentPosition();
    return UbicacionModel.fromPosition(
      position.latitude,
      position.longitude,
      "Nueva Ubicación",
    );
  }
}
