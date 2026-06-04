import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/work_order.dart';

class WorkOrderModel extends WorkOrder {
  WorkOrderModel({
    required super.id,
    required super.description,
    required super.creationDate,
    required super.deliveryDate,
    required super.priority,
    required super.workerRut,
    required super.status,
    required super.version,
    required super.historial,
  });

  /// Crea una instancia de [WorkOrderModel] a partir de la entidad [WorkOrder]
  factory WorkOrderModel.fromEntity(WorkOrder entity) {
    return WorkOrderModel(
      id: entity.id,
      description: entity.description,
      creationDate: entity.creationDate,
      deliveryDate: entity.deliveryDate,
      priority: entity.priority,
      workerRut: entity.workerRut,
      status: entity.status,
      version: entity.version,
      historial: entity.historial,
    );
  }

  /// Crea una instancia de [WorkOrderModel] a partir de un mapa JSON de Firestore y el ID del documento
  factory WorkOrderModel.fromJson(Map<String, dynamic> json, String docId) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is Timestamp) {
        return val.toDate();
      } else if (val is String) {
        return DateTime.tryParse(val) ?? DateTime.now();
      }
      return DateTime.now();
    }

    Priority parsePriority(String? val) {
      switch (val) {
        case 'baja':
          return Priority.baja;
        case 'media':
          return Priority.media;
        case 'alta':
          return Priority.alta;
        default:
          return Priority.media;
      }
    }

    WorkOrderStatus parseStatus(String? val) {
      switch (val) {
        case 'pendiente':
          return WorkOrderStatus.pendiente;
        case 'enProceso':
          return WorkOrderStatus.enProceso;
        case 'detenida':
          return WorkOrderStatus.detenida;
        case 'finalizada':
          return WorkOrderStatus.finalizada;
        default:
          return WorkOrderStatus.pendiente;
      }
    }

    final int version = json['version'] ?? 1;
    final List<dynamic> historyJson = json['historial'] ?? [];
    final List<WorkOrderHistoryItem> historyList = historyJson.map((e) {
      DateTime historyDate = DateTime.now();
      if (e['fecha'] != null) {
        if (e['fecha'] is Timestamp) {
          historyDate = (e['fecha'] as Timestamp).toDate();
        } else if (e['fecha'] is String) {
          historyDate = DateTime.tryParse(e['fecha']) ?? DateTime.now();
        }
      }
      return WorkOrderHistoryItem(
        nuevoEstado: e['nuevoEstado'] ?? '',
        usuarioId: e['usuarioId'] ?? '',
        fecha: historyDate,
      );
    }).toList();

    return WorkOrderModel(
      id: docId,
      description: json['description'] ?? '',
      creationDate: parseDate(json['creationDate']),
      deliveryDate: parseDate(json['deliveryDate']),
      priority: parsePriority(json['priority']),
      workerRut: json['encargado'] ?? '',
      status: parseStatus(json['status']),
      version: version,
      historial: historyList,
    );
  }

  /// Convierte la instancia de [WorkOrderModel] a un mapa JSON para guardar en Firestore
  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'creationDate': Timestamp.fromDate(creationDate),
      'deliveryDate': Timestamp.fromDate(deliveryDate),
      'priority': priority.name, 
      'encargado': workerRut, 
      'status': status.name, 
      'version': version,
      'historial': historial.map((e) => {
        'nuevoEstado': e.nuevoEstado,
        'usuarioId': e.usuarioId,
        'fecha': Timestamp.fromDate(e.fecha),
      }).toList(),
    };
  }
}
