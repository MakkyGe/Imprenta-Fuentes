import 'package:flutter/material.dart';


import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/create_user_profile_usecase.dart';

class RegisterViewModel extends ChangeNotifier {
  final CreateUserProfileUseCase createUserProfileUseCase;

  RegisterViewModel({required this.createUserProfileUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  
  Future<String?> registerUser({
    required String rut,
    required String nombre,
    required String correo,
    required String cargo,
    required String rol,
    required double sueldoBase,
    required String adminRut, 
    required String password,          
    required String confirmPassword,  
  }) async {
   
    if (password != confirmPassword) {
      return 'Las contraseñas ingresadas no coinciden.';
    }
    if (password.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }

    _isLoading = true;
    notifyListeners();

    try {
      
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
        sueldoBase: sueldoBase,
       
      );

      
      await createUserProfileUseCase.execute(newProfile, password, adminRut);

      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      
      return e.toString().replaceAll('Exception: ', '');
    }
  }
}