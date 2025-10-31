import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../models/user_model.dart';
import '../repository/user_repository.dart';

class TickerService {
  final UserRepository _userRepository;
  Ticker? _ticker;
  StreamController<UserModel>? _userStreamController;
  bool _isRunning = false;

  TickerService(this._userRepository);

  Stream<UserModel> get userStream {
    _userStreamController ??= StreamController<UserModel>.broadcast();
    return _userStreamController!.stream;
  }

  void startTicker() {
    if (_isRunning) return;

    _isRunning = true;
    _ticker = Ticker(_onTick);
    _ticker!.start();

    debugPrint('TickerService: Iniciado - buscando usuários a cada 5 segundos');
  }

  void stopTicker() {
    if (!_isRunning) return;

    _ticker?.dispose();
    _ticker = null;
    _isRunning = false;

    debugPrint('TickerService: Parado');
  }

  void _onTick(Duration elapsed) {
    if (elapsed.inMilliseconds % 5000 == 0) {
      _fetchRandomUser();
    }
  }

  Future<void> _fetchRandomUser() async {
    try {
      debugPrint('TickerService: Buscando novo usuário...');
      final user = await _userRepository.getRandomUser();

      _userStreamController?.add(user);

      debugPrint('TickerService: Novo usuário obtido - ${user.fullName}');
    } catch (e) {
      debugPrint('TickerService: Erro ao buscar usuário - $e');
    }
  }

  Future<UserModel?> fetchUserNow() async {
    try {
      debugPrint('TickerService: Buscando usuário imediatamente...');
      final user = await _userRepository.getRandomUser();

      _userStreamController?.add(user);

      debugPrint(
        'TickerService: Usuário obtido imediatamente - ${user.fullName}',
      );
      return user;
    } catch (e) {
      debugPrint('TickerService: Erro ao buscar usuário imediatamente - $e');
      return null;
    }
  }

  bool get isRunning => _isRunning;

  void dispose() {
    stopTicker();
    _userStreamController?.close();
    _userStreamController = null;
  }
}
