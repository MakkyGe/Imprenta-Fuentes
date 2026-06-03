import '../../domain/entities/work_order.dart';
import '../../domain/repositories/work_order_repository.dart';
import '../datasources/work_order_firestore_datasource.dart';
import '../models/work_order_model.dart';

class WorkOrderRepositoryImpl implements WorkOrderRepository {
  final WorkOrderFirestoreDatasource datasource;

  WorkOrderRepositoryImpl({required this.datasource});

  @override
  Future<void> createWorkOrder(WorkOrder workOrder) async {
    final model = WorkOrderModel.fromEntity(workOrder);
    await datasource.saveWorkOrder(model);
  }

  @override
  Future<WorkOrder?> getWorkOrderById(String orderId) async {
    return await datasource.getWorkOrderById(orderId);
  }

  @override
  Future<void> updateWorkOrderStatus(String orderId, WorkOrderStatus newStatus) async {
    await datasource.updateWorkOrderStatus(orderId, newStatus.name);
  }

  @override
  Future<List<WorkOrder>> getWorkOrders({required String userId, required String userRole}) async {
    // Al retornar List<WorkOrderModel> de Firestore, Dart realiza el casting automático 
    // a List<WorkOrder> ya que WorkOrderModel extiende de WorkOrder.
    return await datasource.getWorkOrders(userId: userId, userRole: userRole);
  }

  @override
  Future<void> updateWorkOrder(WorkOrder workOrder) async {
    final model = WorkOrderModel.fromEntity(workOrder);
    await datasource.saveWorkOrder(model);
  }

  @override
  Future<void> deleteWorkOrder(String orderId) async {
    await datasource.deleteWorkOrder(orderId);
  }
}
