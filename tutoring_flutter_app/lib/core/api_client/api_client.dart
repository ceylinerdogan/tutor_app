import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../storage/token_storage.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:8000'; // Web/localhost
  // static const String baseUrl = 'http://10.0.2.2:8000'; // Android emulator
  
  late final Dio _dio;
  final TokenStorage _tokenStorage;
  final Logger _logger;

  ApiClient(this._tokenStorage, this._logger) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors
    _dio.interceptors.addAll([
      AuthInterceptor(_tokenStorage),
      LoggingInterceptor(_logger),
    ]);
  }

  // Auth endpoints
  Future<Response> login(String username, String password) async {
    return await _dio.post('/api/login/', data: {
      'username': username,
      'password': password,
    });
  }

  Future<Response> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    required String firstName,
    required String lastName,
    required String role,
  }) async {
    return await _dio.post('/api/auth/register/', data: {
      'username': username,
      'email': email,
      'password': password,
      'password_confirm': passwordConfirm,
      'first_name': firstName,
      'last_name': lastName,
      'role': role,
    });
  }

  Future<Response> getCurrentUser() async {
    return await _dio.get('/api/auth/me/');
  }

  Future<Response> updateProfile(Map<String, dynamic> data) async {
    return await _dio.patch('/api/auth/me/', data: data);
  }

  // Subject endpoints
  Future<Response> getSubjects({
    String? search,
    int? limit,
    int? offset,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search != null) queryParams['search'] = search;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;

    return await _dio.get('/api/subjects/', queryParameters: queryParams);
  }

  // Tutor endpoints
  Future<Response> getTutors({
    String? subject,
    String? search,
    String? ordering,
    int? limit,
    int? offset,
  }) async {
    final queryParams = <String, dynamic>{};
    if (subject != null) queryParams['subject'] = subject;
    if (search != null) queryParams['search'] = search;
    if (ordering != null) queryParams['ordering'] = ordering;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;

    return await _dio.get('/api/tutors/', queryParameters: queryParams);
  }

  Future<Response> getTutorById(int id) async {
    return await _dio.get('/api/tutors/$id/');
  }

  // Lesson request endpoints
  Future<Response> getLessonRequests({
    String? role,
    String? status,
    String? search,
    String? ordering,
    int? limit,
    int? offset,
  }) async {
    final queryParams = <String, dynamic>{};
    if (role != null) queryParams['role'] = role;
    if (status != null) queryParams['status'] = status;
    if (search != null) queryParams['search'] = search;
    if (ordering != null) queryParams['ordering'] = ordering;
    if (limit != null) queryParams['limit'] = limit;
    if (offset != null) queryParams['offset'] = offset;

    return await _dio.get('/api/lesson-requests/', queryParameters: queryParams);
  }

  Future<Response> createLessonRequest({
    required int tutorId,
    required int subjectId,
    required String startTime,
    required int durationMinutes,
  }) async {
    return await _dio.post('/api/lesson-requests/', data: {
      'tutor_id': tutorId,
      'subject_id': subjectId,
      'start_time': startTime,
      'duration_minutes': durationMinutes,
    });
  }

  Future<Response> updateLessonRequest(int id, String status) async {
    return await _dio.patch('/api/lesson-requests/$id/', data: {
      'status': status,
    });
  }

  // Generic HTTP methods
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return await _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) async {
    return await _dio.post(path, data: data);
  }

  Future<Response> patch(String path, {dynamic data}) async {
    return await _dio.patch(path, data: data);
  }

  Future<Response> delete(String path) async {
    return await _dio.delete(path);
  }
}

// Provider for ApiClient
final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 50,
      colors: true,
      printEmojis: true,
    ),
  );
  
  return ApiClient(tokenStorage, logger);
});
