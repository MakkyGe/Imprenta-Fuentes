import '../entities/work_order.dart';

abstract class WorkOrderRepository {
  Future<void> createWorkOrder(WorkOrder workOrder);
}