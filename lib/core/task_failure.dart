class TaskFailure implements Exception {
  const TaskFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Devuelve un mensaje apto para el usuario, sin detalles técnicos.
String describeError(Object error) {
  if (error is TaskFailure) return error.message;
  return 'Ocurrió un problema inesperado.';
}
