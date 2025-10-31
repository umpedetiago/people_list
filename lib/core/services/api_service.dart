import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class ApiService {
  static const String baseUrl = 'https://randomuser.me/api/';

  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Adicionar interceptor para logs
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint('API: $obj'),
      ),
    );
  }

  /// Busca um usuário aleatório da API
  Future<UserModel> getRandomUser() async {
    try {
      final response = await _dio.get('');

      if (response.statusCode == 200) {
        final randomUserResponse = RandomUserResponse.fromJson(response.data);
        if (randomUserResponse.results.isNotEmpty) {
          return randomUserResponse.results.first;
        } else {
          throw Exception('Nenhum usuário encontrado na resposta da API');
        }
      } else {
        throw Exception('Erro na requisição: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Timeout de conexão');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Timeout de recebimento');
      } else if (e.type == DioExceptionType.badResponse) {
        throw Exception('Erro na resposta: ${e.response?.statusCode}');
      } else {
        throw Exception('Erro de conexão: ${e.message}');
      }
    } catch (e) {
      throw Exception('Erro inesperado: $e');
    }
  }

  /// Busca múltiplos usuários aleatórios
  Future<List<UserModel>> getRandomUsers(int count) async {
    try {
      final response = await _dio.get('', queryParameters: {'results': count});

      if (response.statusCode == 200) {
        final randomUserResponse = RandomUserResponse.fromJson(response.data);
        return randomUserResponse.results;
      } else {
        throw Exception('Erro na requisição: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Timeout de conexão');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Timeout de recebimento');
      } else if (e.type == DioExceptionType.badResponse) {
        throw Exception('Erro na resposta: ${e.response?.statusCode}');
      } else {
        throw Exception('Erro de conexão: ${e.message}');
      }
    } catch (e) {
      throw Exception('Erro inesperado: $e');
    }
  }
}
