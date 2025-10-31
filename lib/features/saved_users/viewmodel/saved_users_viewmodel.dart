import 'package:flutter/foundation.dart';

import '../../../core/commands/command_manager.dart';
import '../../../core/commands/save_commands.dart';
import '../../../core/commands/user_commands.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/models/user_model.dart';
import '../../../core/repository/user_repository.dart';
import '../../home/viewmodel/home_viewmodel.dart';

class SavedUsersViewModel extends ChangeNotifier {
  final UserRepository _userRepository;
  final CommandManager _commandManager;

  List<UserModel> _savedUsers = [];
  bool _isLoading = false;
  String? _error;

  SavedUsersViewModel(this._userRepository, this._commandManager) {
    loadSavedUsers();
  }

  /// Getters
  List<UserModel> get savedUsers => List.unmodifiable(_savedUsers);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;
  bool get isEmpty => _savedUsers.isEmpty;
  bool get canUndo => _commandManager.canUndo;
  bool get isExecutingCommand => _commandManager.isExecuting;

  /// Carrega os usuários salvos usando Command
  Future<void> loadSavedUsers() async {
    _setLoading(true);
    try {
      final command = LoadSavedUsersCommand(_userRepository);
      final result = await _commandManager.executeCommand<List<UserModel>>(
        command,
      );

      if (result.success) {
        _savedUsers = List<UserModel>.from(command.savedUsers);
        _clearError();
        notifyListeners();
      } else {
        _setError('Erro ao carregar usuários salvos: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao carregar usuários salvos: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Remove um usuário dos salvos usando Command
  Future<void> removeUser(UserModel user) async {
    _setLoading(true);
    try {
      final command = RemoveUserCommand(_userRepository, user);
      final result = await _commandManager.executeCommand(command);

      if (result.success) {
        _savedUsers.removeWhere((u) => u.email == user.email);
        _clearError();
        notifyListeners();
      } else {
        _setError('Erro ao remover usuário: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao remover usuário: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Limpa todos os usuários salvos usando Command
  Future<void> clearAllSavedUsers() async {
    _setLoading(true);
    try {
      final command = ClearSavedUsersCommand(_userRepository);
      final result = await _commandManager.executeCommand(command);

      if (result.success) {
        _savedUsers.clear();
        _clearError();
        notifyListeners();
        // Sincroniza a Home: marca todos como não salvos
        final homeVm = injector.get<HomeViewModel>();
        homeVm.markAllAsUnsaved();
      } else {
        _setError('Erro ao limpar usuários salvos: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao limpar usuários salvos: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Verifica se um usuário está salvo
  Future<bool> isUserSaved(UserModel user) async {
    try {
      return await _userRepository.isUserSaved(user);
    } catch (e) {
      _setError('Erro ao verificar se usuário está salvo: $e');
      return false;
    }
  }

  /// Desfaz o último comando
  Future<void> undoLastCommand() async {
    try {
      final result = await _commandManager.undoLastCommand();

      if (result.success) {
        // Recarrega os usuários salvos para refletir a mudança
        await loadSavedUsers();
      } else {
        _setError('Erro ao desfazer comando: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao desfazer comando: $e');
    }
  }

  /// Limpa o histórico de comandos
  void clearCommandHistory() {
    _commandManager.clearHistory();
    notifyListeners();
  }

  /// Define o estado de loading
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Define um erro
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  /// Limpa o erro
  void _clearError() {
    _error = null;
    notifyListeners();
  }

  /// Limpa o erro atual
  void clearError() {
    _clearError();
  }
}
