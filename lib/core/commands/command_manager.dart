import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'command.dart';

/// Gerenciador de comandos que executa e controla o estado
class CommandManager extends ChangeNotifier {
  final List<Command> _commandHistory = [];
  final List<Command> _undoHistory = [];
  bool _isExecuting = false;

  /// Lista de comandos executados
  List<Command> get commandHistory => List.unmodifiable(_commandHistory);

  /// Lista de comandos que podem ser desfeitos
  List<Command> get undoHistory => List.unmodifiable(_undoHistory);

  /// Verifica se está executando algum comando
  bool get isExecuting => _isExecuting;

  /// Verifica se há comandos para desfazer
  bool get canUndo => _undoHistory.isNotEmpty;

  /// Último comando executado
  Command? get lastCommand =>
      _commandHistory.isNotEmpty ? _commandHistory.last : null;

  /// Executa um comando
  Future<CommandResult<T>> executeCommand<T>(Command command) async {
    if (_isExecuting) {
      return CommandResult<T>(
        success: false,
        error: 'Já existe um comando sendo executado',
        command: command,
      );
    }

    _isExecuting = true;
    _safeNotifyListeners();

    try {
      await command.execute();

      // Adiciona à lista de comandos executados
      _commandHistory.add(command);

      // Se pode ser desfeito, adiciona à lista de undo
      if (command.canUndo) {
        _undoHistory.add(command);
      }

      // Limita o histórico para evitar uso excessivo de memória
      _limitHistory();

      _safeNotifyListeners();

      return CommandResult<T>(success: true, command: command);
    } catch (e) {
      return CommandResult<T>(
        success: false,
        error: e.toString(),
        command: command,
      );
    } finally {
      _isExecuting = false;
      _safeNotifyListeners();
    }
  }

  /// Desfaz o último comando
  Future<CommandResult<void>> undoLastCommand() async {
    if (!canUndo) {
      return CommandResult<void>(
        success: false,
        error: 'Nenhum comando para desfazer',
        command: _undoHistory.last,
      );
    }

    final command = _undoHistory.removeLast();

    try {
      await command.undo();

      // Remove da lista de comandos executados
      _commandHistory.remove(command);

      _safeNotifyListeners();

      return CommandResult<void>(success: true, command: command);
    } catch (e) {
      // Se falhou ao desfazer, recoloca na lista
      _undoHistory.add(command);

      return CommandResult<void>(
        success: false,
        error: e.toString(),
        command: command,
      );
    }
  }

  /// Limpa todo o histórico de comandos
  void clearHistory() {
    _commandHistory.clear();
    _undoHistory.clear();
    _safeNotifyListeners();
  }

  /// Notifica listeners de forma segura, evitando chamadas durante o build
  void _safeNotifyListeners() {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      notifyListeners();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  /// Limita o tamanho do histórico
  void _limitHistory() {
    const maxHistorySize = 100;

    if (_commandHistory.length > maxHistorySize) {
      _commandHistory.removeRange(0, _commandHistory.length - maxHistorySize);
    }

    if (_undoHistory.length > maxHistorySize) {
      _undoHistory.removeRange(0, _undoHistory.length - maxHistorySize);
    }
  }

  /// Executa múltiplos comandos em sequência
  Future<List<CommandResult<dynamic>>> executeCommands(
    List<Command> commands,
  ) async {
    final results = <CommandResult<dynamic>>[];

    for (final command in commands) {
      final result = await executeCommand(command);
      results.add(result);

      // Se um comando falhou, para a execução
      if (!result.success) {
        break;
      }
    }

    return results;
  }

  /// Executa um comando com retry automático
  Future<CommandResult<T>> executeCommandWithRetry<T>(
    Command command, {
    int maxRetries = 3,
    Duration delay = const Duration(seconds: 1),
  }) async {
    int attempts = 0;

    while (attempts < maxRetries) {
      final result = await executeCommand<T>(command);

      if (result.success) {
        return result;
      }

      attempts++;

      if (attempts < maxRetries) {
        await Future.delayed(delay);
      }
    }

    return CommandResult<T>(
      success: false,
      error: 'Comando falhou após $maxRetries tentativas',
      command: command,
    );
  }
}
