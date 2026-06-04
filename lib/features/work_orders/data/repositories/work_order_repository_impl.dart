import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/work_order_exceptions.dart';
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
  Future<void> updateWorkOrderStatus({
    required String orderId,
    required WorkOrderStatus newStatus,
    required int expectedVersion,
    required String userRut,
  }) async {
    final db = FirebaseFirestore.instance;
    final docRef = db.collection('work_orders').doc(orderId);

    await db.runTransaction((transaction) async {
      final docSnapshot = await transaction.get(docRef);
      if (!docSnapshot.exists) {
        throw Exception('La orden de trabajo no existe.');
      }

      final data = docSnapshot.data() as Map<String, dynamic>;
      final int currentVersion = data['version'] ?? 1;

      if (currentVersion != expectedVersion) {
        throw ConcurrencyException();
      }

      final int nextVersion = currentVersion + 1;

      final historyItem = {
        'nuevoEstado': newStatus.name,
        'usuarioId': userRut,
        'fecha': FieldValue.serverTimestamp(),
      };

      transaction.update(docRef, {
        'status': newStatus.name,
        'version': nextVersion,
        'historial': FieldValue.arrayUnion([historyItem]),
      });
    });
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
