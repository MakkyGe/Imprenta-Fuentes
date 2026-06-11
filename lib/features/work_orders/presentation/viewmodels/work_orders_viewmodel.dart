import 'package:flutter/material.dart';
import '../../domain/entities/work_order.dart';
import '../../domain/repositories/work_order_repository.dart';
import '../../domain/usecases/update_work_order_status_usecase.dart';
import '../../../../core/errors/work_order_exceptions.dart';
import '../../domain/usecases/create_work_order_usecase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkOrdersViewModel extends ChangeNotifier {
  final WorkOrderRepository workOrderRepository;
  final UpdateWorkOrderStatusUseCase updateWorkOrderStatusUseCase;
  final CreateWorkOrderUseCase createWorkOrderUseCase;

  WorkOrdersViewModel({
    required this.workOrderRepository,
    required this.updateWorkOrderStatusUseCase,
    required this.createWorkOrderUseCase,
  });

  List<WorkOrder> _workOrders = [];
  List<WorkOrder> get workOrders => _workOrders;

  WorkOrder? _selectedWorkOrder;
  WorkOrder? get selectedWorkOrder => _selectedWorkOrder;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isJefe = false;
  bool get isJefe => _isJefe;

  List<Map<String, String>> _operariosDisponibles = [];
  List<Map<String, String>> get operariosDisponibles => _operariosDisponibles;

  bool _isLoadingOperarios = false;
  bool get isLoadingOperarios => _isLoadingOperarios;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  
  Future<void> loadWorkOrders({required String userId, required String userRole}) async {
    _isLoading = true;
    _errorMessage = null;
    _isJefe = userRole == 'Jefe';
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

  
  void clearSelectedWorkOrder() {
    _selectedWorkOrder = null;
    notifyListeners();
  }

  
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
      
      
      await loadWorkOrderDetails(orderId);
    } on ConcurrencyException {
     
      
      rethrow;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> createOrder({
    required String description,
    required DateTime deliveryDate,
    required Priority priority,
    required String workerRut,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      
      await createWorkOrderUseCase.call(
        description: description,
        deliveryDate: deliveryDate,
        priority: priority,
        workerRut: workerRut,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow; 
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  
  Future<void> updateOrder({
    required String orderId,
    required String description,
    required DateTime deliveryDate,
    required Priority priority,
    required String newWorkerRut,
    required String oldWorkerRut,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final batch = FirebaseFirestore.instance.batch();
      
      
      final orderRef = FirebaseFirestore.instance.collection('work_orders').doc(orderId);
      final oldWorkerRef = FirebaseFirestore.instance.collection('usuarios').doc(oldWorkerRut);
      final newWorkerRef = FirebaseFirestore.instance.collection('usuarios').doc(newWorkerRut);

      
      batch.update(orderRef, {
        'description': description,
        'deliveryDate': Timestamp.fromDate(deliveryDate),
        'priority': priority.name, 
        'encargado': newWorkerRut,
      });

      
      if (newWorkerRut != oldWorkerRut) {
        batch.update(oldWorkerRef, {'isAvailable': true});  
        batch.update(newWorkerRef, {'isAvailable': false}); 
      }

      
      await batch.commit();

      
      await loadWorkOrderDetails(orderId);

    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow; 
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }



  Future<void> fetchOperariosDisponibles({String? currentWorkerRut}) async {
    _isLoadingOperarios = true;
    notifyListeners();

    try {
      
      final snapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('rol', isEqualTo: 'Operario')
          .where('isAvailable', isEqualTo: true)
          .get();

      List<Map<String, String>> operarios = snapshot.docs.map((doc) {
        final data = doc.data();
        return <String, String>{
          'rut': doc.id,
          'name': data['nombre']?.toString() ?? 'Operario sin nombre',
        };
      }).toList();

      
      if (currentWorkerRut != null) {
        final yaEstaEnLista = operarios.any((op) => op['rut'] == currentWorkerRut);
        
        if (!yaEstaEnLista) {
          final docActual = await FirebaseFirestore.instance.collection('usuarios').doc(currentWorkerRut).get();
          if (docActual.exists) {
            final data = docActual.data()!;
            operarios.add({
              'rut': docActual.id,
              'name': data['nombre']?.toString() ?? 'Operario sin nombre',
            });
          }
        }
      }

      _operariosDisponibles = operarios;

    } catch (e) {
      _errorMessage = 'Error al cargar operarios: $e';
    } finally {
      _isLoadingOperarios = false;
      notifyListeners();
    }
  }

  

  
}
