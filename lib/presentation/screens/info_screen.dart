import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      child: Column(
        children: [
          AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
            title: const Text('Información',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.5
              )
            ),
            centerTitle: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMinimalBlock(
                    title: 'Propósito',
                    content: 'Monitoreo de intensidad lumínica en tiempo real mediante sensor de hardware integrado.',
                    colorScheme: colorScheme,
                  ),
                  const SizedBox(height: 40),
                  _buildMinimalBlock(
                    title: 'Operación',
                    content: 'Captura de valores lux analógicos y conversión a categorías digitales para análisis ambiental.',
                    colorScheme: colorScheme,
                  ),
                  const SizedBox(height: 40),
                  _buildMinimalBlock(
                    title: 'Sistema',
                    content: 'Basado en Flutter. Integración de bajo nivel con drivers de luz ambiente v5.0.0.',
                    colorScheme: colorScheme,
                  ),
                  const SizedBox(height: 80),
                  Text(
                    'v1.0.0',
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onBackground.withOpacity(0.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalBlock({
    required String title,
    required String content,
    required ColorScheme colorScheme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: colorScheme.onBackground.withOpacity(0.3),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          content,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: colorScheme.onBackground.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}
