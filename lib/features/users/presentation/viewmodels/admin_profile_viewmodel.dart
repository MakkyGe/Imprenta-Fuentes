import 'package:flutter/material.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../../../auth/data/datasources/auth_firebase_datasource.dart';

class AdminProfileViewModel extends ChangeNotifier {
  final UserProfileRepository repository;
  final AuthFirebaseDatasource authDatasource;

  AdminProfileViewModel({
    required this.repository,
    required this.authDatasource,
  });

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isEditingMode = false;
  bool get isEditingMode => _isEditingMode;

  UserProfile? _currentProfile;
  UserProfile? get currentProfile => _currentProfile;

  Future<UserProfile?> searchProfileLocal(String rut) async {
    _isLoading = true;
    notifyListeners();
    try {
      final profile = await repository.getProfileByRut(rut);
      if (profile != null) {
        _currentProfile = profile;
        _isEditingMode = true;
      } else {
        _currentProfile = null;
        _isEditingMode = false;
      }
      return profile;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetForm() {
    _currentProfile = null;
    _isEditingMode = false;
    notifyListeners();
  }

  Future<bool> saveProfile(UserProfile profile, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      if (_isEditingMode) {
        await repository.editUserProfile(profile, password);
      } else {
        await repository.createUserProfile(profile, password);
        await authDatasource.register(profile.rut, password, profile.rol);
      }
      
      // ACTUALIZACIÓN DE ESTADO: 
      // Asignamos el perfil guardado y cambiamos a modo edición 
      // para que la UI sepa que ahora estamos editando el perfil que acabamos de crear.
      _currentProfile = profile;
      _isEditingMode = true;
      
      return true;
    } catch (e) {
      debugPrint("Error al guardar: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners(); // Esto le dice a la UI: "Refresca todo ahora"
    }
  }

  Future<bool> deleteProfile(String rut) async {
    _isLoading = true;
    notifyListeners();
    try {
      await repository.deleteUserProfile(rut, 'admin_id');
      resetForm(); // Esto limpia los campos y pone _isEditingMode = false
      return true;
    } catch (e) {
      debugPrint("Error al eliminar: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}