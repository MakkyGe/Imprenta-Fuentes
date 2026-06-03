import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../datasources/user_firestore_datasource.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserFirestoreDatasource datasource;

  UserProfileRepositoryImpl({
    required this.datasource,
  });

  /// Función para limpiar espacios y estandarizar a mayúsculas (por si termina en K),
  /// manteniendo los puntos y guiones para que la UI y Firebase coincidan sin errores.
  String _cleanRut(String rut) {
    return rut.trim().toUpperCase();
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
      rut: _cleanRut(userProfile.rut),
      nombre: userProfile.nombre.trim(),
      correo: userProfile.correo.trim(),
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

    // Envía el usuario limpio directamente al DataSource de Firebase Cloud Firestore
    await datasource.saveProfile(profile);
  }

  @override
  Future<void> editUserProfile(
    UserProfile userProfile,
    String modifierUserId,
  ) async {
    final updatedProfile = UserProfile(
      rut: _cleanRut(userProfile.rut),
      nombre: userProfile.nombre.trim(),
      correo: userProfile.correo.trim(),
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
  Future<List<UserProfile>> getUsersProfile() async {
    return await datasource.getAllProfiles();
  }

  @override
  Future<bool> profileExists(String rut) async {
    // Limpiamos los espacios en blanco de los extremos por seguridad y pasamos directo
    return await datasource.profileExists(rut.trim());
  }
  @override
  Future<void> updateUserAvailability(String rut, bool isAvailable) async {
    // Limpiamos el RUT por seguridad, usando la función que ya tienen
    final cleanRut = _cleanRut(rut);
    
    // Delegamos la acción a la capa inferior (el datasource)
    await datasource.updateUserAvailability(cleanRut, isAvailable);
  }
}