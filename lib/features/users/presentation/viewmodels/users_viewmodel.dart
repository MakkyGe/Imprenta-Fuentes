import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/edit_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/deactivate_user_profile_usecase.dart';
import 'package:imprenta_fuentes/features/users/domain/usecases/delete_user_profile_usecase.dart';
// --- AÑADIDO: Caso de uso para crear perfiles ---
import 'package:imprenta_fuentes/features/users/domain/usecases/create_user_profile_usecase.dart';

class UsersViewModel extends ChangeNotifier {
  final UserProfileRepository repository;
  final EditUserProfileUseCase editUseCase;
  final DeactivateUserProfileUseCase deactivateUseCase;
  final DeleteUserProfileUseCase deleteUseCase;
  final CreateUserProfileUseCase createUseCase; // AÑADIDO

  UsersViewModel({
    required this.repository,
    required this.editUseCase,
    required this.deactivateUseCase,
    required this.deleteUseCase,
    required this.createUseCase, // AÑADIDO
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
    } catch (e, stackTrace) {
      debugPrint("🔴 ERROR EN VIEWMODEL LOAD_USERS: $e");
      debugPrint("🚨 DETALLE DEL RASTREO (STACK TRACE): $stackTrace");
      _users = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // AÑADIDO: Método para interactuar con el formulario de creación
  Future<String?> createUser(UserProfile user, String password, String adminRut) async {
    _isLoading = true;
    notifyListeners();
    try {
      await createUseCase.execute(user, password, adminRut);
      await loadUsers(); // Refresca automáticamente la lista tras guardar
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<String?> editUser(UserProfile user, String adminRut) async {
    _isLoading = true;
    notifyListeners();
    try {
      await editUseCase.execute(user, adminRut);
      await loadUsers();
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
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