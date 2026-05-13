import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../datasources/user_firestore_datasource.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserFirestoreDatasource datasource;
  UserProfileRepositoryImpl({required this.datasource});

  @override
  Future<void> createUserProfile(UserProfile userProfile) async {
    await datasource.saveProfile(userProfile);
  }

  @override
  Future<void> editUserProfile(UserProfile userProfile) async {
    await datasource.saveProfile(userProfile);
  }

  @override
  Future<void> deactivateUserProfile(String rut) async {
    final profile = await datasource.getProfileByRut(rut);
    if (profile != null) {
      final deactivated = UserProfile(
        rut: profile.rut,
        nombre: profile.nombre,
        correo: profile.correo,
        cargo: profile.cargo,
        rol: profile.rol,
        isActive: false,
        isDeleted: profile.isDeleted,
      );
      await datasource.saveProfile(deactivated);
    }
  }

  @override
  Future<void> deleteUserProfile(String rut) {
    return datasource.deleteProfile(rut);
  }

  @override
  Future<UserProfile?> getProfileByRut(String rut) {
    return datasource.getProfileByRut(rut);
  }
}