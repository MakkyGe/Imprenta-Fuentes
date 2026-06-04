import '../../../../core/errors/work_order_exceptions.dart';
import '../entities/work_order.dart';
import '../repositories/work_order_repository.dart';
import '../../../users/domain/repositories/user_profile_repository.dart'; // Asegúrate de que esta ruta coincida con tu proyecto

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

    // 1. Normalización de Fechas (Regla D)
    final creationDateNormalized = DateTime(now.year, now.month, now.day);
    final deliveryDateNormalized = DateTime(deliveryDate.year, deliveryDate.month, deliveryDate.day);

    if (deliveryDateNormalized.isBefore(creationDateNormalized)) {
      throw InvalidDateException();
    }

    // 2. Consultar al operario y verificar su disponibilidad (Regla B)
    final operario = await userRepository.getProfileByRut(workerRut);
    
    // Validamos que el operario exista, que tenga el rol correcto y que esté disponible
    // Usamos == true por si en algún perfil antiguo el valor viene nulo
    if (operario == null || operario.rol != 'Operario' || operario.isAvailable != true) {
      throw WorkerNotAvailableException();
    }

    // 3. Si todo está bien, construimos la orden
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

    // 4. Guardamos la orden
    await workOrderRepository.createWorkOrder(newWorkOrder);

    // 5. Efecto Colateral: Bloqueamos al operario para que no reciba más órdenes
    await userRepository.updateUserAvailability(workerRut, false);
  }
}