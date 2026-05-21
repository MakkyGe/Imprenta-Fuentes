import '../repositories/user_profile_repository.dart';
import '../../data/datasources/audit_firestore_datasource.dart';

class DeleteUserProfileUseCase {
  final UserProfileRepository repository;
  final AuditFirestoreDatasource auditDatasource;

  DeleteUserProfileUseCase(this.repository, this.auditDatasource);

  Future<void> execute(String rut, String adminRut) async {
    if (rut == adminRut) {
      throw Exception('No puedes eliminar lógicamente tu propia cuenta de administrador en sesión.');
    }
    final targetUser = await repository.getProfileByRut(rut);

    if (targetUser != null && targetUser.rol == 'Administrador') {
    final adminCount = await repository.getActiveAdminsCount();
    if (adminCount <= 1) {
      throw Exception('Acción denegada: No puedes eliminar al único Administrador del sistema.');
    }
  }
    
    await repository.deleteUserProfile(rut, adminRut);

    await auditDatasource.registrarAccionCritica(
      targetRut: rut,
      targetNombre: 'Usuario RUT: $rut',
      accion: 'ELIMINACION_PERFIL',
      detalle: 'El administrador (RUT: $adminRut) eliminó lógicamente este perfil.',
    );
  }
}