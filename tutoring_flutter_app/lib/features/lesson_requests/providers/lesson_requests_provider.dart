import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_response.dart';
import '../../../core/models/lesson_request.dart';
import '../../../repositories/lesson_requests_repository.dart';

// Lesson requests list state
class LessonRequestsState {
  final List<LessonRequest> requests;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;

  LessonRequestsState({
    this.requests = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 0,
  });

  LessonRequestsState copyWith({
    List<LessonRequest>? requests,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return LessonRequestsState(
      requests: requests ?? this.requests,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

// Lesson requests notifier
class LessonRequestsNotifier extends StateNotifier<LessonRequestsState> {
  final LessonRequestsRepository _repository;
  static const int _pageSize = 10;

  LessonRequestsNotifier(this._repository) : super(LessonRequestsState());

  Future<void> loadRequests({
    String? role,
    String? status,
    String? search,
    String? ordering = '-created_at',
    bool refresh = false,
  }) async {
    if (state.isLoading) return;

    if (refresh) {
      state = LessonRequestsState(isLoading: true);
    } else {
      state = state.copyWith(isLoading: true, error: null);
    }

    try {
      final offset = refresh ? 0 : state.requests.length;
      
      final response = await _repository.getLessonRequests(
        role: role,
        status: status,
        search: search,
        ordering: ordering,
        limit: _pageSize,
        offset: offset,
      );

      final newRequests = response.results;
      final hasMore = response.hasNext;

      if (refresh) {
        state = state.copyWith(
          requests: newRequests,
          isLoading: false,
          hasMore: hasMore,
          currentPage: 1,
        );
      } else {
        state = state.copyWith(
          requests: [...state.requests, ...newRequests],
          isLoading: false,
          hasMore: hasMore,
          currentPage: state.currentPage + 1,
        );
      }
    } catch (e) {
      String errorMessage = 'Failed to load lesson requests';
      if (e is ErrorResponse) {
        errorMessage = e.message;
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }

  Future<void> refreshRequests({
    String? role,
    String? status,
    String? search,
    String? ordering = '-created_at',
  }) async {
    await loadRequests(
      role: role,
      status: status,
      search: search,
      ordering: ordering,
      refresh: true,
    );
  }

  Future<bool> updateRequestStatus(int requestId, String status) async {
    try {
      final updatedRequest = await _repository.updateLessonRequestStatus(requestId, status);
      
      // Update the local state
      final updatedRequests = state.requests.map((request) {
        if (request.id == requestId) {
          return updatedRequest;
        }
        return request;
      }).toList();

      state = state.copyWith(requests: updatedRequests);
      return true;
    } catch (e) {
      String errorMessage = 'Failed to update request status';
      if (e is ErrorResponse) {
        errorMessage = e.message;
      }
      
      state = state.copyWith(error: errorMessage);
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Create lesson request state
class CreateLessonRequestState {
  final bool isLoading;
  final String? error;
  final bool isSuccess;

  CreateLessonRequestState({
    this.isLoading = false,
    this.error,
    this.isSuccess = false,
  });

  CreateLessonRequestState copyWith({
    bool? isLoading,
    String? error,
    bool? isSuccess,
  }) {
    return CreateLessonRequestState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

// Create lesson request notifier
class CreateLessonRequestNotifier extends StateNotifier<CreateLessonRequestState> {
  final LessonRequestsRepository _repository;

  CreateLessonRequestNotifier(this._repository) : super(CreateLessonRequestState());

  Future<bool> createRequest({
    required int tutorId,
    required int subjectId,
    required DateTime startTime,
    required int durationMinutes,
  }) async {
    state = state.copyWith(isLoading: true, error: null, isSuccess: false);

    try {
      await _repository.createLessonRequest(
        tutorId: tutorId,
        subjectId: subjectId,
        startTime: startTime,
        durationMinutes: durationMinutes,
      );

      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } catch (e) {
      String errorMessage = 'Failed to create lesson request';
      if (e is ErrorResponse) {
        errorMessage = e.message;
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        isSuccess: false,
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = CreateLessonRequestState();
  }
}

// Providers
final lessonRequestsProvider = StateNotifierProvider<LessonRequestsNotifier, LessonRequestsState>((ref) {
  final repository = ref.watch(lessonRequestsRepositoryProvider);
  return LessonRequestsNotifier(repository);
});

final createLessonRequestProvider = StateNotifierProvider<CreateLessonRequestNotifier, CreateLessonRequestState>((ref) {
  final repository = ref.watch(lessonRequestsRepositoryProvider);
  return CreateLessonRequestNotifier(repository);
});
