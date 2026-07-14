import 'package:flutter/material.dart';
import '../../domain/entities/ubicacion_entity.dart';

class UbicacionItem extends StatelessWidget {
  final UbicacionEntity ubicacion;

  const UbicacionItem({super.key, required this.ubicacion});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(
        child: Icon(Icons.location_on),
      ),
      title: Text(ubicacion.nombre),
      subtitle: Text(ubicacion.descripcion),
      trailing: Text(
        '${ubicacion.latitud.toStringAsFixed(4)}, ${ubicacion.longitud.toStringAsFixed(4)}',
        style: const TextStyle(fontSize: 10, color: Colors.grey),
      ),
    );
  }
}
