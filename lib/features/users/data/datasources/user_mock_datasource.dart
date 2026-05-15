import '../../domain/entities/user_profile.dart';

class UserMockDatasource {
  // Lista simulada de perfiles en memoria
  final List<UserProfile> _mockProfiles = [
    UserProfile(
      rut: '12345678-9',
      nombre: 'Administrador General',
      correo: 'admin@imprentafuentes.cl',
      cargo: 'Administrador',
      rol: 'Administrador',
      fechaCreacion: DateTime.now(),
      creadoPorUserId: 'sistema',
      password: 'password123',
      isActive: true,
    ),
    UserProfile(
      rut: '11111111-1',
      nombre: 'Jefe 1',
      correo: 'jefe@imprentafuentes.cl',
      cargo: 'Jefe',
      rol: 'Jefe',
      fechaCreacion: DateTime.now(),
      creadoPorUserId: 'sistema',
      password: '',
      isActive: true,
    ),
    UserProfile(
      rut: '22222222-2',
      nombre: 'Operario 1',
      correo: 'operario1@imprentafuentes.cl',
      cargo: 'Operario',
      rol: 'Operario',
      fechaCreacion: DateTime.now(),
      creadoPorUserId: 'sistema',
      password: '',
      isActive: true,
    ),
  ];

  Future<List<UserProfile>> getAllProfiles() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockProfiles.where((p) => !p.isDeleted).toList();
  }

  Future<UserProfile?> getProfileByRut(String rut) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockProfiles.firstWhere((p) => p.rut == rut && !p.isDeleted);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockProfiles.indexWhere((p) => p.rut == profile.rut);
    if (index != -1) {
      _mockProfiles[index] = profile;
    } else {
      _mockProfiles.add(profile);
    }
  }

  Future<void> deleteProfile(String rut) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockProfiles.indexWhere((p) => p.rut == rut);
    if (index != -1) {
      
      final current = _mockProfiles[index];
      _mockProfiles[index] = UserProfile(
        rut: current.rut,
        nombre: current.nombre,
        correo: current.correo,
        cargo: current.cargo,
        rol: current.rol,
        isActive: false,
        isDeleted: true,
        fechaCreacion: current.fechaCreacion,
        creadoPorUserId: current.creadoPorUserId,
        password: current.password,
      );
    }
  }
}
