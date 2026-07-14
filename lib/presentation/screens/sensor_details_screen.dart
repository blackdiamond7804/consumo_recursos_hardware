import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/light_provider.dart';
import '../../domain/models/light_level.dart';

class SensorDetailsScreen extends StatelessWidget {
  const SensorDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LightProvider>(
      builder: (context, lightProvider, child) {
        final lightLevel = lightProvider.lightLevel;
        final isAvailable = lightProvider.isAvailable;
        final bgColor = _getDynamicBgColor(lightProvider.lux);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [bgColor, bgColor.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50),
                  _buildSectionHeader('Hardware'),
                  _buildGlassCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isAvailable ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isAvailable ? Icons.memory_rounded : Icons.warning_amber_rounded,
                            color: isAvailable ? Colors.greenAccent : Colors.redAccent,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sensor de Luz Ambiente',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              isAvailable ? 'Sistema: Operativo' : 'Sistema: No detectado',
                              style: const TextStyle(color: Colors.white60, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildSectionHeader('Métricas Técnicas'),
                  _buildGlassCard(
                    child: Column(
                      children: [
                        _buildMetricRow('Lectura Cruda', '${lightLevel.lux.toStringAsFixed(2)} lx'),
                        const Divider(color: Colors.white10, height: 24),
                        _buildMetricRow('Nivel de Confianza', 'Alta'),
                        const Divider(color: Colors.white10, height: 24),
                        _buildMetricRow('Categoría', lightLevel.statusText),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildSectionHeader('Guía de Referencia (Lux)'),
                  _buildGlassCard(
                    child: const Column(
                      children: [
                        _ReferenceItem(label: 'Penumbra Profunda', range: '0 - 5', icon: Icons.dark_mode_rounded),
                        _ReferenceItem(label: 'Iluminación Interior', range: '100 - 300', icon: Icons.lightbulb_outline_rounded),
                        _ReferenceItem(label: 'Entorno de Oficina', range: '300 - 500', icon: Icons.desktop_windows_rounded),
                        _ReferenceItem(label: 'Luz de Día (Sombra)', range: '1,000 - 2,000', icon: Icons.cloud_rounded),
                        _ReferenceItem(label: 'Luz Solar Directa', range: '10,000+', icon: Icons.wb_sunny_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 15)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Color _getDynamicBgColor(double lux) {
    if (lux < 20) return const Color(0xFF0F1020);
    if (lux < 200) return const Color(0xFF1A1C30);
    if (lux < 1000) return const Color(0xFF2C3E50);
    return const Color(0xFF34495E);
  }
}

class _ReferenceItem extends StatelessWidget {
  final String label;
  final String range;
  final IconData icon;

  const _ReferenceItem({required this.label, required this.range, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigoAccent.withOpacity(0.7), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          ),
          Text(range, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }
}
