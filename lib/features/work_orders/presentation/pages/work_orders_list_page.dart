import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../auth/presentation/viewmodels/login_viewmodel.dart';
import '../../domain/entities/work_order.dart';
import '../viewmodels/work_orders_viewmodel.dart';
import 'work_order_detail_page.dart';
import 'work_order_form_page.dart';

class WorkOrdersListPage extends StatefulWidget {
  const WorkOrdersListPage({super.key});

  @override
  State<WorkOrdersListPage> createState() => _WorkOrdersListPageState();
}

class _WorkOrdersListPageState extends State<WorkOrdersListPage> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshList();
    });
  }

  void _refreshList() {
    final userSession = context.read<LoginViewModel>().currentUser;
    if (userSession != null) {
      context.read<WorkOrdersViewModel>().loadWorkOrders(
        userId: userSession.rut,
        userRole: userSession.role,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userSession = context.watch<LoginViewModel>().currentUser;
    final workOrdersViewModel = context.watch<WorkOrdersViewModel>();
    
    
    final filteredOrders = workOrdersViewModel.workOrders.where((order) {
      final query = _searchQuery.toLowerCase();
      return order.description.toLowerCase().contains(query) ||
             order.workerRut.toLowerCase().contains(query) ||
             order.status.name.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Órdenes de Trabajo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            Text(
              'Seguimiento y control de estado',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF1A5276)),
            onPressed: _refreshList,
          ),
          const SizedBox(width: 8),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      floatingActionButton: workOrdersViewModel.isJefe 
        ? FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WorkOrderFormPage(),
                ),
              ).then((_) {
                _refreshList(); 
              });
            },
            backgroundColor: const Color(0xFF1F618D), 
            child: const Icon(Icons.add, color: Colors.white),
          )
        : null,

      body: workOrdersViewModel.isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFF1A5276)),
                  SizedBox(height: 16),
                  Text(
                    'Cargando órdenes...',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Buscar por descripción, RUT o estado...',
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF)),
                      filled: true,
                      fillColor: const Color(0xFFF3F4F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredOrders.isEmpty
                      ? const Center(
                          child: Text(
                            'No se encontraron órdenes de trabajo.',
                            style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            final order = filteredOrders[index];
                            return _buildOrderCard(context, order, userSession?.role ?? '');
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildOrderCard(BuildContext context, WorkOrder order, String userRole) {
    final deliveryStr = DateFormat('dd/MM/yyyy').format(order.deliveryDate);
    
    final statusColor = _statusColor(order.status);
    final priorityColor = _priorityColor(order.priority);

    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WorkOrderDetailPage(orderId: order.id),
            ),
          );
          _refreshList(); 
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  Expanded(
                    child: Text(
                      order.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: statusColor, width: 1.0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4), 

              
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black, 
                  ),
                  children: [
                    const TextSpan(text: 'Prioridad: '),
                    TextSpan(
                      text: order.priority.name.toUpperCase(),
                      style: TextStyle(
                        
                        color: priorityColor.withValues(alpha: 0.8), 
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16), 

              
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      icon: Icons.person_outline_rounded,
                      label: 'ENCARGADO',
                      value: order.workerRut 
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      icon: Icons.calendar_month_outlined,
                      label: 'ENTREGA',
                      value: deliveryStr,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF9CA3AF), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF9CA3AF),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _statusColor(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.pendiente => const Color(0xFF1F618D),
        WorkOrderStatus.enProceso => const Color(0xFFD35400),
        WorkOrderStatus.detenida => const Color(0xFFC0392B),
        WorkOrderStatus.finalizada => const Color(0xFF27AE60),
      };

  Color _priorityColor(Priority priority) {
    switch (priority) {
      case Priority.alta:
        return const Color(0xFFD32F2F); // Un rojo más elegante y menos brillante
      case Priority.media:
        return const Color(0xFFF57C00); // Un naranja tipo ámbar que no satura
      case Priority.baja:
        return const Color(0xFF616161); // Un gris oscuro/neutro para que no sea verde
      
    }
  }
}
