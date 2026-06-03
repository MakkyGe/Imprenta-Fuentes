import '../entities/user_profile.dart';

abstract class UserProfileRepository {
  // Obtener todos los perfiles
  Future<List<UserProfile>> getUsersProfile();

  // Crear usuario
  Future<void> createUserProfile(
    UserProfile userProfile,
    String adminRut,
  );

  // Editar usuario
  Future<void> editUserProfile(
    UserProfile userProfile,
    String adminRut,
  );

  // Desactivar usuario
  Future<void> deactivateUserProfile(
    String rut,
    String adminRut,
  );

  // Eliminar usuario (borrado lógico)
  Future<void> deleteUserProfile(
    String rut,
    String adminRut,
  );

  // Buscar usuario por RUT
  Future<UserProfile?> getProfileByRut(String rut);
  Future<int> getActiveAdminsCount();
  
  // Verificar si un perfil existe por RUT (incluso si está inactivo)
  Future<bool> profileExists(String rut);
  Future<void> updateUserAvailability(String rut, bool isAvailable);
}