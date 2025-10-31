import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/commands/command_manager.dart';
import '../../../core/commands/save_commands.dart';
import '../../../core/commands/user_commands.dart';
import '../../../core/models/user_model.dart';
import '../../../core/repository/user_repository.dart';
import '../../../core/services/api_service.dart';
import '../../../core/utils/ticker_service.dart';

class HomeViewModel extends ChangeNotifier {
  final UserRepository _userRepository;
  final ApiService _apiService;
  final TickerService _tickerService;
  final CommandManager _commandManager;

  List<UserModel> _users = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<UserModel>? _userSubscription;

  HomeViewModel(
    this._userRepository,
    this._apiService,
    this._tickerService,
    this._commandManager,
  ) {
    _initializeViewModel();
  }

  /// Getters
  List<UserModel> get users => List.unmodifiable(_users);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;
  bool get canUndo => _commandManager.canUndo;
  bool get isExecutingCommand => _commandManager.isExecuting;

  /// Inicializa o ViewModel
  Future<void> _initializeViewModel() async {
    await loadUsers();
    _startListeningToTicker();
    _startTicker();
  }

  /// Carrega os usuários salvos localmente usando Command
  Future<void> loadUsers() async {
    _setLoading(true);
    try {
      final command = LoadSavedUsersCommand(_userRepository);
      final result = await _commandManager.executeCommand<List<UserModel>>(
        command,
      );

      if (result.success) {
        _users = List<UserModel>.from(
          command.savedUsers.map((u) => u.copyWith(isSaved: true)),
        );
        _clearError();
        notifyListeners();
      } else {
        _setError('Erro ao carregar usuários salvos: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao carregar usuários: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Inicia a escuta do stream de usuários do TickerService
  void _startListeningToTicker() {
    _userSubscription = _tickerService.userStream.listen(
      (user) {
        _addUserToList(user);
      },
      onError: (error) {
        _setError('Erro no ticker: $error');
      },
    );
  }

  /// Inicia o ticker para buscar usuários automaticamente
  void _startTicker() {
    _tickerService.startTicker();
  }

  /// Inicia o ticker
  void startTicker() {
    _tickerService.startTicker();
  }

  /// Para o ticker
  void stopTicker() {
    _tickerService.stopTicker();
  }

  /// Pausa o ticker e aguarda comandos em execução finalizarem
  Future<void> pauseBackgroundWorkForNavigation() async {
    stopTicker();
    // Aguarda até que nenhum comando esteja em execução
    while (_commandManager.isExecuting) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Adiciona um usuário à lista e notifica os listeners
  void _addUserToList(UserModel user) {
    // Verifica se o usuário já existe na lista
    final existingIndex = _users.indexWhere((u) => u.email == user.email);

    if (existingIndex == -1) {
      _users.add(user);
      notifyListeners();
    }
  }

  /// Busca um usuário imediatamente usando Command
  Future<void> fetchUserNow() async {
    _setLoading(true);
    try {
      final command = FetchRandomUserCommand(_apiService);
      final result = await _commandManager.executeCommand<UserModel>(command);

      if (result.success) {
        final user = command.fetchedUser;
        if (user != null) {
          _addUserToList(user);
        }
        _clearError();
      } else {
        _setError('Erro ao buscar usuário: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao buscar usuário: $e');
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

  /// Salva um usuário usando Command
  Future<void> saveUser(UserModel user) async {
    try {
      final command = SaveUserCommand(_userRepository, user);
      final result = await _commandManager.executeCommand(command);

      if (result.success) {
        final index = _users.indexWhere((u) => u.email == user.email);
        final updated = user.copyWith(isSaved: true);
        if (index != -1) {
          _users[index] = updated;
        } else {
          _users.add(updated);
        }
        notifyListeners();
      } else {
        _setError('Erro ao salvar usuário: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao salvar usuário: $e');
    } finally {
      notifyListeners();
    }
  }

  /// Remove um usuário da persistência usando Command
  Future<void> removeUser(UserModel user) async {
    try {
      final command = RemoveUserCommand(_userRepository, user);
      final result = await _commandManager.executeCommand(command);

      if (result.success) {
        final index = _users.indexWhere((u) => u.email == user.email);
        final updated = user.copyWith(isSaved: false);
        if (index != -1) {
          _users[index] = updated;
        } else {
          _users.add(updated);
        }
        notifyListeners();
      } else {
        _setError('Erro ao remover usuário: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao remover usuário: $e');
    } finally {
      notifyListeners();
    }
  }

  /// Limpa todos os usuários da lista usando Command
  Future<void> clearAllUsers() async {
    _setLoading(true);
    try {
      // Novo comportamento: limpa apenas a lista em memória da Home.
      _users.clear();
      notifyListeners();
      _clearError();
    } catch (e) {
      _setError('Erro ao limpar usuários: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Marca todos os usuários da Home como não salvos (após limpar persistidos)
  void markAllAsUnsaved() {
    _users = _users.map((u) => u.copyWith(isSaved: false)).toList();
    notifyListeners();
  }

  /// Desfaz o último comando
  Future<void> undoLastCommand() async {
    try {
      final result = await _commandManager.undoLastCommand();

      if (result.success) {
        // Recarrega os usuários para refletir a mudança
        await loadUsers();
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

  /// Atualiza o status de salvo de um usuário na lista em memória (uso externo)
  void setUserSavedFlag(UserModel user, bool isSaved) {
    final index = _users.indexWhere((u) => u.email == user.email);
    if (index != -1) {
      _users[index] = _users[index].copyWith(isSaved: isSaved);
      notifyListeners();
    }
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

  @override
  void dispose() {
    _userSubscription?.cancel();
    _tickerService.dispose();
    super.dispose();
  }
}
