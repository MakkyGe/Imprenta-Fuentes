import 'package:flutter/material.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';

class AdminProfileViewModel extends ChangeNotifier {
  final UserProfileRepository repository;

  AdminProfileViewModel({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isEditingMode = false;
  bool get isEditingMode => _isEditingMode;

  UserProfile? _currentProfile;
  UserProfile? get currentProfile => _currentProfile;

  // Busca y recupera un perfil de usuario mediante el repositorio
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
        _isEditingMode = false; // Modo creación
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

  Future<bool> saveProfile(UserProfile profile) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_isEditingMode) {
        await repository.editUserProfile(profile);
      } else {
        await repository.createUserProfile(profile);
      }
      _currentProfile = profile;
      _isEditingMode = true; // Tras guardar uno nuevo, pasa a modo edición
      return true;
    } catch (e) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProfile(String rut) async {
    _isLoading = true;
    notifyListeners();

    try {
      await repository.deleteUserProfile(rut);
      resetForm();
      return true;
    } catch (e) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
