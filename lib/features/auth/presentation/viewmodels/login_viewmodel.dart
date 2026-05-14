import 'package:flutter/material.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../users/data/datasource/user_profile_mock_datasource.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository authRepository;
  
  LoginViewModel({required this.authRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<String?> login(String rut, String password) async {
    if (rut.isEmpty) return "El RUT es obligatorio";
    if (password.isEmpty) return "La contraseña es obligatoria";

    _isLoading = true;
    notifyListeners();

    try {
      // 1. Validamos credenciales (RUT y Contraseña)
      await authRepository.login(rut, password);
      
      // 2. Buscamos el perfil del usuario para verificar su estado de actividad
      // Usamos el Singleton del Datasource para asegurar que leemos el dato actualizado
      final userProfile = await UserProfileMockDatasource().getUserByRut(rut);

      // 🛡️ VERIFICACIÓN DE CUENTA ACTIVA
      if (userProfile != null && !userProfile.isActive) {
        throw Exception('Su cuenta actualmente se encuentra inactiva');
      }
      
      _isLoading = false;
      notifyListeners();
      return null; // Éxito
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      
      // Retornamos el mensaje de error (ya sea de clave incorrecta o de cuenta inactiva)
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<void> register(String rut, String nombre, String correo, String pass1, String pass2) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 2));
    _isLoading = false;
    notifyListeners();
  }
}