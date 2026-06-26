import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/attendance_mark.dart';
import '../viewmodels/attendance_viewmodel.dart';

class AttendancePage extends StatefulWidget {
  final String userRut;
  final String userRole;

  const AttendancePage({super.key, required this.userRut, required this.userRole});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<AttendanceViewModel>();
      vm.loadLastMark(widget.userRut);
      if (widget.userRole == 'Jefe') {
        vm.loadStaffAttendance();
      }
    });
  }

  String _formatDateTime(DateTime dateTime) {
    final chileTime = dateTime.isUtc 
        ? dateTime.subtract(const Duration(hours: 4)) 
        : dateTime.toUtc().subtract(const Duration(hours: 4));

    final day = chileTime.day.toString().padLeft(2, '0');
    final month = chileTime.month.toString().padLeft(2, '0');
    final year = chileTime.year;
    final hour = chileTime.hour.toString().padLeft(2, '0');
    final minute = chileTime.minute.toString().padLeft(2, '0');
    final second = chileTime.second.toString().padLeft(2, '0');
    return "$day/$month/$year $hour:$minute:$second";
  }

  void _showSafeSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFD32F2F) : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _handlePunch(AttendanceViewModel viewModel, MarkType type) async {
    final success = await viewModel.registerPunch(widget.userRut, type);
    if (mounted) {
      if (success) {
        final actionText = type == MarkType.entrada ? "Entrada" : "Salida";
        _showSafeSnackBar("$actionText registrada correctamente.", isError: false);
        if (widget.userRole == 'Jefe') {
          viewModel.loadStaffAttendance();
        }
      } else {
        final cleanMsg = viewModel.errorMessage?.replaceAll('Exception: ', '') ?? 'Ocurrió un error inesperado';
        _showSafeSnackBar(cleanMsg, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bool isJefe = widget.userRole == 'Jefe';

    if (isJefe) {
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () {
                Navigator.maybePop(context);
              },
            ),
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Panel de Asistencia',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  'Registrar marca personal y supervisar personal',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Icon(Icons.co_present_outlined, color: colors.primary, size: 26),
              ),
            ],
            bottom: const TabBar(
              labelColor: Color(0xFF1A5276),
              unselectedLabelColor: Color(0xFF6B7280),
              indicatorColor: Color(0xFF1A5276),
              tabs: [
                Tab(icon: Icon(Icons.touch_app_outlined), text: 'Mi Marcado'),
                Tab(icon: Icon(Icons.assignment_outlined), text: 'Historial del Personal'),
              ],
            ),
          ),
          body: Consumer<AttendanceViewModel>(
            builder: (context, viewModel, child) {
              return TabBarView(
                children: [
                  _buildPersonalPunchContent(viewModel),
                  _buildStaffHistoryContent(viewModel),
                ],
              );
            },
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            Navigator.maybePop(context);
          },
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Registro de Asistencia',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            Text(
              'Marca tu entrada y salida diaria',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.co_present_outlined, color: colors.primary, size: 26),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: Consumer<AttendanceViewModel>(
        builder: (context, viewModel, child) {
          return _buildPersonalPunchContent(viewModel);
        },
      ),
    );
  }

  Widget _buildPersonalPunchContent(AttendanceViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (viewModel.isOffline)
          Container(
            color: Colors.amber.shade700,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: const Row(
              children: [
                Icon(
                  Icons.wifi_off_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Modo sin conexión: Las marcas se guardarán en tu teléfono y se subirán automáticamente al recuperar red.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                Card(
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
                          'Datos del Trabajador',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        const Divider(height: 24, color: Color(0xFFE5E7EB)),
                        _buildDetailRow(
                          icon: Icons.badge_outlined,
                          label: 'RUT EN SESIÓN',
                          value: widget.userRut,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _buildStatusCard(viewModel),
                const SizedBox(height: 20),
                Card(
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
                          'Acciones de Marcado',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E),
                          ),
                        ),
                        const Divider(height: 24, color: Color(0xFFE5E7EB)),
                        if (viewModel.isLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Column(
                                children: [
                                  CircularProgressIndicator(
                                    color: Color(0xFF1A5276),
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Procesando marca, por favor espere...',
                                    style: TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextButton.icon(
                                onPressed: () => _handlePunch(viewModel, MarkType.entrada),
                                icon: const Icon(Icons.login_rounded, size: 20, color: Color(0xFF2E7D32)),
                                label: const Text(
                                  'Registrar Entrada',
                                  style: TextStyle(
                                    color: Color(0xFF2E7D32),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0xFFE8F5E9),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextButton.icon(
                                onPressed: () => _handlePunch(viewModel, MarkType.salida),
                                icon: const Icon(Icons.logout_rounded, size: 20, color: Color(0xFFE65100)),
                                label: const Text(
                                  'Registrar Salida',
                                  style: TextStyle(
                                    color: Color(0xFFE65100),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFF3E0),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStaffHistoryContent(AttendanceViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1A5276)),
      );
    }

    if (viewModel.allAttendanceRecords.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => viewModel.loadStaffAttendance(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            alignment: Alignment.center,
            child: const Text(
              'No hay marcas de asistencia registradas.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => viewModel.loadStaffAttendance(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.allAttendanceRecords.length,
        itemBuilder: (context, index) {
          final record = viewModel.allAttendanceRecords[index];
          final isEntrada = record.type == MarkType.entrada;

          return Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: isEntrada ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                child: Icon(
                  isEntrada ? Icons.login_rounded : Icons.logout_rounded,
                  color: isEntrada ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                ),
              ),
              title: Text(
                'RUT: ${record.userId}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Tipo: ${isEntrada ? "Entrada" : "Salida"}',
                  style: TextStyle(color: isEntrada ? const Color(0xFF2E7D32) : const Color(0xFFE65100), fontSize: 13),
                ),
              ),
              trailing: Text(
                _formatDateTime(record.timestamp).split(' ')[1],
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF374151)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(AttendanceViewModel viewModel) {
    if (viewModel.lastMark == null) {
      return Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: Color(0xFF9CA3AF), size: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sin Registro Activo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'No tienes registros de marcas previos hoy.',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isEntrada = viewModel.lastMark!.type == MarkType.entrada;
    final cardColor = isEntrada ? const Color(0xFFE8F5E9) : const Color(0xFFF3F4F6);
    final borderColor = isEntrada ? const Color(0xFFA5D6A7) : const Color(0xFFE5E7EB);
    final titleColor = isEntrada ? const Color(0xFF1B5E20) : const Color(0xFF374151);
    final subtitleColor = isEntrada ? const Color(0xFF2E7D32) : const Color(0xFF6B7280);
    final iconColor = isEntrada ? const Color(0xFF2E7D32) : const Color(0xFF9CA3AF);
    final icon = isEntrada ? Icons.play_circle_filled_rounded : Icons.stop_circle_rounded;

    final title = isEntrada ? 'Entrada Registrada' : 'Salida Registrada';
    final message = isEntrada
        ? 'Entrada activa registrada el ${_formatDateTime(viewModel.lastMark!.timestamp)}. Pendiente de registrar salida.'
        : 'Salida registrada el ${_formatDateTime(viewModel.lastMark!.timestamp)}. Listo para registrar entrada.';

    return Card(
      color: cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 12,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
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
                  fontSize: 11,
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
}