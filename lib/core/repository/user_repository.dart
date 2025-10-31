import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';

class UserRepository {
  static const String _savedUsersKey = 'saved_users';
  static const String _allUsersKey = 'all_users';

  final ApiService _apiService;
  SharedPreferences? _prefs;

  UserRepository(this._apiService);

  /// Inicializa o SharedPreferences
  Future<void> _initPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Busca um usuário aleatório da API
  Future<UserModel> getRandomUser() async {
    return await _apiService.getRandomUser();
  }

  /// Salva um usuário na persistência local
  Future<void> saveUser(UserModel user) async {
    await _initPrefs();

    final savedUsers = await getSavedUsers();

    // Verifica se o usuário já existe (baseado no email)
    final existingIndex = savedUsers.indexWhere((u) => u.email == user.email);

    if (existingIndex == -1) {
      savedUsers.add(user);
      await _saveUsersToPrefs(savedUsers, _savedUsersKey);
    }
  }

  /// Remove um usuário da persistência local
  Future<void> removeUser(UserModel user) async {
    await _initPrefs();

    final savedUsers = await getSavedUsers();
    savedUsers.removeWhere((u) => u.email == user.email);

    await _saveUsersToPrefs(savedUsers, _savedUsersKey);
  }

  /// Verifica se um usuário está salvo
  Future<bool> isUserSaved(UserModel user) async {
    await _initPrefs();

    final savedUsers = await getSavedUsers();
    return savedUsers.any((u) => u.email == user.email);
  }

  /// Retorna todos os usuários salvos
  Future<List<UserModel>> getSavedUsers() async {
    await _initPrefs();

    final usersJson = _prefs!.getStringList(_savedUsersKey) ?? [];
    return usersJson
        .map((json) => UserModel.fromJson(jsonDecode(json)))
        .toList();
  }

  /// Adiciona um usuário à lista geral (todos os usuários obtidos da API)
  Future<void> addUserToList(UserModel user) async {
    await _initPrefs();

    final allUsers = await getAllUsers();

    final existingIndex = allUsers.indexWhere((u) => u.email == user.email);

    if (existingIndex == -1) {
      allUsers.add(user);
      await _saveUsersToPrefs(allUsers, _allUsersKey);
    }
  }

  /// Retorna todos os usuários da lista geral
  Future<List<UserModel>> getAllUsers() async {
    await _initPrefs();

    final usersJson = _prefs!.getStringList(_allUsersKey) ?? [];
    return usersJson
        .map((json) => UserModel.fromJson(jsonDecode(json)))
        .toList();
  }

  /// Limpa todos os usuários salvos
  Future<void> clearSavedUsers() async {
    await _initPrefs();
    await _prefs!.remove(_savedUsersKey);
  }

  /// Limpa todos os usuários da lista geral
  Future<void> clearAllUsers() async {
    await _initPrefs();
    await _prefs!.remove(_allUsersKey);
  }

  /// Salva uma lista de usuários no SharedPreferences
  Future<void> _saveUsersToPrefs(List<UserModel> users, String key) async {
    final usersJson = users.map((user) => jsonEncode(user.toJson())).toList();
    await _prefs!.setStringList(key, usersJson);
  }

  /// Remove um usuário da lista geral
  Future<void> removeUserFromList(UserModel user) async {
    await _initPrefs();

    final allUsers = await getAllUsers();
    allUsers.removeWhere((u) => u.email == user.email);

    await _saveUsersToPrefs(allUsers, _allUsersKey);
  }
}
