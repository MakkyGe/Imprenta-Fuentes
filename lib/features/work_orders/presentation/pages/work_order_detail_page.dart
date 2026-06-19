import 'package:flutter/material.dart';
import 'package:imprenta_fuentes/features/work_orders/presentation/pages/work_order_form_page.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../auth/presentation/viewmodels/login_viewmodel.dart';
import '../../domain/entities/work_order.dart';
import '../viewmodels/work_orders_viewmodel.dart';
import '../../../../core/errors/work_order_exceptions.dart';

class WorkOrderDetailPage extends StatefulWidget {
  final String orderId;

  const WorkOrderDetailPage({super.key, required this.orderId});

  @override
  State<WorkOrderDetailPage> createState() => _WorkOrderDetailPageState();
}

class _WorkOrderDetailPageState extends State<WorkOrderDetailPage> {

  bool _isUpdatingStatus = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkOrdersViewModel>().loadWorkOrderDetails(widget.orderId);
    });
  }

  Future<void> _changeStatus(WorkOrderStatus newStatus, WorkOrder order, String rut, String role) async {


    if (_isUpdatingStatus) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    final viewModel = context.read<WorkOrdersViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    try {
      await viewModel.updateOrderStatus(
        orderId: order.id,
        newStatus: newStatus,
        userRut: rut,
        userRole: role,
        expectedVersion: order.version,
      );
      
      _showSnackBar(messenger, 'Estado actualizado exitosamente.', Colors.green);
    } on ConcurrencyException catch (e) {
      
      _showSnackBar(messenger, e.message, Colors.red.shade800);
     
      await viewModel.loadWorkOrderDetails(widget.orderId);
    } on InvalidTransitionException catch (e) {
      _showSnackBar(messenger, e.message, Colors.amber.shade900);
    } on UnauthorizedActionException catch (e) {
      _showSnackBar(messenger, e.message, Colors.red.shade800);
    } catch (e) {
      _showSnackBar(messenger, e.toString(), Colors.red.shade800);
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingStatus = false;
        });
      }
    }
  }

  void _showSnackBar(ScaffoldMessengerState messenger, String message, Color color) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userSession = context.watch<LoginViewModel>().currentUser;
    final viewModel = context.watch<WorkOrdersViewModel>();
    final order = viewModel.selectedWorkOrder;

    final String userRut = userSession?.rut ?? '';
    final String userRole = userSession?.role ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            viewModel.clearSelectedWorkOrder();
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Detalle de la Orden',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),

        actions: [
          
          if (userRole == 'Jefe' || userRole == 'Administrador')
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: Color(0xFF1A1A2E)),
              onPressed: () {

                if (order != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      
                      builder: (context) => WorkOrderFormPage(workOrder: order), 
                    ),
                  );
                }
                
               
              },
            ),
        ],


        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: viewModel.isLoading && order == null
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1A5276)))
          : order == null
              ? Center(
                  child: Text(
                    viewModel.errorMessage ?? 'No se pudo cargar el detalle.',
                    style: const TextStyle(color: Color(0xFF6B7280)),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => viewModel.loadWorkOrderDetails(widget.orderId),
                  color: const Color(0xFF1A5276),
                  child: ListView(
                    padding: const EdgeInsets.all(20.0),
                    children: [
                      _buildHeaderCard(order),
                      const SizedBox(height: 20),
                      _buildDetailsCard(order),
                      const SizedBox(height: 20),
                      
                      if (_canEditStatus(order, userRut, userRole)) ...[
                        _buildStatusControlCard(order, userRut, userRole),
                        const SizedBox(height: 20),
                      ] else if (order.status == WorkOrderStatus.finalizada) ...[
                        _buildFinalizedBanner(),
                        const SizedBox(height: 20),
                      ],
                      _buildHistoryCard(order),
                    ],
                  ),
                ),
    );
  }

  
  bool _canEditStatus(WorkOrder order, String userRut, String userRole) {
    if (order.status == WorkOrderStatus.finalizada) return false;
    if (userRole == 'Jefe' || userRole == 'Administrador') return true;
    if (userRole == 'Operario' && order.workerRut == userRut) return true;
    return false;
  }

  Widget _buildHeaderCard(WorkOrder order) {
    final statusColor = _statusColor(order.status);
    final priorityColor = _priorityColor(order.priority);

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Prioridad ${order.priority.name.toUpperCase()}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: priorityColor,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              order.description,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.tag_rounded, size: 16, color: Color(0xFF9CA3AF)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'ID Orden: ${order.id}',
                    style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.history_toggle_off_rounded, size: 16, color: Color(0xFF9CA3AF)),
                const SizedBox(width: 6),
                Text(
                  'Versión: ${order.version}',
                  style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(WorkOrder order) {
    final creationStr = DateFormat('dd/MM/yyyy HH:mm').format(order.creationDate);
    final deliveryStr = DateFormat('dd/MM/yyyy').format(order.deliveryDate);

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información de la Orden',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const Divider(height: 24, color: Color(0xFFE5E7EB)),
            _buildDetailRow(
              icon: Icons.person_outline_rounded,
              label: 'OPERARIO ENCARGADO',
              value: order.workerRut,
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              icon: Icons.calendar_today_rounded,
              label: 'FECHA DE CREACIÓN',
              value: creationStr,
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              icon: Icons.event_available_rounded,
              label: 'FECHA LÍMITE DE ENTREGA',
              value: deliveryStr,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusControlCard(WorkOrder order, String rut, String role) {
    final allowedStatuses = _getAllowedTransitions(order.status);

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cambiar Estado',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Selecciona la siguiente acción respetando el flujo de trabajo.',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
            const Divider(height: 24, color: Color(0xFFE5E7EB)),
            if (allowedStatuses.isEmpty)
              const Text(
                'No hay transiciones válidas disponibles desde este estado.',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontStyle: FontStyle.italic),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: allowedStatuses.map((status) {
                  final statusName = _getStatusDisplayName(status);
                  final color = _statusColor(status);

                  return ElevatedButton.icon(
          
                    onPressed: _isUpdatingStatus ? null : () => _changeStatus(status, order, rut, role),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                   
                    icon: _isUpdatingStatus
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white, 
                            ),
                          )
                        : Icon(_getStatusIcon(status), size: 18),
                    label: Text(
                      statusName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinalizedBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA9DFBF)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Color(0xFF27AE60), size: 30),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Orden Finalizada',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF1E8449),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Esta orden de trabajo ha sido concluida y no permite más cambios de estado.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF2E4053)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(WorkOrder order) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Historial de Cambios',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const Divider(height: 24, color: Color(0xFFE5E7EB)),
            if (order.historial.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'No hay registros de cambios para esta orden.',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontStyle: FontStyle.italic),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: order.historial.length,
                separatorBuilder: (context, index) => const Divider(height: 20, color: Color(0xFFF3F4F6)),
                itemBuilder: (context, index) {
                  
                  final historyItem = order.historial[order.historial.length - 1 - index];
                  final fechaStr = DateFormat('dd/MM/yyyy HH:mm').format(historyItem.fecha);
                  final statusName = _getStatusDisplayNameFromString(historyItem.nuevoEstado);

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _statusColorFromString(historyItem.nuevoEstado),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estado cambiado a: $statusName',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Modificado por RUT: ${historyItem.usuarioId}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        fechaStr,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF9CA3AF), size: 20),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF9CA3AF),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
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

  List<WorkOrderStatus> _getAllowedTransitions(WorkOrderStatus current) => switch (current) {
        WorkOrderStatus.pendiente => [WorkOrderStatus.enProceso],
        WorkOrderStatus.enProceso => [WorkOrderStatus.detenida, WorkOrderStatus.finalizada],
        WorkOrderStatus.detenida => [WorkOrderStatus.enProceso],
        WorkOrderStatus.finalizada => [],
      };

  String _getStatusDisplayName(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.pendiente => 'Pendiente',
        WorkOrderStatus.enProceso => 'Iniciar Trabajo',
        WorkOrderStatus.detenida => 'Detener Trabajo',
        WorkOrderStatus.finalizada => 'Finalizar Orden',
      };

  String _getStatusDisplayNameFromString(String statusStr) => switch (statusStr) {
        'pendiente' => 'Pendiente',
        'enProceso' => 'En Proceso',
        'detenida' => 'Detenida',
        'finalizada' => 'Finalizada',
        _ => statusStr,
      };

  IconData _getStatusIcon(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.pendiente => Icons.hourglass_empty_rounded,
        WorkOrderStatus.enProceso => Icons.play_arrow_rounded,
        WorkOrderStatus.detenida => Icons.pause_rounded,
        WorkOrderStatus.finalizada => Icons.check_rounded,
      };

  Color _statusColor(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.pendiente => const Color(0xFF1F618D),
        WorkOrderStatus.enProceso => const Color(0xFFD35400),
        WorkOrderStatus.detenida => const Color(0xFFC0392B),
        WorkOrderStatus.finalizada => const Color(0xFF27AE60),
      };

  Color _statusColorFromString(String statusStr) => switch (statusStr) {
        'pendiente' => const Color(0xFF1F618D),
        'enProceso' => const Color(0xFFD35400),
        'detenida' => const Color(0xFFC0392B),
        'finalizada' => const Color(0xFF27AE60),
        _ => const Color(0xFF9CA3AF),
      };

  Color _priorityColor(Priority priority) => switch (priority) {
        Priority.baja => const Color(0xFF27AE60),
        Priority.media => const Color(0xFFD35400),
        Priority.alta => const Color(0xFFC0392B),
      };
}
