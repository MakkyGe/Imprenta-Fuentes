

class InvalidDateException implements Exception {
  final String message;
  InvalidDateException([this.message = 'La fecha de entrega no puede ser anterior a la fecha de creación.']);
  @override
  String toString() => message;
}

class WorkerNotAvailableException implements Exception {
  final String message;
  WorkerNotAvailableException([this.message = 'El operario asignado no existe o no se encuentra disponible actualmente.']);
  @override
  String toString() => message;
}