import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../repository/user_repository.dart';
import 'command.dart';

/// Comando para salvar um usuário
class SaveUserCommand extends Command {
  final UserRepository _userRepository;
  final UserModel _user;
  bool _wasAlreadySaved = false;

  SaveUserCommand(this._userRepository, this._user);

  @override
  String get description => 'Salvar usuário ${_user.fullName}';

  @override
  bool get canUndo => true;

  @override
  Future<void> execute() async {
    try {
      // Verifica se já está salvo
      _wasAlreadySaved = await _userRepository.isUserSaved(_user);

      if (!_wasAlreadySaved) {
        await _userRepository.saveUser(_user);
        debugPrint(
          'SaveUserCommand: Usuário ${_user.fullName} salvo com sucesso',
        );
      } else {
        debugPrint(
          'SaveUserCommand: Usuário ${_user.fullName} já estava salvo',
        );
      }
    } catch (e) {
      debugPrint('SaveUserCommand: Erro ao salvar usuário - $e');
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    try {
      if (!_wasAlreadySaved) {
        await _userRepository.removeUser(_user);
        debugPrint(
          'SaveUserCommand: Usuário ${_user.fullName} removido (undo)',
        );
      }
    } catch (e) {
      debugPrint('SaveUserCommand: Erro ao desfazer salvamento - $e');
      rethrow;
    }
  }
}

/// Comando para remover um usuário dos salvos
class RemoveUserCommand extends Command {
  final UserRepository _userRepository;
  final UserModel _user;
  bool _wasSaved = false;

  RemoveUserCommand(this._userRepository, this._user);

  @override
  String get description => 'Remover usuário ${_user.fullName} dos salvos';

  @override
  bool get canUndo => true;

  @override
  Future<void> execute() async {
    try {
      // Verifica se está salvo
      _wasSaved = await _userRepository.isUserSaved(_user);

      if (_wasSaved) {
        await _userRepository.removeUser(_user);
        debugPrint(
          'RemoveUserCommand: Usuário ${_user.fullName} removido dos salvos',
        );
      } else {
        debugPrint(
          'RemoveUserCommand: Usuário ${_user.fullName} não estava salvo',
        );
      }
    } catch (e) {
      debugPrint('RemoveUserCommand: Erro ao remover usuário - $e');
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    try {
      if (_wasSaved) {
        await _userRepository.saveUser(_user);
        debugPrint(
          'RemoveUserCommand: Usuário ${_user.fullName} salvo novamente (undo)',
        );
      }
    } catch (e) {
      debugPrint('RemoveUserCommand: Erro ao desfazer remoção - $e');
      rethrow;
    }
  }
}

/// Comando para remover um usuário da lista geral
class RemoveUserFromListCommand extends Command {
  final UserRepository _userRepository;
  final UserModel _user;
  bool _wasInList = false;

  RemoveUserFromListCommand(this._userRepository, this._user);

  @override
  String get description => 'Remover usuário ${_user.fullName} da lista';

  @override
  bool get canUndo => true;

  @override
  Future<void> execute() async {
    try {
      // Verifica se está na lista
      final allUsers = await _userRepository.getAllUsers();
      _wasInList = allUsers.any((u) => u.email == _user.email);

      if (_wasInList) {
        await _userRepository.removeUserFromList(_user);
        debugPrint(
          'RemoveUserFromListCommand: Usuário ${_user.fullName} removido da lista',
        );
      } else {
        debugPrint(
          'RemoveUserFromListCommand: Usuário ${_user.fullName} não estava na lista',
        );
      }
    } catch (e) {
      debugPrint(
        'RemoveUserFromListCommand: Erro ao remover usuário da lista - $e',
      );
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    try {
      if (_wasInList) {
        await _userRepository.addUserToList(_user);
        debugPrint(
          'RemoveUserFromListCommand: Usuário ${_user.fullName} adicionado novamente à lista (undo)',
        );
      }
    } catch (e) {
      debugPrint(
        'RemoveUserFromListCommand: Erro ao desfazer remoção da lista - $e',
      );
      rethrow;
    }
  }
}

/// Comando para limpar todos os usuários salvos
class ClearSavedUsersCommand extends Command {
  final UserRepository _userRepository;
  List<UserModel> _clearedUsers = [];

  ClearSavedUsersCommand(this._userRepository);

  @override
  String get description => 'Limpar todos os usuários salvos';

  @override
  bool get canUndo => true;

  @override
  Future<void> execute() async {
    try {
      // Salva a lista atual antes de limpar
      _clearedUsers = await _userRepository.getSavedUsers();

      await _userRepository.clearSavedUsers();
      debugPrint(
        'ClearSavedUsersCommand: ${_clearedUsers.length} usuários salvos removidos',
      );
    } catch (e) {
      debugPrint('ClearSavedUsersCommand: Erro ao limpar usuários salvos - $e');
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    try {
      // Restaura todos os usuários que foram removidos
      for (final user in _clearedUsers) {
        await _userRepository.saveUser(user);
      }
      debugPrint(
        'ClearSavedUsersCommand: ${_clearedUsers.length} usuários salvos restaurados (undo)',
      );
    } catch (e) {
      debugPrint('ClearSavedUsersCommand: Erro ao desfazer limpeza - $e');
      rethrow;
    }
  }
}

/// Comando para limpar todos os usuários da lista geral
class ClearAllUsersCommand extends Command {
  final UserRepository _userRepository;
  List<UserModel> _clearedUsers = [];

  ClearAllUsersCommand(this._userRepository);

  @override
  String get description => 'Limpar todos os usuários da lista';

  @override
  bool get canUndo => true;

  @override
  Future<void> execute() async {
    try {
      // Salva a lista atual antes de limpar
      _clearedUsers = await _userRepository.getAllUsers();

      await _userRepository.clearAllUsers();
      debugPrint(
        'ClearAllUsersCommand: ${_clearedUsers.length} usuários removidos da lista',
      );
    } catch (e) {
      debugPrint('ClearAllUsersCommand: Erro ao limpar lista de usuários - $e');
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    try {
      // Restaura todos os usuários que foram removidos
      for (final user in _clearedUsers) {
        await _userRepository.addUserToList(user);
      }
      debugPrint(
        'ClearAllUsersCommand: ${_clearedUsers.length} usuários restaurados na lista (undo)',
      );
    } catch (e) {
      debugPrint(
        'ClearAllUsersCommand: Erro ao desfazer limpeza da lista - $e',
      );
      rethrow;
    }
  }
}
