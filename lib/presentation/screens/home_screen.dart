import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import '../../domain/models/light_level.dart';
import '../providers/light_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LightProvider>(
      builder: (context, lightProvider, child) {
        final lightLevel = lightProvider.lightLevel;
        final theme = Theme.of(context);

        if (!lightProvider.isAvailable) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.sensors_off_rounded, size: 80, color: theme.colorScheme.error),
                const SizedBox(height: 16),
                const Text(
                  'Sensor no disponible',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        }

        // Dynamic background colors based on lux
        final bgColor = _getDynamicBgColor(lightProvider.lux);
        final accentColor = _getDynamicAccentColor(lightProvider.lux);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [bgColor, bgColor.withOpacity(0.7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
                child: Column(
                  children: [
                    const SizedBox(height: 60), // Space for transparent AppBar

                    // Main Gauge Container with Glassmorphism
                    _buildGlassContainer(
                      child: Column(
                        children: [
                          const Text(
                            'INTENSIDAD ACTUAL',
                            style: TextStyle(
                              letterSpacing: 2,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildModernGauge(lightProvider.lux, accentColor),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Quick Progress Bar
                    _buildGlassContainer(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Escala Relativa',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${(lightProvider.lux / 2000 * 100).clamp(0, 100).toStringAsFixed(0)}%',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: (lightProvider.lux / 2000).clamp(0.0, 1.0),
                              minHeight: 12,
                              backgroundColor: Colors.white.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Status Information Card
                    _buildStatusCard(lightLevel, accentColor),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGlassContainer({required Widget child, EdgeInsets? padding}) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 1,
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: padding ?? const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildModernGauge(double lux, Color accentColor) {
    return SizedBox(
      height: 280,
      child: SfRadialGauge(
        axes: <RadialAxis>[
          RadialAxis(
            minimum: 0,
            maximum: 2000,
            showLabels: false,
            showTicks: false,
            axisLineStyle: const AxisLineStyle(
              thickness: 0.15,
              cornerStyle: CornerStyle.bothCurve,
              color: Colors.white10,
              thicknessUnit: GaugeSizeUnit.factor,
            ),
            pointers: <GaugePointer>[
              RangePointer(
                value: lux.clamp(0, 2000),
                width: 0.15,
                sizeUnit: GaugeSizeUnit.factor,
                cornerStyle: CornerStyle.bothCurve,
                gradient: SweepGradient(
                  colors: <Color>[accentColor.withOpacity(0.5), accentColor],
                  stops: const <double>[0.25, 0.75],
                ),
                enableAnimation: true,
                animationDuration: 1500,
              ),
              MarkerPointer(
                value: lux.clamp(0, 2000),
                markerType: MarkerType.circle,
                color: Colors.white,
                markerWidth: 20,
                markerHeight: 20,
                enableAnimation: true,
                animationDuration: 1500,
              )
            ],
            annotations: <GaugeAnnotation>[
              GaugeAnnotation(
                positionFactor: 0.1,
                widget: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lux.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'LUX',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white54,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatusCard(LightLevel lightLevel, Color accentColor) {
    return _buildGlassContainer(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getStatusIcon(lightLevel.status),
              color: accentColor,
              size: 32,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lightLevel.statusText.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lightLevel.recommendation,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getDynamicBgColor(double lux) {
    if (lux < 20) return const Color(0xFF0F1020); // Deep night
    if (lux < 200) return const Color(0xFF1A1C30); // Dim room
    if (lux < 1000) return const Color(0xFF2C3E50); // Day/Cloudy
    return const Color(0xFF34495E); // Bright day
  }

  Color _getDynamicAccentColor(double lux) {
    if (lux < 20) return Colors.indigoAccent;
    if (lux < 1000) return Colors.tealAccent;
    return Colors.amberAccent;
  }

  IconData _getStatusIcon(LightStatus status) {
    switch (status) {
      case LightStatus.oscuro:
        return Icons.nights_stay_rounded;
      case LightStatus.normal:
        return Icons.wb_cloudy_rounded;
      case LightStatus.muyIluminado:
        return Icons.wb_sunny_rounded;
    }
  }
}
