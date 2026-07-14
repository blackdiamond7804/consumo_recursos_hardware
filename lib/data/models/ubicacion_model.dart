import '../../domain/entities/ubicacion_entity.dart';

class UbicacionModel extends UbicacionEntity {
  UbicacionModel({
    required super.latitud,
    required super.longitud,
    required super.nombre,
    required super.descripcion,
  });

  // Example factory for potential JSON conversion later
  factory UbicacionModel.fromPosition(double lat, double lng, String name) {
    return UbicacionModel(
      latitud: lat,
      longitud: lng,
      nombre: name,
      descripcion: "Lat: $lat, Long: $lng",
    );
  }
}
