import 'package:flutter/material.dart';

/// Modal de confirmación obligatorio que se muestra antes de enviar cambios
/// de permisos al servidor (cumple RNF11: acción crítica con confirmación
/// explícita y registro de auditoría).
///
/// Uso:
/// ```dart
/// final confirmed = await showDialog<bool>(
///   context: context,
///   barrierDismissible: false,
///   builder: (_) => SecurityConfirmationModal(roleName: 'JEFE'),
/// );
/// if (confirmed == true) { /* guardar */ }
/// ```
class SecurityConfirmationModal extends StatelessWidget {
  /// Nombre del rol cuyos permisos se van a modificar (en mayúsculas).
  final String roleName;

  const SecurityConfirmationModal({
    super.key,
    required this.roleName,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: _ModalCard(roleName: roleName),
    );
  }
}

class _ModalCard extends StatefulWidget {
  final String roleName;
  const _ModalCard({required this.roleName});

  @override
  State<_ModalCard> createState() => _ModalCardState();
}

class _ModalCardState extends State<_ModalCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _close(bool result) async {
    await _controller.reverse();
    if (mounted) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              _buildBody(),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Header con ícono de advertencia
  // -------------------------------------------------------------------------
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF8E1),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF9A825).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.security_outlined,
              color: Color(0xFFF9A825),
              size: 30,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Acción crítica de seguridad',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF92400E),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Cuerpo con descripción y advertencias
  // -------------------------------------------------------------------------
  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(
                  fontSize: 15, color: Color(0xFF1A1A2E), height: 1.5),
              children: [
                const TextSpan(text: '¿Está seguro de aplicar los cambios\nde permisos para el rol '),
                TextSpan(
                  text: widget.roleName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0056B3),
                  ),
                ),
                const TextSpan(text: '?'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _WarningItem(
            icon: Icons.bolt_outlined,
            color: const Color(0xFFF9A825),
            text: 'Los cambios se aplicarán inmediatamente a todos los usuarios activos con este rol.',
          ),
          const SizedBox(height: 8),
          _WarningItem(
            icon: Icons.logout_outlined,
            color: const Color(0xFFD32F2F),
            text: 'Si se revocan permisos críticos, los usuarios afectados cerrarán sesión automáticamente.',
          ),
          const SizedBox(height: 8),
          _WarningItem(
            icon: Icons.history_outlined,
            color: const Color(0xFF7C3AED),
            text: 'Esta acción quedará registrada en los logs de auditoría del sistema.',
          ),
          const SizedBox(height: 16),
          // Separador
          const Divider(color: Color(0xFFE5E7EB)),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Botones Aceptar / Cancelar
  // -------------------------------------------------------------------------
  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Row(
        children: [
          // Cancelar
          Expanded(
            child: OutlinedButton(
              onPressed: () => _close(false),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Aceptar
          Expanded(
            child: FilledButton(
              onPressed: () => _close(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0056B3),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Aceptar',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Item de advertencia reutilizable
// ---------------------------------------------------------------------------

class _WarningItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _WarningItem({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF4B5563),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}