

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

class InvalidTransitionException implements Exception {
  final String message;
  InvalidTransitionException([this.message = 'Salto de estado ilógico. No se permite esta transición.']);
  @override
  String toString() => message;
}

class UnauthorizedActionException implements Exception {
  final String message;
  UnauthorizedActionException([this.message = 'No tienes permisos para modificar una tarea que ya está finalizada.']);
  @override
  String toString() => message;
}

class ConcurrencyException implements Exception {
  final String message;
  ConcurrencyException([this.message = 'Otra persona modificó esta orden. Recargando datos...']);
  @override
  String toString() => message;
}