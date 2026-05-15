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

  /// Método de login que utiliza el repositorio y maneja las excepciones
  /// del MockDatasource (como el bloqueo de 15 minutos).
  Future<String?> login(String rut, String password) async {
    if (rut.isEmpty) return "El RUT es obligatorio";
    if (password.isEmpty) return "La contraseña es obligatoria";

    _isLoading = true;
    notifyListeners();

    try {
// 1. Llamada limpia al repositorio (Clean Architecture)
      final user = await authRepository.login(rut, password);

      // 2. VERIFICACIÓN DE CUENTA ACTIVA (RF13 de Sebastián adaptado)
      // Asumimos que la entidad 'user' que devuelve el login ya trae su estado.
      if (user != null && !user.isActive) {
        throw Exception('Su cuenta actualmente se encuentra inactiva');
      }

      // 3. Guardamos el usuario para la navegación por roles 
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return null; // Éxito
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      // Limpiamos el mensaje "Exception: " para mostrar solo el texto al usuario
      return e.toString().replaceAll('Exception: ', '');
    }
  }


