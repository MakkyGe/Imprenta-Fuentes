import 'package:flutter/material.dart';
import '../../domain/entities/work_order.dart';
import '../../domain/repositories/work_order_repository.dart';
import '../../domain/usecases/update_work_order_status_usecase.dart';
import '../../../../core/errors/work_order_exceptions.dart';

class WorkOrdersViewModel extends ChangeNotifier {
  final WorkOrderRepository workOrderRepository;
  final UpdateWorkOrderStatusUseCase updateWorkOrderStatusUseCase;

  WorkOrdersViewModel({
    required this.workOrderRepository,
    required this.updateWorkOrderStatusUseCase,
  });

  List<WorkOrder> _workOrders = [];
  List<WorkOrder> get workOrders => _workOrders;

  WorkOrder? _selectedWorkOrder;
  WorkOrder? get selectedWorkOrder => _selectedWorkOrder;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Carga todas las órdenes de trabajo asociadas a un usuario según su rol
  Future<void> loadWorkOrders({required String userId, required String userRole}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _workOrders = await workOrderRepository.getWorkOrders(userId: userId, userRole: userRole);
    } catch (e) {
      _errorMessage = 'Error al cargar las órdenes de trabajo: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carga los detalles específicos de una orden de trabajo por su ID
  Future<void> loadWorkOrderDetails(String orderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final order = await workOrderRepository.getWorkOrderById(orderId);
      if (order != null) {
        _selectedWorkOrder = order;
      } else {
        _errorMessage = 'No se encontró la orden de trabajo.';
      }
    } catch (e) {
      _errorMessage = 'Error al cargar detalles de la orden: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Limpia la orden seleccionada actual
  void clearSelectedWorkOrder() {
    _selectedWorkOrder = null;
    notifyListeners();
  }

  /// Ejecuta el caso de uso para actualizar el estado de una orden, implementando control de concurrencia
  Future<void> updateOrderStatus({
    required String orderId,
    required WorkOrderStatus newStatus,
    required String userRut,
    required String userRole,
    required int expectedVersion,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await updateWorkOrderStatusUseCase.call(
        orderId: orderId,
        newStatus: newStatus,
        userRut: userRut,
        userRole: userRole,
        expectedVersion: expectedVersion,
      );
      
      // Si la transacción fue exitosa, refrescamos el estado de los detalles locales
      await loadWorkOrderDetails(orderId);
    } on ConcurrencyException {
      // Propagamos la ConcurrencyException para que la interfaz pueda atraparla
      // y renderizar el SnackBar de error
      rethrow;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
