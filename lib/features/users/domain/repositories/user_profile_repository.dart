import '../entities/user_profile.dart';

abstract class UserProfileRepository {
  // Promete obtener la lista completa de perfiles de usuario registrados en el sistema
  Future<List<UserProfile>> getUsersProfile(); 

  // Promete crear un nuevo perfil de usuario en el sistema
  Future<void> createUserProfile(UserProfile userProfile, String adminRut);

  // Promete editar los datos permitidos de un perfil existente
  Future<void> editUserProfile(UserProfile userProfile, String adminRut);

  // Promete desactivar el acceso inmediato del usuario mediante su RUT
  Future<void> deactivateUserProfile(String rut, String adminRut);

  // Promete realizar la eliminación (borrado lógico) mediante su RUT
  Future<void> deleteUserProfile(String rut, String adminRut);
}