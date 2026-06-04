import 'package:flutter_test/flutter_test.dart';
import 'package:imprenta_fuentes/core/errors/work_order_exceptions.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';
import 'package:imprenta_fuentes/features/work_orders/domain/entities/work_order.dart';
import 'package:imprenta_fuentes/features/work_orders/domain/repositories/work_order_repository.dart';
import 'package:imprenta_fuentes/features/work_orders/domain/usecases/update_work_order_status_usecase.dart';
// Recuerda usar Ctrl + . para importar tus clases reales aquí

class MockWorkOrderRepository implements WorkOrderRepository {
  WorkOrder? ordenFalsaParaDevolver;
  bool seActualizoElEstado = false;

  // Método del RF04 (lo ponemos vacío solo para cumplir el contrato)
  @override
  Future<void> createWorkOrder(WorkOrder workOrder) async {}

  // Métodos del RF05
  @override
  Future<WorkOrder?> getWorkOrderById(String orderId) async {
    return ordenFalsaParaDevolver;
  }

  @override
  Future<void> updateWorkOrderStatus({
    required String orderId,
    required WorkOrderStatus newStatus,
    required int expectedVersion,
    required String userRut,
  }) async {
    seActualizoElEstado = true;
  }

  @override
  Future<List<WorkOrder>> getWorkOrders({required String userId, required String userRole}) {
    throw UnimplementedError();
  }

  @override
  Future<void> updateWorkOrder(WorkOrder workOrder) {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteWorkOrder(String orderId) {
    throw UnimplementedError();
  }
}

class MockUserProfileRepository implements UserProfileRepository {
  bool seDesbloqueoAlOperario = false;

  // Ponemos el override clave de este test
  @override
  Future<void> updateUserAvailability(String rut, bool isAvailable) async {
    if (isAvailable == true) {
      seDesbloqueoAlOperario = true;
    }
  }

  @override
  Future<void> createUserProfile(UserProfile userProfile, String adminRut) {
    // TODO: implement createUserProfile
    throw UnimplementedError();
  }

  @override
  Future<void> deactivateUserProfile(String rut, String adminRut) {
    // TODO: implement deactivateUserProfile
    throw UnimplementedError();
  }

  @override
  Future<void> deleteUserProfile(String rut, String adminRut) {
    // TODO: implement deleteUserProfile
    throw UnimplementedError();
  }

  @override
  Future<void> editUserProfile(UserProfile userProfile, String adminRut) {
    // TODO: implement editUserProfile
    throw UnimplementedError();
  }

  @override
  Future<int> getActiveAdminsCount() {
    // TODO: implement getActiveAdminsCount
    throw UnimplementedError();
  }

  @override
  Future<UserProfile?> getProfileByRut(String rut) {
    // TODO: implement getProfileByRut
    throw UnimplementedError();
  }

  @override
  Future<List<UserProfile>> getUsersProfile() {
    // TODO: implement getUsersProfile
    throw UnimplementedError();
  }

  @override
  Future<bool> profileExists(String rut) {
    // TODO: implement profileExists
    throw UnimplementedError();
  }

  // IMPORTANTE: Recuerda hacer clic derecho aquí -> "Create missing overrides" 
  // para que VS Code rellene automáticamente el getProfileByRut, deleteUserProfile, etc.
}

void main() {
  late MockWorkOrderRepository mockWorkOrderRepo;
  late MockUserProfileRepository mockUserRepo;
  late UpdateWorkOrderStatusUseCase useCase;

  setUp(() {
    mockWorkOrderRepo = MockWorkOrderRepository();
    mockUserRepo = MockUserProfileRepository();
    useCase = UpdateWorkOrderStatusUseCase(
      workOrderRepository: mockWorkOrderRepo,
      userRepository: mockUserRepo,
    );
  });

  test('Regla C: Debe fallar (InvalidTransitionException) si salta de Pendiente a Finalizada', () async {
    // 1. Preparar: Orden recién creada (Pendiente)
    mockWorkOrderRepo.ordenFalsaParaDevolver = WorkOrder(
      id: 'orden-123',
      description: 'Prueba',
      creationDate: DateTime.now(),
      deliveryDate: DateTime.now(),
      priority: Priority.alta,
      workerRut: '11111111-1',
      status: WorkOrderStatus.pendiente, 
      version: 1,
      historial: const [],
    );

    // 2 y 3. Ejecutar y Comprobar: Un Jefe intenta cerrarla de golpe
    expect(
      () => useCase.call(
        orderId: 'orden-123',
        newStatus: WorkOrderStatus.finalizada, // Salto ilógico
        userRut: '22222222-2',
        userRole: 'Jefe',
        expectedVersion: 1,
      ),
      throwsA(isA<InvalidTransitionException>()),
    );
  });

  test('Regla F: Debe fallar (UnauthorizedActionException) si un Operario altera una tarea Finalizada', () async {
    // 1. Preparar: Orden que ya se terminó
    mockWorkOrderRepo.ordenFalsaParaDevolver = WorkOrder(
      id: 'orden-123',
      description: 'Prueba',
      creationDate: DateTime.now(),
      deliveryDate: DateTime.now(),
      priority: Priority.alta,
      workerRut: '11111111-1',
      status: WorkOrderStatus.finalizada, 
      version: 1,
      historial: const [],
    );

    // 2 y 3. Ejecutar y Comprobar: El operario intenta moverla
    expect(
      () => useCase.call(
        orderId: 'orden-123',
        newStatus: WorkOrderStatus.enProceso,
        userRut: '11111111-1',
        userRole: 'Operario', 
        expectedVersion: 1,
      ),
      throwsA(isA<UnauthorizedActionException>()),
    );
  });

  test('Debe actualizar el estado y liberar al operario si la transición es En Proceso -> Finalizada', () async {
    // 1. Preparar: Orden en pleno trabajo
    mockWorkOrderRepo.ordenFalsaParaDevolver = WorkOrder(
      id: 'orden-123',
      description: 'Prueba',
      creationDate: DateTime.now(),
      deliveryDate: DateTime.now(),
      priority: Priority.alta,
      workerRut: '11111111-1',
      status: WorkOrderStatus.enProceso, 
      version: 1,
      historial: const [],
    );

    // 2. Ejecutar
    await useCase.call(
      orderId: 'orden-123',
      newStatus: WorkOrderStatus.finalizada, // Transición legal
      userRut: '11111111-1',
      userRole: 'Operario',
      expectedVersion: 1,
    );

    // 3. Comprobar: El repositorio se actualizó y el efecto colateral (isAvailable: true) se disparó
    expect(mockWorkOrderRepo.seActualizoElEstado, true);
    expect(mockUserRepo.seDesbloqueoAlOperario, true);
  });
}