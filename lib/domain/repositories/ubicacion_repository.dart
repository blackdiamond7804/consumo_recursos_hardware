import '../entities/ubicacion_entity.dart';

abstract class UbicacionRepository {
  Future<UbicacionEntity> getCurrentLocation();
}
