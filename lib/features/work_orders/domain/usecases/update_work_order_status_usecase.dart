import '../../../../core/errors/work_order_exceptions.dart';
import '../entities/work_order.dart';
import '../repositories/work_order_repository.dart';
import '../../../users/domain/repositories/user_profile_repository.dart'; 

class UpdateWorkOrderStatusUseCase {
  final WorkOrderRepository workOrderRepository;
  final UserProfileRepository userRepository;

  UpdateWorkOrderStatusUseCase({
    required this.workOrderRepository,
    required this.userRepository,
  });

  
  final Map<WorkOrderStatus, List<WorkOrderStatus>> _validTransitions = {
    WorkOrderStatus.pendiente: [WorkOrderStatus.enProceso],
    WorkOrderStatus.enProceso: [WorkOrderStatus.detenida, WorkOrderStatus.finalizada],
    WorkOrderStatus.detenida: [WorkOrderStatus.enProceso],
    WorkOrderStatus.finalizada: [], 
  };

  Future<void> call({
    required String orderId,
    required WorkOrderStatus newStatus,
    required String userRut, 
    required String userRole, 
    required int expectedVersion,
  }) async {
    
    final workOrder = await workOrderRepository.getWorkOrderById(orderId);
    if (workOrder == null) {
      throw Exception('La orden de trabajo no existe.');
    }

    
    if (workOrder.status == WorkOrderStatus.finalizada && userRole == 'Operario') {
      throw UnauthorizedActionException();
    }

    
    
    final allowedNextStates = _validTransitions[workOrder.status] ?? [];
    
    
    if (!allowedNextStates.contains(newStatus)) {
      throw InvalidTransitionException();
    }

    
    await workOrderRepository.updateWorkOrderStatus(
      orderId: orderId,
      newStatus: newStatus,
      expectedVersion: expectedVersion,
      userRut: userRut,
    );

    
    if (newStatus == WorkOrderStatus.finalizada) {
      await userRepository.updateUserAvailability(workOrder.workerRut, true);
    }
  }
}