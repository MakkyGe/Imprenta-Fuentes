import 'package:flutter/material.dart';

class LoginViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  
  Future<String?> login(String rut, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners();

    // Simulación de errores comunes
    if (rut.isEmpty) return "El RUT es obligatorio";
    if (password.isEmpty) return "La contraseña es obligatoria";
    if (password.length < 8) return "Credenciales incorrectas o contraseña muy corta";
    
    return null; 
  }

  Future<void> register(String rut, String nombre, String correo, String pass1, String pass2) async {
    // Aquí iría la lógica para guardar el usuario en el futuro
    await Future.delayed(const Duration(seconds: 2));
  }
}