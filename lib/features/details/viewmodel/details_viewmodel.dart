import 'package:flutter/foundation.dart';

import '../../../core/commands/command_manager.dart';
import '../../../core/commands/save_commands.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/models/user_model.dart';
import '../../../core/repository/user_repository.dart';
import '../../home/viewmodel/home_viewmodel.dart';

enum DetailsState { initial, loading, loaded, error, saving, removing }

class DetailsViewModel extends ChangeNotifier {
  final UserRepository _userRepository;
  final CommandManager _commandManager;
  final UserModel user;

  DetailsState _state = DetailsState.initial;
  bool _initialized = false;
  bool _isSaved = false;

  String? _error;

  DetailsViewModel(this._userRepository, this._commandManager, this.user);

  /// Getters
  DetailsState get state => _state;
  bool get isLoading => _state == DetailsState.loading;
  bool get isSaving => _state == DetailsState.saving;
  bool get isRemoving => _state == DetailsState.removing;
  bool get isLoaded => _state == DetailsState.loaded;
  bool get hasError => _state == DetailsState.error;
  bool get isSaved => _isSaved;
  String? get error => _error;
  bool get canUndo => _commandManager.canUndo;
  bool get isExecutingCommand => _commandManager.isExecuting;

  // /// Verifica se o usuário está salvo
  // Future<void> _checkIfUserIsSaved() async {
  //   try {
  //     _isSaved = await _userRepository.isUserSaved(user);
  //     _setState(DetailsState.loaded);
  //   } catch (e) {
  //     _setError('Erro ao verificar se usuário está salvo: $e');
  //   }
  // }

  /// Inicializa estado consultando persistência
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _setState(DetailsState.loading);
    try {
      final saved = await _userRepository.isUserSaved(user);
      _isSaved = saved;
      _clearError();
      _setState(DetailsState.loaded);
    } catch (e) {
      _setError('Erro ao carregar estado do usuário: $e');
    }
  }

  /// Salva o usuário usando Command
  Future<void> saveUser() async {
    _setState(DetailsState.saving);
    try {
      final command = SaveUserCommand(
        _userRepository,
        user.copyWith(isSaved: true),
      );
      final result = await _commandManager.executeCommand(command);

      if (result.success) {
        _isSaved = true;
        // Atualiza Home
        final homeVm = injector.get<HomeViewModel>();
        homeVm.setUserSavedFlag(user, true);
        _clearError();
        _setState(DetailsState.loaded);
      } else {
        _setError('Erro ao salvar usuário: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao salvar usuário: $e');
    } finally {
      notifyListeners();
    }
  }

  /// Remove o usuário dos salvos usando Command
  Future<void> removeUser() async {
    _setState(DetailsState.removing);
    try {
      final command = RemoveUserCommand(
        _userRepository,
        user.copyWith(isSaved: false),
      );
      final result = await _commandManager.executeCommand(command);

      if (result.success) {
        _isSaved = false;
        // Atualiza Home
        final homeVm = injector.get<HomeViewModel>();
        homeVm.setUserSavedFlag(user, false);
        _clearError();
        _setState(DetailsState.loaded);
      } else {
        _setError('Erro ao remover usuário: ${result.error}');
      }
    } catch (e) {
      _setError('Erro ao remover usuário: $e');
    } finally {
      notifyListeners();
    }
  }

  /// Alterna o estado de salvamento do usuário usando Command
  Future<void> toggleSave() async {
    if (user.isSaved) {
      await removeUser();
    } else {
      await saveUser();
    }
  }

  /// Define o estado atual
  void _setState(DetailsState state) {
    _state = state;
    notifyListeners();
  }

  /// Define um erro
  void _setError(String error) {
    _error = error;
    _setState(DetailsState.error);
  }

  /// Limpa o erro
  void _clearError() {
    _error = null;
    notifyListeners();
  }

  /// Limpa o erro atual (método público)
  void clearError() {
    _clearError();
  }
}
