import 'package:flutter/material.dart';

// Importaciones absolutas basadas en la estructura real de tu proyecto
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/create_user_profile_usecase.dart';

class RegisterViewModel extends ChangeNotifier {
  final CreateUserProfileUseCase createUserProfileUseCase;

  RegisterViewModel({required this.createUserProfileUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Método para registrar un nuevo perfil con auditoría automática y contraseña real
  Future<String?> registerUser({
    required String rut,
    required String nombre,
    required String correo,
    required String cargo,
    required String rol,
    required String adminRut, 
    required String password,          
    required String confirmPassword,  
  }) async {
    // Validaciones lógicas iniciales
    if (password != confirmPassword) {
      return 'Las contraseñas ingresadas no coinciden.';
    }
    if (password.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Creamos la entidad base limpia aplicando .trim() al RUT, nombre, correo y agregando la clave
      final newProfile = UserProfile(
        rut: rut.trim(), 
        nombre: nombre.trim(),
        correo: correo.trim(),
        cargo: cargo,
        rol: rol,
        isActive: true,
        isDeleted: false,
        fechaCreacion: DateTime.now(),
        creadoPorUserId: adminRut,
        password: password, 
      );

      // Ejecutamos el caso de uso
      await createUserProfileUseCase.execute(newProfile, password, adminRut);

      _isLoading = false;
      notifyListeners();
      return null; // Éxito
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      // Retornamos el mensaje de error limpio sin el prefijo "Exception: "
      return e.toString().replaceAll('Exception: ', '');
    }
  }
}