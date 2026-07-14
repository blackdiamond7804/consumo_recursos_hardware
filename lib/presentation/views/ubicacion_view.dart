import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../viewmodel/ubicacion_viewmodel.dart';
import '../widgets/lugar_item.dart';

class UbicacionView extends StatefulWidget {
  const UbicacionView({super.key});

  @override
  State<UbicacionView> createState() => _UbicacionViewState();
}

class _UbicacionViewState extends State<UbicacionView> {
  final TextEditingController _busquedaController = TextEditingController();
  final TextEditingController _filtroController = TextEditingController();
  final MapController _mapController = MapController();

  final Map<String, String> categorias = {
    'restaurant': 'Restaurante',
    'cafe': 'Café',
    'hotel': 'Hotel',
    'hospital': 'Hospital',
    'bank': 'Banco',
    'pharmacy': 'Farmacia',
    'school': 'Escuela',
  };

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
    final centro = LatLng(lat, lng);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar lugares y mapa'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _busquedaController,
                        decoration: const InputDecoration(
                          labelText: 'Buscar lugar',
                          prefixIcon: Icon(Icons.search),
                        ),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (value) {
                          viewModel.buscarLugares(value);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () => viewModel.buscarLugares(_busquedaController.text),
                      child: const Text('Buscar'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _filtroController,
                  decoration: const InputDecoration(
                    labelText: 'Filtrar por nombre o categoria',
                    prefixIcon: Icon(Icons.filter_list),
                  ),
                  onChanged: viewModel.filtrarResultados,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: categorias.entries.map((categoria) {
                      final seleccionado = viewModel.categoriaSeleccionada == categoria.key;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(categoria.value),
                          selected: seleccionado,
                          onSelected: (_) => viewModel.seleccionarCategoria(categoria.key),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Latitud: ${viewModel.latitudActual?.toStringAsFixed(6) ?? '-'}'),
                    Text('Longitud: ${viewModel.longitudActual?.toStringAsFixed(6) ?? '-'}'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: centro,
                initialZoom: 13,
                minZoom: 3,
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
                        width: 40,
                        height: 40,
                        point: LatLng(viewModel.latitudActual!, viewModel.longitudActual!),
                        child: const Icon(
                          Icons.person_pin_circle,
                          color: Colors.blue,
                          size: 36,
                        ),
                      ),
                    ...viewModel.resultadosFiltrados.map(
                      (lugar) => Marker(
                        width: 40,
                        height: 40,
                        point: LatLng(lugar.latitud, lugar.longitud),
                        child: Icon(
                          Icons.location_on,
                          color: viewModel.lugarSeleccionado?.id == lugar.id ? Colors.red : Colors.green,
                          size: viewModel.lugarSeleccionado?.id == lugar.id ? 40 : 32,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: viewModel.cargando
                ? const Center(child: CircularProgressIndicator())
                : viewModel.mensajeError != null
                    ? Center(child: Text(viewModel.mensajeError!))
                    : viewModel.resultadosFiltrados.isEmpty
                        ? const Center(child: Text('No hay resultados. Use la búsqueda para encontrar lugares.'))
                        : ListView.builder(
                            itemCount: viewModel.resultadosFiltrados.length,
                            itemBuilder: (context, index) {
                              final lugar = viewModel.resultadosFiltrados[index];
                              return LugarItem(
                                lugar: lugar,
                                onTap: () {
                                  viewModel.seleccionarLugar(lugar);
                                  _mapController.move(
                                    LatLng(lugar.latitud, lugar.longitud),
                                    15,
                                  );
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => viewModel.capturarUbicacion(context),
        child: const Icon(Icons.my_location),
        tooltip: 'Capturar ubicación actual',
      ),
    );
  }
}
