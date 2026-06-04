import 'package:flutter_test/flutter_test.dart';
import 'package:imprenta_fuentes/core/errors/work_order_exceptions.dart';
import 'package:imprenta_fuentes/features/users/domain/entities/user_profile.dart';
import 'package:imprenta_fuentes/features/users/domain/repositories/user_profile_repository.dart';
import 'package:imprenta_fuentes/features/work_orders/domain/entities/work_order.dart';
import 'package:imprenta_fuentes/features/work_orders/domain/repositories/work_order_repository.dart';
import 'package:imprenta_fuentes/features/work_orders/domain/usecases/create_work_order_usecase.dart';
// Asegúrate de importar aquí tus entidades, excepciones y el caso de uso desde la carpeta lib/

// --- 1. LOS DOBLES DE ACCIÓN (MOCKS) ---

// Un repositorio falso de Órdenes que no guarda nada en Firebase
class MockWorkOrderRepository implements WorkOrderRepository {
  bool seGuardoLaOrden = false;

  @override
  Future<void> createWorkOrder(WorkOrder workOrder) async {
    seGuardoLaOrden = true; // Solo registramos que el Caso de Uso logró llegar hasta aquí
  }
  
  @override
  Future<WorkOrder?> getWorkOrderById(String orderId) {
    throw UnimplementedError();
  }
  
  @override
  Future<void> updateWorkOrderStatus({
    required String orderId,
    required WorkOrderStatus newStatus,
    required int expectedVersion,
    required String userRut,
  }) {
    throw UnimplementedError();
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

// Un repositorio falso de Usuarios que devuelve perfiles controlados
class MockUserProfileRepository implements UserProfileRepository {
  UserProfile? perfilFalsoParaDevolver;
  bool seBloqueoAlOperario = false;

  @override
  Future<UserProfile?> getProfileByRut(String rut) async {
    return perfilFalsoParaDevolver;
  }

  @override
  Future<void> updateUserAvailability(String rut, bool isAvailable) async {
    seBloqueoAlOperario = true;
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
  Future<List<UserProfile>> getUsersProfile() {
    // TODO: implement getUsersProfile
    throw UnimplementedError();
  }
  
  @override
  Future<bool> profileExists(String rut) {
    // TODO: implement profileExists
    throw UnimplementedError();
  }
}

// --- 2. LA EJECUCIÓN DE LAS PRUEBAS ---

void main() {
  late MockWorkOrderRepository mockWorkOrderRepo;
  late MockUserProfileRepository mockUserRepo;
  late CreateWorkOrderUseCase useCase;

  // El método setUp se ejecuta antes de cada prueba para limpiar la memoria
  setUp(() {
    mockWorkOrderRepo = MockWorkOrderRepository();
    mockUserRepo = MockUserProfileRepository();
    useCase = CreateWorkOrderUseCase(
      workOrderRepository: mockWorkOrderRepo,
      userRepository: mockUserRepo,
    );
  });

  test('Debe fallar (InvalidDateException) si la fecha de entrega es anterior a hoy', () async {
    // 1. Preparar: Fecha de entrega fue ayer
    final fechaPasada = DateTime.now().subtract(const Duration(days: 1));

    // 2. Ejecutar y 3. Comprobar: Esperamos que lance el error exacto
    expect(
      () => useCase.call(
        description: 'Reparar motor',
        deliveryDate: fechaPasada,
        priority: Priority.alta,
        workerRut: '11111111-1',
      ),
      throwsA(isA<InvalidDateException>()),
    );
  });

  test('Debe fallar (WorkerNotAvailableException) si el operario está ocupado', () async {
    // 1. Preparar: Configuramos el Mock para devolver un operario NO disponible
    mockUserRepo.perfilFalsoParaDevolver = UserProfile(
      rut: '11111111-1',
      nombre: 'Operario de Prueba',
      correo: 'test@prueba.com',
      cargo: 'Técnico',
      fechaCreacion: DateTime.now(),
      password: '',
      creadoPorUserId: '',
      rol: 'Operario',
      isAvailable: false, // ¡Aquí forzamos el fallo!
    );

    final fechaValida = DateTime.now().add(const Duration(days: 2));

    // 2. Ejecutar y 3. Comprobar
    expect(
      () => useCase.call(
        description: 'Reparar motor',
        deliveryDate: fechaValida,
        priority: Priority.alta,
        workerRut: '11111111-1',
      ),
      throwsA(isA<WorkerNotAvailableException>()),
    );
  });

  test('Debe crear la orden y bloquear al operario si todos los datos son correctos', () async {
    // 1. Preparar: Operario perfecto y disponible
    mockUserRepo.perfilFalsoParaDevolver = UserProfile(
      rut: '11111111-1',
      nombre: 'Operario de Prueba',
      correo: 'test@prueba.com',
      cargo: 'Técnico',
      fechaCreacion: DateTime.now(),
      password: '',
      creadoPorUserId: '',
      rol: 'Operario',
      isAvailable: true,
    );

    final fechaValida = DateTime.now().add(const Duration(days: 2));

    // 2. Ejecutar
    await useCase.call(
      description: 'Reparar motor',
      deliveryDate: fechaValida,
      priority: Priority.alta,
      workerRut: '11111111-1',
    );

    // 3. Comprobar: Verificamos que los Mocks fueron llamados correctamente
    expect(mockWorkOrderRepo.seGuardoLaOrden, true);
    expect(mockUserRepo.seBloqueoAlOperario, true);
  });
}