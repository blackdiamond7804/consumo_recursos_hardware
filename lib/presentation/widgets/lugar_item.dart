import 'package:flutter/material.dart';
import '../../domain/entities/lugar_entidad.dart';

class LugarItem extends StatelessWidget {
  final LugarEntidad lugar;
  final VoidCallback? onTap;

  const LugarItem({super.key, required this.lugar, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.location_on, color: Colors.green),
        title: Text(lugar.nombre),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lugar.descripcion, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text('Categoria: ${lugar.categoria.isNotEmpty ? lugar.categoria : 'Sin categoria'}'),
            Text('Lat: ${lugar.latitud.toStringAsFixed(6)}, Lng: ${lugar.longitud.toStringAsFixed(6)}'),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
