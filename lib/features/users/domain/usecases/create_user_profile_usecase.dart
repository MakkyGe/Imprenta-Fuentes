import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';

class CreateUserProfileUseCase {
  final UserProfileRepository repository;

  CreateUserProfileUseCase(this.repository);

  Future<void> execute(UserProfile userProfile, String adminRut) async {
    // Validación de regla de negocio a nivel de dominio
    if (userProfile.nombre.trim().isEmpty) {
      throw Exception('El nombre del usuario no puede estar vacío.');
    }
    
    final exists = await repository.profileExists(userProfile.rut);
    if (exists) {
      throw Exception('Este RUT ya está registrado');
    }
    
    return await repository.createUserProfile(userProfile, adminRut);
  }
}