import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../viewmodel/ubicacion_viewmodel.dart';
import '../widgets/lugar_item.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<UbicacionViewModel>(context, listen: false);
      viewModel.actualizarUbicacionActual();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<UbicacionViewModel>(context);
    final lat = viewModel.latitudActual ?? 20.0;
    final lng = viewModel.longitudActual ?? -99.0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de búsquedas'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Lat: ${viewModel.latitudActual?.toStringAsFixed(6) ?? '-'}'),
                Text('Lng: ${viewModel.longitudActual?.toStringAsFixed(6) ?? '-'}'),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              flex: 2,
              child: Card(
                elevation: 2,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(lat, lng),
                    initialZoom: 10,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName: 'com.example.pry_examenparcial2',
                    ),
                    MarkerLayer(
                      markers: [
                        if (viewModel.tieneCoordenadas)
                          Marker(
                            point: LatLng(lat, lng),
                            width: 35,
                            height: 35,
                            child: const Icon(
                              Icons.place,
                              color: Colors.blue,
                              size: 32,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Historial de búsquedas recientes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              flex: 3,
              child: viewModel.historial.isEmpty
                  ? const Center(child: Text('Aún no hay búsquedas en el historial.'))
                  : ListView.builder(
                      itemCount: viewModel.historial.length,
                      itemBuilder: (context, index) {
                        final lugar = viewModel.historial[index];
                        return LugarItem(
                          lugar: lugar,
                          onTap: () {},
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
