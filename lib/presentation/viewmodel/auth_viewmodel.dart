import 'package:flutter/material.dart';
import '../../domain/usecases/login_usecase.dart';

class AuthViewModel extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoggedIn = false;
  String? _usuario;
  String? _rol;

  AuthViewModel(this.loginUseCase);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _isLoggedIn;
  String get usuario => _usuario ?? 'Invitado';
  String get correo => _usuario != null ? '$_usuario@ejemplo.com' : 'invitado@ejemplo.com';
  String get rol => _rol ?? 'Usuario';

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await loginUseCase.execute(username, password);
      if (!success) {
        _errorMessage = 'Credenciales incorrectas';
      } else {
        _isLoggedIn = true;
        _usuario = username;
        _rol = username.toLowerCase() == 'admin' ? 'Administrador' : 'Usuario';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _isLoggedIn = false;
    _usuario = null;
    _rol = null;
    _errorMessage = null;
    notifyListeners();
  }
}
