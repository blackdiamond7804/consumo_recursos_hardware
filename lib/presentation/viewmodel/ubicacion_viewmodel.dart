import 'package:flutter/material.dart';

import '../../domain/entities/ubicacion_entity.dart';
import '../../domain/entities/lugar_entidad.dart';
import '../../domain/usecases/get_ubicacion_usecase.dart';
import '../../domain/usecases/buscar_lugares_caso_uso.dart';

class UbicacionViewModel extends ChangeNotifier {
  final GetUbicacionUseCase getUbicacionUseCase;
  final BuscarLugaresCasoUso buscarLugaresCasoUso;

  final List<UbicacionEntity> _ubicaciones = [];
  final List<LugarEntidad> _resultados = [];
  final List<LugarEntidad> _historial = [];

  String _consulta = '';
  String _filtroNombre = '';
  String _categoriaSeleccionada = '';
  bool _cargando = false;
  String? _mensajeError;
  double? _latitudActual;
  double? _longitudActual;
  DateTime? _ultimaActualizacion;
  String? _ultimaBusqueda;
  final Map<String, int> _categoriaContador = {};
  int _totalLugaresEncontrados = 0;
  LugarEntidad? _lugarSeleccionado;

  UbicacionViewModel(this.getUbicacionUseCase, this.buscarLugaresCasoUso);

  List<UbicacionEntity> get ubicaciones => _ubicaciones;
  List<LugarEntidad> get resultadosFiltrados {
    if (_filtroNombre.isEmpty) {
      return List.unmodifiable(_resultados);
    }
    final filtro = _filtroNombre.toLowerCase();
    return _resultados.where((lugar) {
      return lugar.nombre.toLowerCase().contains(filtro) ||
          lugar.descripcion.toLowerCase().contains(filtro) ||
          lugar.categoria.toLowerCase().contains(filtro);
    }).toList();
  }

  List<LugarEntidad> get historial => List.unmodifiable(_historial);
  String get consulta => _consulta;
  String get categoriaSeleccionada => _categoriaSeleccionada;
  bool get cargando => _cargando;
  String? get mensajeError => _mensajeError;
  double? get latitudActual => _latitudActual;
  double? get longitudActual => _longitudActual;
  DateTime? get ultimaActualizacion => _ultimaActualizacion;
  String? get ultimaBusqueda => _ultimaBusqueda;
  int get totalLugaresEncontrados => _totalLugaresEncontrados;
  String get categoriaMasConsultada {
    if (_categoriaContador.isEmpty) return 'Ninguna';
    return _categoriaContador.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }
  LugarEntidad? get lugarSeleccionado => _lugarSeleccionado;

  bool get tieneCoordenadas => _latitudActual != null && _longitudActual != null;

  Future<void> actualizarUbicacionActual() async {
    try {
      final ubicacion = await getUbicacionUseCase.execute();
      _latitudActual = ubicacion.latitud;
      _longitudActual = ubicacion.longitud;
      _ultimaActualizacion = DateTime.now();
      notifyListeners();
    } catch (_) {
      _mensajeError = 'No se pudo obtener la ubicación actual';
      notifyListeners();
    }
  }

  Future<void> capturarUbicacion(BuildContext context) async {
    try {
      final ubicacion = await getUbicacionUseCase.execute();
      _latitudActual = ubicacion.latitud;
      _longitudActual = ubicacion.longitud;
      _ultimaActualizacion = DateTime.now();

      final updatedUbicacion = UbicacionEntity(
        latitud: ubicacion.latitud,
        longitud: ubicacion.longitud,
        nombre: 'Ubicacion ${_ubicaciones.length + 1}',
        descripcion: ubicacion.descripcion,
      );

      _ubicaciones.add(updatedUbicacion);
      notifyListeners();
      _showSnackBar(context, 'Ubicación guardada con éxito');
    } catch (e) {
      _showSnackBar(context, 'Error: ${e.toString()}');
    }
  }

  Future<void> buscarLugares(String consulta) async {
    _consulta = consulta.trim();
    _cargando = true;
    _mensajeError = null;
    notifyListeners();

    if (!tieneCoordenadas) {
      await actualizarUbicacionActual();
      if (!tieneCoordenadas) {
        _mensajeError = 'No se pudo obtener ubicación para buscar cerca de usted';
        _cargando = false;
        notifyListeners();
        return;
      }
    }

    try {
      _ultimaBusqueda = _consulta.isEmpty ? _categoriaSeleccionada : _consulta;
      final resultados = await buscarLugaresCasoUso.execute(
        _consulta,
        _categoriaSeleccionada,
        latitud: _latitudActual,
        longitud: _longitudActual,
      );
      _resultados
        ..clear()
        ..addAll(resultados);
      _totalLugaresEncontrados += resultados.length;
      if (_categoriaSeleccionada.isNotEmpty) {
        _categoriaContador[_categoriaSeleccionada] =
            (_categoriaContador[_categoriaSeleccionada] ?? 0) + 1;
      }
      _ultimaActualizacion = DateTime.now();

      if (_resultados.isEmpty) {
        _mensajeError = 'No se encontraron lugares cercanos para esta búsqueda';
      }
    } catch (e) {
      _mensajeError = 'Error al buscar lugares: ${e.toString()}';
    }

    _cargando = false;
    notifyListeners();
  }

  void seleccionarCategoria(String categoria) {
    if (_categoriaSeleccionada == categoria) {
      _categoriaSeleccionada = '';
    } else {
      _categoriaSeleccionada = categoria;
    }
    notifyListeners();
    if (_consulta.isNotEmpty) {
      buscarLugares(_consulta);
    }
  }

  void filtrarResultados(String texto) {
    _filtroNombre = texto.trim();
    notifyListeners();
  }

  void seleccionarLugar(LugarEntidad lugar) {
    _lugarSeleccionado = lugar;
    guardarHistorial(lugar);
    notifyListeners();
  }

  void guardarHistorial(LugarEntidad lugar) {
    _historial.removeWhere((item) => item.id == lugar.id);
    _historial.insert(0, lugar);
    if (_historial.length > 10) {
      _historial.removeLast();
    }
    notifyListeners();
  }

  void limpiarHistorial() {
    _historial.clear();
    notifyListeners();
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
