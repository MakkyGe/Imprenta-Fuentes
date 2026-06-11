import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/work_order_model.dart';

class WorkOrderFirestoreDatasource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'work_orders';

  
  Future<void> saveWorkOrder(WorkOrderModel order) async {
    print('INTENTANDO GUARDAR EN: ${_db.collection(_collection).path}');
    final docRef = order.id.isEmpty 
        ? _db.collection(_collection).doc() 
        : _db.collection(_collection).doc(order.id);
    
    await docRef.set(order.toJson());
  }

  
  Future<WorkOrderModel?> getWorkOrderById(String id) async {
    final doc = await _db.collection(_collection).doc(id).get();
    if (!doc.exists) return null;
    return WorkOrderModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
  }

  
  Future<void> updateWorkOrderStatus(String id, String statusName) async {
    await _db.collection(_collection).doc(id).update({
      'status': statusName,
    });
  }

  
  Future<List<WorkOrderModel>> getWorkOrders({required String userId, required String userRole}) async {
    Query query = _db.collection(_collection);
    
    if (userRole == 'Operario') {
      query = query.where('encargado', isEqualTo: userId);
    }
    
    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => WorkOrderModel.fromJson(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  
  Future<void> deleteWorkOrder(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }
}
