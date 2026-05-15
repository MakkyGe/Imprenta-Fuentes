import 'package:flutter/material.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository authRepository;

  LoginViewModel({required this.authRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserEntity? _currentUser;
  UserEntity? get currentUser => _currentUser;

  
  Future<String?> login(String rut, String password) async {
    if (rut.isEmpty) return "El RUT es obligatorio";
    if (password.isEmpty) return "La contraseña es obligatoria";

    _isLoading = true;
    notifyListeners();

    try {

      final user = await authRepository.login(rut, password);

      
      if (!user.isActive) {
        throw Exception('Su cuenta actualmente se encuentra inactiva');
      }

      
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return null;
      
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      String errorMessage = e.toString().replaceAll('Exception: ', '');
      if (errorMessage.contains('user-not-found')) errorMessage = "Usuario no registrado";
      if (errorMessage.contains('wrong-password')) errorMessage = "Contraseña incorrecta";

      return errorMessage;
    }
  }
}

