import '../../../../core/errors/work_order_exceptions.dart';
import '../entities/work_order.dart';
import '../repositories/work_order_repository.dart';
import '../../../users/domain/repositories/user_profile_repository.dart'; // O la ruta a tu repositorio de usuarios

class UpdateWorkOrderStatusUseCase {
  final WorkOrderRepository workOrderRepository;
  final UserProfileRepository userRepository;

  UpdateWorkOrderStatusUseCase({
    required this.workOrderRepository,
    required this.userRepository,
  });

  // El "Mapa de Transiciones Válidas" (Regla C)
  // La llave es el estado actual, y la lista contiene los estados a los que puede saltar
  final Map<WorkOrderStatus, List<WorkOrderStatus>> _validTransitions = {
    WorkOrderStatus.pendiente: [WorkOrderStatus.enProceso],
    WorkOrderStatus.enProceso: [WorkOrderStatus.detenida, WorkOrderStatus.finalizada],
    WorkOrderStatus.detenida: [WorkOrderStatus.enProceso],
    WorkOrderStatus.finalizada: [], // De finalizada no se puede ir a ningún lado
  };

  Future<void> call({
    required String orderId,
    required WorkOrderStatus newStatus,
    required String userRut, // El RUT de quien está ejecutando la acción
    required String userRole, // Para saber si es Operario o Jefe
    required int expectedVersion,
  }) async {
    // 1. Consultar el estado actual de la tarea
    final workOrder = await workOrderRepository.getWorkOrderById(orderId);
    if (workOrder == null) {
      throw Exception('La orden de trabajo no existe.');
    }

    // 2. Regla F: Bloqueo de seguridad para Operarios
    if (workOrder.status == WorkOrderStatus.finalizada && userRole == 'Operario') {
      throw UnauthorizedActionException();
    }

    // 3. Regla C: Validar que la transición tenga sentido lógico
    // Buscamos a dónde tiene permitido ir el estado actual
    final allowedNextStates = _validTransitions[workOrder.status] ?? [];
    
    // Si el Jefe o el Operario intentan un salto ilógico (ej: Pendiente -> Finalizada)
    if (!allowedNextStates.contains(newStatus)) {
      throw InvalidTransitionException();
    }

    // 4. Si pasó todas las validaciones, procedemos a actualizar en la base de datos
    await workOrderRepository.updateWorkOrderStatus(
      orderId: orderId,
      newStatus: newStatus,
      expectedVersion: expectedVersion,
      userRut: userRut,
    );

    // 5. Efecto Colateral: Liberar al operario si la tarea se finalizó
    if (newStatus == WorkOrderStatus.finalizada) {
      await userRepository.updateUserAvailability(workOrder.workerRut, true);
    }
  }
}