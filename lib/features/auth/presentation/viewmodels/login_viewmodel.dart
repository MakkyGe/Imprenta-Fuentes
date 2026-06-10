import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/auth/domain/usecases/send_password_reset_usecase.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository authRepository;
  final SendPasswordResetUseCase sendPasswordResetUseCase;

  LoginViewModel({required this.authRepository, 
  required this.sendPasswordResetUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserEntity? _currentUser;
  UserEntity? get currentUser => _currentUser;

  Future<bool> checkAuthState() async {
    _isLoading = true;
    notifyListeners();

    final user = await authRepository.getCurrentUser();
    
    _isLoading = false;
    if (user != null && user.isActive) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    
    notifyListeners();
    return false;
  }
  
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

  Future<bool> recoverPassword(String email) async {
    if (email.trim().isEmpty) {
      return false; 
    }
    
    _isLoading = true;
    notifyListeners();

    try {
      // Llamamos al caso de uso
      await sendPasswordResetUseCase.call(email.trim());
      
      _isLoading = false;
      notifyListeners();
      return true; 
      
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false; 
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    _currentUser = null;
    notifyListeners();
  }
}

