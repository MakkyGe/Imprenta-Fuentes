import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';

class CreateUserProfileUseCase {
  final UserProfileRepository repository;

  CreateUserProfileUseCase(this.repository);

  /// Ejecuta la creación del perfil en la base de datos real de Firebase.
  /// [adminRut] actúa como la estampa de auditoría de quién creó el registro.
  Future<void> execute(UserProfile userProfile, String adminRut) async {
    // 1. Validación de regla de negocio a nivel de dominio
    if (userProfile.nombre.trim().isEmpty) {
      throw Exception('El nombre del usuario no puede estar vacío.');
    }
    
    if (userProfile.rut.trim().isEmpty) {
      throw Exception('El RUT del usuario es obligatorio.');
    }

    // 2. Delegar la persistencia al repositorio. 
    // Al pasarle el userProfile (que ya contiene el password dentro en tu RegisterViewModel),
    // el repositorio se encargará de enviarlo al DataSource de Firestore.
    return await repository.createUserProfile(userProfile, adminRut);
  }
}