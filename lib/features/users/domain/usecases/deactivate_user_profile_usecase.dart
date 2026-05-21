import '../repositories/user_profile_repository.dart';

class DeactivateUserProfileUseCase {
  final UserProfileRepository repository;

  DeactivateUserProfileUseCase(this.repository);

  Future<void> execute(String rut, String adminRut) async {
    if (rut == adminRut) {
      throw Exception('No puedes desactivar tu propia cuenta de administrador en sesión.');
    }
    
    return await repository.deactivateUserProfile(rut, adminRut);
  }
}