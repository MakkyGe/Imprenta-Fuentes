enum Priority { baja, media, alta }
enum WorkOrderStatus { pendiente, enProceso, detenida, finalizada }

class WorkOrder {
  final String id;
  final String description;
  final DateTime creationDate;
  final DateTime deliveryDate;
  final Priority priority;
  final String workerRut; 
  final WorkOrderStatus status;

  WorkOrder({
    required this.id,
    required this.description,
    required this.creationDate,
    required this.deliveryDate,
    required this.priority,
    required this.workerRut,
    required this.status,
  });
}