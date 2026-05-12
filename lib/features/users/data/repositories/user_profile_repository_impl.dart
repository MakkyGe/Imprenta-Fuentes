import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../datasource/user_profile_mock_datasource.dart';
import '../dtos/user_profile_dto.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserProfileMockDatasource datasource; 

  UserProfileRepositoryImpl(this.datasource);

  String _normalizeRut(String rut) {
    return rut.replaceAll('.', '').replaceAll('-', '').trim().toUpperCase();
  }

  @override
  Future<List<UserProfile>> getUsersProfile() async {
    final List<UserProfileDto> dtos = await datasource.getAllUsers();
    
    return dtos
        .map((dto) => dto.toDomain())
        .where((user) => !user.isDeleted)
        .toList();
  }

  @override
  Future<void> createUserProfile(UserProfile userProfile, String adminRut) async {
    final normalizedRut = _normalizeRut(userProfile.rut);

    // Verificación de duplicados antes de guardar
    final existingUser = await datasource.getUserByRut(normalizedRut);
    if (existingUser != null) {
      throw Exception('El RUT ${userProfile.rut} ya se encuentra registrado.');
    }

    final now = DateTime.now();

    // El RUT entra normalizado y la fecha de creación se define como DateTime nativo
    final auditedProfile = UserProfile(
      rut: normalizedRut, 
      nombre: userProfile.nombre.trim(),
      correo: userProfile.correo.trim(),
      cargo: userProfile.cargo,
      rol: userProfile.rol,
      isActive: true, 
      isDeleted: false, 
      fechaCreacion: now, 
      creadoPorUserId: adminRut,
      password: userProfile.password, 
    );

    final dto = UserProfileDto.fromDomain(auditedProfile);
    await datasource.saveUser(dto);
  }

  @override
  Future<void> editUserProfile(UserProfile userProfile, String adminRut) async {
    final now = DateTime.now();

    final auditedProfile = UserProfile(
      rut: _normalizeRut(userProfile.rut), 
      nombre: userProfile.nombre.trim(),
      correo: userProfile.correo.trim(),
      cargo: userProfile.cargo,
      rol: userProfile.rol,
      isActive: userProfile.isActive,
      isDeleted: userProfile.isDeleted,
      fechaCreacion: userProfile.fechaCreacion,
      creadoPorUserId: userProfile.creadoPorUserId,
      fechaUltimaModificacion: now, 
      modificadoPorUserId: adminRut,
      password: userProfile.password, 
    );

    final dto = UserProfileDto.fromDomain(auditedProfile);
    await datasource.saveUser(dto);
  }

  @override
  Future<void> deactivateUserProfile(String rut, String adminRut) async {
    final normalizedRut = _normalizeRut(rut);
    final UserProfileDto? currentDto = await datasource.getUserByRut(normalizedRut);
    if (currentDto == null) {
      throw Exception('El usuario con RUT $rut no existe.');
    }

    final userEntity = currentDto.toDomain();
    final now = DateTime.now();

    final auditedProfile = UserProfile(
      rut: normalizedRut, 
      nombre: userEntity.nombre,
      correo: userEntity.correo,
      cargo: userEntity.cargo,
      rol: userEntity.rol,
      isActive: false, 
      isDeleted: userEntity.isDeleted,
      fechaCreacion: userEntity.fechaCreacion,
      creadoPorUserId: userEntity.creadoPorUserId,
      fechaUltimaModificacion: now, 
      modificadoPorUserId: adminRut,
      password: userEntity.password, 
    );

    final dto = UserProfileDto.fromDomain(auditedProfile);
    await datasource.saveUser(dto);
  }

  @override
  Future<void> deleteUserProfile(String rut, String adminRut) async {
    final normalizedRut = _normalizeRut(rut);
    final UserProfileDto? currentDto = await datasource.getUserByRut(normalizedRut);
    if (currentDto == null) {
      throw Exception('El usuario con RUT $rut no existe.');
    }

    final userEntity = currentDto.toDomain();
    final now = DateTime.now();

    final auditedProfile = UserProfile(
      rut: normalizedRut, 
      nombre: userEntity.nombre,
      correo: userEntity.correo,
      cargo: userEntity.cargo,
      rol: userEntity.rol,
      isActive: userEntity.isActive,
      isDeleted: true, 
      fechaCreacion: userEntity.fechaCreacion,
      creadoPorUserId: userEntity.creadoPorUserId,
      fechaUltimaModificacion: now, 
      modificadoPorUserId: adminRut,
      password: userEntity.password, 
    );

    final dto = UserProfileDto.fromDomain(auditedProfile);
    await datasource.saveUser(dto);
  }
}