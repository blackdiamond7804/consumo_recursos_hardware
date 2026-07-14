import 'dart:async';
import 'package:flutter/material.dart';
import 'package:light/light.dart';
import '../../domain/models/light_level.dart';

class LightProvider with ChangeNotifier {
  double _lux = 0;
  late Light _light;
  StreamSubscription? _subscription;
  bool _isAvailable = true;

  double get lux => _lux;
  bool get isAvailable => _isAvailable;

  LightLevel get lightLevel => LightLevel(_lux);

  LightProvider() {
    _initLightSensor();
  }

  Future<void> _initLightSensor() async {
    _light = Light();
    try {
      await _light.requestAuthorization();
      _subscription = _light.lightSensorStream.listen(
        (int luxValue) {
          _lux = luxValue.toDouble();
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Error en el sensor de luz: $error');
          _isAvailable = false;
          notifyListeners();
        },
      );
    } catch (e) {
      debugPrint('No se pudo inicializar el sensor de luz: $e');
      _isAvailable = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
