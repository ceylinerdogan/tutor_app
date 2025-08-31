import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client/api_client.dart';
import '../core/models/api_response.dart';
import '../core/models/lesson_request.dart';

class LessonRequestsRepository {
  final ApiClient _apiClient;

  LessonRequestsRepository(this._apiClient);

  Future<ApiResponse<LessonRequest>> getLessonRequests({
    String? role,
    String? status,
    String? search,
    String? ordering,
    int? limit,
    int? offset,
  }) async {
    try {
      final response = await _apiClient.getLessonRequests(
        role: role,
        status: status,
        search: search,
        ordering: ordering,
        limit: limit,
        offset: offset,
      );

      return ApiResponse.fromJson(
        response.data,
        (json) => LessonRequest.fromJson(json as Map<String, dynamic>),
      );
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }

  Future<LessonRequest> createLessonRequest({
    required int tutorId,
    required int subjectId,
    required DateTime startTime,
    required int durationMinutes,
  }) async {
    try {
      final response = await _apiClient.createLessonRequest(
        tutorId: tutorId,
        subjectId: subjectId,
        startTime: startTime.toIso8601String(),
        durationMinutes: durationMinutes,
      );

      return LessonRequest.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }

  Future<LessonRequest> updateLessonRequestStatus(int id, String status) async {
    try {
      final response = await _apiClient.updateLessonRequest(id, status);
      return LessonRequest.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw ErrorResponse.fromJson(e.response!.data);
      }
      rethrow;
    }
  }
}

final lessonRequestsRepositoryProvider = Provider<LessonRequestsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return LessonRequestsRepository(apiClient);
});
