import '../../../../core/errors/work_order_exceptions.dart';
import '../entities/work_order.dart';
import '../repositories/work_order_repository.dart';
import '../../../users/domain/repositories/user_profile_repository.dart'; 

class CreateWorkOrderUseCase {
  final WorkOrderRepository workOrderRepository;
  final UserProfileRepository userRepository;

  CreateWorkOrderUseCase({
    required this.workOrderRepository,
    required this.userRepository,
  });

  Future<void> call({
    required String description,
    required DateTime deliveryDate,
    required Priority priority,
    required String workerRut,
  }) async {
    final now = DateTime.now();

    
    final creationDateNormalized = DateTime(now.year, now.month, now.day);
    final deliveryDateNormalized = DateTime(deliveryDate.year, deliveryDate.month, deliveryDate.day);

    if (deliveryDateNormalized.isBefore(creationDateNormalized)) {
      throw InvalidDateException();
    }

    
    final operario = await userRepository.getProfileByRut(workerRut);
    
    
    
    if (operario == null || operario.rol != 'Operario' || operario.isAvailable != true) {
      throw WorkerNotAvailableException();
    }

    
    final newWorkOrder = WorkOrder(
      id: '', 
      description: description,
      creationDate: now, 
      deliveryDate: deliveryDate,
      priority: priority,
      workerRut: workerRut,
      status: WorkOrderStatus.pendiente, 
      version: 1,
      historial: const [],
    );

    
    await workOrderRepository.createWorkOrder(newWorkOrder);

    
    await userRepository.updateUserAvailability(workerRut, false);
  }
}