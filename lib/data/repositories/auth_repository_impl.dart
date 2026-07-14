import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<bool> login(String username, String password) async {
    // Simulating network delay
    await Future.delayed(const Duration(seconds: 1));

    if (username == 'admin' && password == 'admin') {
      return true;
    }
    return false;
  }
}
