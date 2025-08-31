import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client/api_client.dart';
import '../core/models/api_response.dart';
import '../core/models/user.dart';
import '../core/storage/token_storage.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  AuthRepository(this._apiClient, this._tokenStorage);

  Future<LoginResponse> login(String username, String password) async {
    try {
      final response = await _apiClient.login(username, password);
      final loginResponse = LoginResponse.fromJson(response.data);
      
      // Store tokens
      await _tokenStorage.setTokens(
        loginResponse.access,
        loginResponse.refresh,
      );
      
      return loginResponse;
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }

  Future<User> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
    required String role,
  }) async {
    try {
      final response = await _apiClient.register(
        username: username,
        email: email,
        password: password,
        passwordConfirm: passwordConfirm,
        firstName: firstName,
        lastName: lastName,
        role: role,
      );
      
      final userData = response.data['user'];
      final tokens = response.data['tokens'];
      
      // Store tokens
      await _tokenStorage.setTokens(
        tokens['access'],
        tokens['refresh'],
      );
      
      return User.fromJson(userData);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }

  Future<User> getCurrentUser() async {
    try {
      final response = await _apiClient.getCurrentUser();
      return User.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }

  Future<User> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.updateProfile(data);
      return User.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearTokens();
  }

  Future<bool> isLoggedIn() async {
    return await _tokenStorage.hasValidTokens();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthRepository(apiClient, tokenStorage);
});
