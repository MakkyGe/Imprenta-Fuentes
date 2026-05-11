import '../entities/user_profile.dart';

abstract class UserProfileRepository {
  // Promete crear un nuevo perfil de usuario en el sistema
  Future<void> createUserProfile(UserProfile userProfile);

  // Promete editar los datos permitidos de un perfil existente
  Future<void> editUserProfile(UserProfile userProfile);

  // Promete desactivar el acceso inmediato del usuario mediante su RUT
  Future<void> deactivateUserProfile(String rut);

  // Promete realizar la eliminación (borrado lógico) mediante su RUT
  Future<void> deleteUserProfile(String rut);

  // Promete buscar y devolver un perfil de usuario usando su RUT
  Future<UserProfile?> getProfileByRut(String rut);
}