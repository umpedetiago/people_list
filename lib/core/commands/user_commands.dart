import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../repository/user_repository.dart';
import '../services/api_service.dart';
import 'command.dart';

/// Comando para buscar um usuário aleatório da API
class FetchRandomUserCommand extends Command {
  final ApiService _apiService;
  UserModel? _fetchedUser;

  FetchRandomUserCommand(this._apiService);

  @override
  String get description => 'Buscar usuário aleatório da API';

  @override
  bool get canUndo => false; // Não pode desfazer uma busca da API

  @override
  Future<void> execute() async {
    try {
      _fetchedUser = await _apiService.getRandomUser();

      debugPrint(
        'FetchRandomUserCommand: Usuário ${_fetchedUser!.fullName} obtido com sucesso',
      );
    } catch (e) {
      debugPrint('FetchRandomUserCommand: Erro ao buscar usuário - $e');
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    throw UnsupportedError('Não é possível desfazer uma busca da API');
  }

  /// Retorna o usuário obtido
  UserModel? get fetchedUser => _fetchedUser;
}

/// Comando para buscar múltiplos usuários
class FetchMultipleUsersCommand extends Command {
  final ApiService _apiService;
  final int _count;
  List<UserModel> _fetchedUsers = [];

  FetchMultipleUsersCommand(this._apiService, this._count);

  @override
  String get description => 'Buscar $_count usuários aleatórios da API';

  @override
  bool get canUndo => false;

  @override
  Future<void> execute() async {
    try {
      _fetchedUsers = await _apiService.getRandomUsers(_count);

      debugPrint(
        'FetchMultipleUsersCommand: ${_fetchedUsers.length} usuários obtidos com sucesso',
      );
    } catch (e) {
      debugPrint('FetchMultipleUsersCommand: Erro ao buscar usuários - $e');
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    throw UnsupportedError('Não é possível desfazer uma busca da API');
  }

  /// Retorna os usuários obtidos
  List<UserModel> get fetchedUsers => List.unmodifiable(_fetchedUsers);
}

/// Comando para carregar usuários salvos
class LoadUsersCommand extends Command {
  final UserRepository _userRepository;
  List<UserModel> _loadedUsers = [];

  LoadUsersCommand(this._userRepository);

  @override
  String get description => 'Carregar usuários salvos';

  @override
  bool get canUndo => false;

  @override
  Future<void> execute() async {
    try {
      _loadedUsers = await _userRepository.getAllUsers();
      debugPrint(
        'LoadUsersCommand: ${_loadedUsers.length} usuários carregados',
      );
    } catch (e) {
      debugPrint('LoadUsersCommand: Erro ao carregar usuários - $e');
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    throw UnsupportedError('Não é possível desfazer um carregamento');
  }

  /// Retorna os usuários carregados
  List<UserModel> get loadedUsers => List.unmodifiable(_loadedUsers);
}

/// Comando para carregar usuários salvos
class LoadSavedUsersCommand extends Command {
  final UserRepository _userRepository;
  List<UserModel> _savedUsers = [];

  LoadSavedUsersCommand(this._userRepository);

  @override
  String get description => 'Carregar usuários salvos';

  @override
  bool get canUndo => false;

  @override
  Future<void> execute() async {
    try {
      _savedUsers = await _userRepository.getSavedUsers();
      debugPrint(
        'LoadSavedUsersCommand: ${_savedUsers.length} usuários salvos carregados',
      );
    } catch (e) {
      debugPrint(
        'LoadSavedUsersCommand: Erro ao carregar usuários salvos - $e',
      );
      rethrow;
    }
  }

  @override
  Future<void> undo() async {
    throw UnsupportedError('Não é possível desfazer um carregamento');
  }

  /// Retorna os usuários salvos carregados
  List<UserModel> get savedUsers => List.unmodifiable(_savedUsers);
}
