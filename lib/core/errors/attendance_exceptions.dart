

class ConsecutivePunchException implements Exception {
  final String message;
  ConsecutivePunchException([this.message = 'No puedes registrar dos entradas consecutivas sin una salida previa.']);

  @override
  String toString() => message;
}

class CooldownException implements Exception {
  final String message;
  CooldownException([this.message = 'Debes esperar al menos 2 minutos entre marcas.']);

  @override
  String toString() => message;
}

class CheckInRequiredException implements Exception {
  final String message;
  CheckInRequiredException([this.message = 'No puedes registrar una salida sin haber registrado una entrada previamente.']);

  @override
  String toString() => message;
}