import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/auth/domain/usecases/send_password_reset_usecase.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository authRepository;
  final SendPasswordResetUseCase sendPasswordResetUseCase;

  LoginViewModel({
    required this.authRepository, 
    required this.sendPasswordResetUseCase,
  });

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserEntity? _currentUser;
  UserEntity? get currentUser => _currentUser;

  String _formatRut(String rawRut) {
    String clean = rawRut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
    if (clean.length < 2) return clean;
    
    String body = clean.substring(0, clean.length - 1);
    String dv = clean.substring(clean.length - 1);
    return '$body-$dv';
  }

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
      final formattedRut = _formatRut(rut);
      
      final userDoc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(formattedRut)
          .get();

      if (!userDoc.exists) {
        _isLoading = false;
        notifyListeners();
        return "Usuario no registrado";
      }

      final String? rawEmail = userDoc.data()?['correo'];
      if (rawEmail == null || rawEmail.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return "El usuario no posee un correo válido asignado";
      }

      final String realEmail = rawEmail.trim();
      

      final user = await authRepository.login(realEmail, password);
      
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
      if (errorMessage.contains('user-not-found') || errorMessage.contains('invalid-credential')) {
        errorMessage = "Usuario o contraseña incorrectos";
      }
      if (errorMessage.contains('wrong-password')) errorMessage = "Contraseña incorrecta";

      return errorMessage;
    }
  }

  Future<bool> recoverPassword(String rut) async {
    if (rut.trim().isEmpty) return false;
    
    _isLoading = true;
    notifyListeners();

    try {
      final formattedRut = _formatRut(rut);

      final userDoc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(formattedRut)
          .get();

      if (!userDoc.exists) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final String? realEmail = userDoc.data()?['correo'];
      if (realEmail == null || realEmail.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await sendPasswordResetUseCase.call(realEmail.trim());
      
      _isLoading = false;
      notifyListeners();
      return true; 
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint("Error real en SendPasswordReset: $e");
      return false; 
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    _currentUser = null;
    notifyListeners();
  }
}