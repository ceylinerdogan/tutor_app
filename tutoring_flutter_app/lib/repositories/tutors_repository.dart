import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client/api_client.dart';
import '../core/models/api_response.dart';
import '../core/models/user.dart';

class TutorsRepository {
  final ApiClient _apiClient;

  TutorsRepository(this._apiClient);

  Future<ApiResponse<User>> getTutors({
    String? subject,
    String? search,
    String? ordering,
    int? limit,
    int? offset,
  }) async {
    try {
      final response = await _apiClient.getTutors(
        subject: subject,
        search: search,
        ordering: ordering,
        limit: limit,
        offset: offset,
      );

      return ApiResponse.fromJson(
        response.data,
        (json) => User.fromJson(json as Map<String, dynamic>),
      );
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }

  Future<User> getTutorById(int id) async {
    try {
      final response = await _apiClient.getTutorById(id);
      return User.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }

  Future<ApiResponse<Subject>> getSubjects({
    String? search,
    int? limit,
    int? offset,
  }) async {
    try {
      final response = await _apiClient.getSubjects(
        search: search,
        limit: limit,
        offset: offset,
      );

      return ApiResponse.fromJson(
        response.data,
        (json) => Subject.fromJson(json as Map<String, dynamic>),
      );
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }
}

final tutorsRepositoryProvider = Provider<TutorsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TutorsRepository(apiClient);
});
