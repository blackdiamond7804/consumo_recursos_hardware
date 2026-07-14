import '../../domain/entities/lugar_entidad.dart';

class LugarModelo extends LugarEntidad {
  LugarModelo({
    required super.id,
    required super.nombre,
    required super.descripcion,
    required super.latitud,
    required super.longitud,
    required super.categoria,
    required super.direccion,
  });

  factory LugarModelo.desdeJson(Map<String, dynamic> json) {
    final displayName = json['display_name']?.toString() ?? '';
    final nombre = displayName.split(',').first.trim();
    final tipo = json['type']?.toString() ?? '';
    final clase = json['class']?.toString() ?? '';
    final categoria = tipo.isNotEmpty ? tipo : clase;

    return LugarModelo(
      id: json['place_id']?.toString() ?? '',
      nombre: nombre.isNotEmpty ? nombre : 'Lugar sin nombre',
      descripcion: displayName,
      latitud: double.tryParse(json['lat']?.toString() ?? '') ?? 0.0,
      longitud: double.tryParse(json['lon']?.toString() ?? '') ?? 0.0,
      categoria: categoria,
      direccion: displayName,
    );
  }
}
