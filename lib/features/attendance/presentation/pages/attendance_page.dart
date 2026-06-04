import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/attendance_mark.dart';
import '../viewmodels/attendance_viewmodel.dart';

class AttendancePage extends StatefulWidget {
  final String userRut;

  const AttendancePage({super.key, required this.userRut});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  @override
  void initState() {
    super.initState();
    // Cargar la última marca registrada de la base de datos para recuperar el estado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceViewModel>().loadLastMark(widget.userRut);
    });
  }

  String _formatDateTime(DateTime dateTime) {
    // Estandarizar fecha a hora local del dispositivo para mostrarla al usuario
    final localTime = dateTime.toLocal();
    final day = localTime.day.toString().padLeft(2, '0');
    final month = localTime.month.toString().padLeft(2, '0');
    final year = localTime.year;
    final hour = localTime.hour.toString().padLeft(2, '0');
    final minute = localTime.minute.toString().padLeft(2, '0');
    final second = localTime.second.toString().padLeft(2, '0');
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
      } else {
        // Mostrar error únicamente en el SnackBar que se autodescarta
        final cleanMsg = viewModel.errorMessage?.replaceAll('Exception: ', '') ?? 'Ocurrió un error inesperado';
        _showSafeSnackBar(cleanMsg, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Banner permanente si la app detecta que no hay conexión a internet
              if (viewModel.isOffline)
                Container(
                  color: Colors.amber.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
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
                      // Datos del Trabajador Card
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

                      // Tarjeta de Estado de Asistencia (Feedback persistente e interactivo)
                      _buildStatusCard(viewModel),

                      const SizedBox(height: 20),

                      // Card de Acciones (Botones de Marcado)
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
                                    // Botón Entrada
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
                                    // Botón Salida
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
