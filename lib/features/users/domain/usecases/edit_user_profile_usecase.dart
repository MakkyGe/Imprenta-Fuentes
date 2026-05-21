import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';
import '../../data/datasources/audit_firestore_datasource.dart';

class EditUserProfileUseCase {
  final UserProfileRepository repository;
  final AuditFirestoreDatasource auditDatasource;

  EditUserProfileUseCase(this.repository, this.auditDatasource);

  Future<void> execute(UserProfile userProfile, String adminRut) async {
    if (userProfile.rut.trim().isEmpty) {
      throw Exception('El RUT del usuario a editar es obligatorio.');
    }

    final oldProfile = await repository.getProfileByRut(userProfile.rut);

    if (oldProfile != null && oldProfile.rol == 'Administrador') {
    if (userProfile.rol != 'Administrador' || userProfile.isActive == false) {
      
      final adminCount = await repository.getActiveAdminsCount();
      if (adminCount <= 1) {
        throw Exception('Acción denegada: El sistema debe mantener al menos un Administrador activo.');
      }
    }
  }


    await repository.editUserProfile(userProfile, adminRut);
    
    await auditDatasource.registrarAccionCritica(
      targetRut: userProfile.rut,
      targetNombre: userProfile.nombre,
      accion: 'EDICION_PERFIL',
      detalle: 'El administrador (RUT: $adminRut) modificó los datos de este perfil.',
    );
  }
}