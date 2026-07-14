import '../entities/ubicacion_entity.dart';
import '../repositories/ubicacion_repository.dart';

class GetUbicacionUseCase {
  final UbicacionRepository repository;

  GetUbicacionUseCase(this.repository);

  Future<UbicacionEntity> execute() async {
    return await repository.getCurrentLocation();
  }
}
