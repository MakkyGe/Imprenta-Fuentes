import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/edit_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/deactivate_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/delete_user_profile_usecase.dart';

class UsersViewModel extends ChangeNotifier {
  final UserProfileRepository repository;
  final EditUserProfileUseCase editUseCase;
  final DeactivateUserProfileUseCase deactivateUseCase;
  final DeleteUserProfileUseCase deleteUseCase;

  UsersViewModel({
    required this.repository,
    required this.editUseCase,
    required this.deactivateUseCase,
    required this.deleteUseCase,
  });

  List<UserProfile> _users = [];
  List<UserProfile> get users => _users;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Cargar usuarios activos del sistema (no eliminados lógicamente)
  Future<void> loadUsers() async {
    _isLoading = true;
    notifyListeners();

    try {

      final domainUsers = await repository.getUsersProfile();
      _users = domainUsers;
    } catch (e) {
      debugPrint("🔴 ERROR EN VIEWMODEL LOAD_USERS: $e");
      _users = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> editUser(UserProfile user, String adminRut) async {
    try {
      await editUseCase.execute(user, adminRut);
      await loadUsers();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> deactivateUser(String rut, String adminRut) async {
    try {
      await deactivateUseCase.execute(rut, adminRut);
      await loadUsers();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> deleteUser(String rut, String adminRut) async {
    try {
      await deleteUseCase.execute(rut, adminRut);
      await loadUsers();
      return null;
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }
}