

enum MarkType { entrada, salida }

class AttendanceMark {
  final String id;
  final String userId;
  final MarkType type;
  final DateTime timestamp;
  final bool isSynchronized;

  AttendanceMark({
    required this.id,
    required this.userId,
    required this.type,
    required this.timestamp,
    this.isSynchronized = false,
  });
}