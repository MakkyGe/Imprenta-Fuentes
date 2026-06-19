import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../datasources/user_firestore_datasource.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserFirestoreDatasource datasource;

  UserProfileRepositoryImpl({
    required this.datasource,
  });

  
  String _cleanRut(String rut) {
    final clean = rut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
    if (clean.length < 2) return clean;
    final body = clean.substring(0, clean.length - 1);
    final dv = clean.substring(clean.length - 1);
    return '$body-$dv';
  }

  @override
  Future<int> getActiveAdminsCount() async {
    return await datasource.getActiveAdminsCount(); 
  }

  @override
  Future<void> createUserProfile(
    UserProfile userProfile,
    String creatorUserId,
  ) async {
    final now = DateTime.now();

    final profile = UserProfile(
      id: userProfile.id,
      rut: _cleanRut(userProfile.rut),
      nombre: userProfile.nombre.trim(),
      correo: userProfile.correo.trim().toLowerCase(),
      cargo: userProfile.cargo,
      rol: userProfile.rol,
      sueldoBase: userProfile.sueldoBase,
      password: userProfile.password,
      isActive: true,
      isDeleted: false,
      fechaCreacion: now,
      creadoPorUserId: creatorUserId,
      fechaUltimaModificacion: null,
      modificadoPorUserId: null,
    );

    
    await datasource.saveProfile(profile);
  }

  @override
  Future<void> editUserProfile(
    UserProfile userProfile,
    String modifierUserId,
  ) async {
    final updatedProfile = UserProfile(
      id: userProfile.id,
      rut: _cleanRut(userProfile.rut),
      nombre: userProfile.nombre.trim(),
      correo: userProfile.correo.trim().toLowerCase(),
      cargo: userProfile.cargo,
      rol: userProfile.rol,
      sueldoBase: userProfile.sueldoBase,
      password: userProfile.password,
      isActive: userProfile.isActive,
      isDeleted: userProfile.isDeleted,
      fechaCreacion: userProfile.fechaCreacion,
      creadoPorUserId: userProfile.creadoPorUserId,
      fechaUltimaModificacion: DateTime.now(),
      modificadoPorUserId: modifierUserId,
    );

    await datasource.saveProfile(updatedProfile);
  }

  @override
  Future<void> deactivateUserProfile(
    String rut,
    String modifierUserId,
  ) async {
    final profile = await datasource.getProfileByRut(_cleanRut(rut));

    if (profile != null) {
      final deactivated = UserProfile(
        id: profile.id,
        rut: profile.rut,
        nombre: profile.nombre,
        correo: profile.correo,
        cargo: profile.cargo,
        rol: profile.rol,
        sueldoBase: profile.sueldoBase,
        password: profile.password,
        isActive: false,
        isDeleted: profile.isDeleted,
        fechaCreacion: profile.fechaCreacion,
        creadoPorUserId: profile.creadoPorUserId,
        fechaUltimaModificacion: DateTime.now(),
        modificadoPorUserId: modifierUserId,
      );

      await datasource.saveProfile(deactivated);
    }
  }

  @override
  Future<void> deleteUserProfile(
    String rut,
    String adminRut,
  ) async {
    await datasource.deleteProfile(_cleanRut(rut));
  }

  @override
  Future<UserProfile?> getProfileByRut(String rut) async {
    return await datasource.getProfileByRut(_cleanRut(rut));
  }

  @override
  Future<UserProfile?> getProfileByEmail(String email) async {
    return await datasource.getProfileByEmail(email.trim().toLowerCase());
  }

  @override
  Future<List<UserProfile>> getUsersProfile() async {
    return await datasource.getAllProfiles();
  }

  @override
  Future<bool> profileExists(String rut) async {
    return await datasource.profileExists(_cleanRut(rut));
  }

  @override
  Future<void> updateUserAvailability(String rut, bool isAvailable) async {
    
    final cleanRut = _cleanRut(rut);
    
    
    await datasource.updateUserAvailability(cleanRut, isAvailable);
  }
}