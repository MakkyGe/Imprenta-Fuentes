import '../entities/work_order.dart';

abstract class WorkOrderRepository {
  Future<void> createWorkOrder(WorkOrder workOrder);
  Future<WorkOrder?> getWorkOrderById(String orderId);
  Future<void> updateWorkOrderStatus(String orderId, WorkOrderStatus newStatus);
  Future<List<WorkOrder>> getWorkOrders({required String userId, required String userRole});
  Future<void> updateWorkOrder(WorkOrder workOrder);
  Future<void> deleteWorkOrder(String orderId);
}