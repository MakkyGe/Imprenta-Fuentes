import '../entities/work_order.dart';

abstract class WorkOrderRepository {
  Future<void> createWorkOrder(WorkOrder workOrder);
  Future<WorkOrder?> getWorkOrderById(String orderId);
  Future<void> updateWorkOrderStatus(String orderId, WorkOrderStatus newStatus);

}