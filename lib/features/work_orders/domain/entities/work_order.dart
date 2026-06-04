enum Priority { baja, media, alta }
enum WorkOrderStatus { pendiente, enProceso, detenida, finalizada }

class WorkOrderHistoryItem {
  final String nuevoEstado;
  final String usuarioId;
  final DateTime fecha;

  WorkOrderHistoryItem({
    required this.nuevoEstado,
    required this.usuarioId,
    required this.fecha,
  });
}

class WorkOrder {
  final String id;
  final String description;
  final DateTime creationDate;
  final DateTime deliveryDate;
  final Priority priority;
  final String workerRut; 
  final WorkOrderStatus status;
  final int version;
  final List<WorkOrderHistoryItem> historial;

  WorkOrder({
    required this.id,
    required this.description,
    required this.creationDate,
    required this.deliveryDate,
    required this.priority,
    required this.workerRut,
    required this.status,
    required this.version,
    required this.historial,
  });

  WorkOrder copyWith({
    String? id,
    String? description,
    DateTime? creationDate,
    DateTime? deliveryDate,
    Priority? priority,
    String? workerRut,
    WorkOrderStatus? status,
    int? version,
    List<WorkOrderHistoryItem>? historial,
  }) {
    return WorkOrder(
      id: id ?? this.id,
      description: description ?? this.description,
      creationDate: creationDate ?? this.creationDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      priority: priority ?? this.priority,
      workerRut: workerRut ?? this.workerRut,
      status: status ?? this.status,
      version: version ?? this.version,
      historial: historial ?? this.historial,
    );
  }
}