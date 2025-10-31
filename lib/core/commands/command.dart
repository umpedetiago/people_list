/// Interface base para todos os comandos
abstract class Command {
  /// Executa o comando
  Future<void> execute();

  /// Desfaz o comando (opcional)
  Future<void> undo();

  /// Verifica se o comando pode ser desfeito
  bool get canUndo;

  /// Descrição do comando para logging
  String get description;
}

/// Resultado de execução de um comando
class CommandResult<T> {
  final bool success;
  final T? data;
  final String? error;
  final Command command;

  CommandResult({
    required this.success,
    this.data,
    this.error,
    required this.command,
  });

  bool get isSuccess => success;
  bool get isFailure => !success;
}

/// Exceção específica para comandos
class CommandException implements Exception {
  final String message;
  final Command command;
  final dynamic originalError;

  CommandException({
    required this.message,
    required this.command,
    this.originalError,
  });

  @override
  String toString() =>
      'CommandException: $message (Command: ${command.description})';
}
