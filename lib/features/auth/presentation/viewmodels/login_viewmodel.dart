import 'package:flutter/material.dart';
import '../../domain/repositories/auth_repository.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository authRepository;
  
  // El constructor ahora requiere el repositorio obligatoriamente
  LoginViewModel({required this.authRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Método de login que utiliza el repositorio y maneja las excepciones 
  /// del MockDatasource (como el bloqueo de 15 minutos).
  Future<String?> login(String rut, String password) async {
    // Validaciones rápidas antes de llamar al repositorio
    if (rut.isEmpty) return "El RUT es obligatorio";
    if (password.isEmpty) return "La contraseña es obligatoria";

    _isLoading = true;
    notifyListeners();

    try {
      // Llamada al repositorio (que a su vez llama al MockDatasource)
      await authRepository.login(rut, password);
      
      _isLoading = false;
      notifyListeners();
      return null; // Éxito total
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      
      // Limpiamos el mensaje "Exception: " para mostrar solo el texto al usuario
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  /// Mantenemos el método de registro que tenías para futuras implementaciones
  Future<void> register(String rut, String nombre, String correo, String pass1, String pass2) async {
    _isLoading = true;
    notifyListeners();

    // Simulación de delay de red
    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners();
  }
}