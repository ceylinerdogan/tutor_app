import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_response.dart';
import '../../../core/models/user.dart';
import '../../../repositories/auth_repository.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  bool get isAuthenticated => user != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthNotifier(this._authRepository) : super(AuthState());

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final loginResponse = await _authRepository.login(username, password);
      
      // Get full user profile
      final user = await _authRepository.getCurrentUser();
      
      state = state.copyWith(
        user: user,
        isLoading: false,
      );
      
      return true;
    } catch (e) {
      String errorMessage = 'Login failed';
      if (e is ErrorResponse) {
        errorMessage = e.message;
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _authRepository.register(
        username: username,
        email: email,
        password: password,
        passwordConfirm: passwordConfirm,
        firstName: firstName,
        lastName: lastName,
        role: role,
      );
      
      state = state.copyWith(
        user: user,
        isLoading: false,
      );
      
      return true;
    } catch (e) {
      String errorMessage = 'Registration failed';
      if (e is ErrorResponse) {
        errorMessage = e.message;
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = AuthState();
  }

  Future<bool> isLoggedIn() async {
    final isLoggedIn = await _authRepository.isLoggedIn();
    
    if (isLoggedIn && state.user == null) {
      try {
        final user = await _authRepository.getCurrentUser();
        state = state.copyWith(user: user);
      } catch (e) {
        // Token might be invalid, logout
        await logout();
        return false;
      }
    }
    
    return isLoggedIn;
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final updatedUser = await _authRepository.updateProfile(data);
      state = state.copyWith(
        user: updatedUser,
        isLoading: false,
      );
    } catch (e) {
      String errorMessage = 'Update failed';
      if (e is ErrorResponse) {
        errorMessage = e.message;
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthNotifier(authRepository);
});
