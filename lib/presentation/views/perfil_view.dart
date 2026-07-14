import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/auth_viewmodel.dart';
import '../viewmodel/ubicacion_viewmodel.dart';
import '../routes/app_routes.dart';

class PerfilView extends StatelessWidget {
  const PerfilView({super.key});

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);
    final ubicacionViewModel = Provider.of<UbicacionViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: authViewModel.isLoggedIn
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildUsuarioCard(authViewModel),
                  const SizedBox(height: 16),
                  _buildResumenUbicacion(ubicacionViewModel),
                  const SizedBox(height: 16),
                  _buildEstadisticas(ubicacionViewModel),
                  const SizedBox(height: 16),
                  _buildAcciones(context, ubicacionViewModel, authViewModel),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'No hay sesión iniciada.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Text('Ingresa con el usuario admin/admin para continuar.'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, AppRoutes.login);
                    },
                    child: const Text('Ir a login'),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildUsuarioCard(AuthViewModel authViewModel) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              child: Text(
                authViewModel.usuario.isNotEmpty
                    ? authViewModel.usuario[0].toUpperCase()
                    : 'U',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authViewModel.usuario,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(authViewModel.correo),
                  const SizedBox(height: 6),
                  Text('Rol: ${authViewModel.rol}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumenUbicacion(UbicacionViewModel viewModel) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen de ubicación',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildResumenFila('Última latitud capturada', viewModel.latitudActual?.toStringAsFixed(6) ?? '-'),
            _buildResumenFila('Última longitud capturada', viewModel.longitudActual?.toStringAsFixed(6) ?? '-'),
            _buildResumenFila('Última búsqueda realizada', viewModel.ultimaBusqueda ?? 'Sin búsquedas'),
            _buildResumenFila(
              'Última actualización',
              viewModel.ultimaActualizacion != null
                  ? viewModel.ultimaActualizacion!.toLocal().toString().split('.').first
                  : 'Nunca',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadisticas(UbicacionViewModel viewModel) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estadísticas de búsquedas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildResumenFila('Número de búsquedas recientes', viewModel.historial.length.toString()),
            _buildResumenFila('Categoría más consultada', viewModel.categoriaMasConsultada),
            _buildResumenFila('Total de lugares encontrados', viewModel.totalLugaresEncontrados.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildAcciones(BuildContext context, UbicacionViewModel viewModel, AuthViewModel authViewModel) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Acciones útiles',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () async {
                await viewModel.actualizarUbicacionActual();
              },
              icon: const Icon(Icons.my_location),
              label: const Text('Actualizar ubicación'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: viewModel.historial.isEmpty ? null : viewModel.limpiarHistorial,
              icon: const Icon(Icons.delete_forever),
              label: const Text('Limpiar historial de búsquedas'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                authViewModel.logout();
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumenFila(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
