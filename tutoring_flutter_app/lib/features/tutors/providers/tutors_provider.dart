import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_response.dart';
import '../../../core/models/user.dart';
import '../../../repositories/tutors_repository.dart';

// Tutor list state
class TutorListState {
  final List<User> tutors;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;

  TutorListState({
    this.tutors = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 0,
  });

  TutorListState copyWith({
    List<User>? tutors,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
    bool clearError = false,
  }) {
    return TutorListState(
      tutors: tutors ?? this.tutors,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

// Tutor list notifier
class TutorListNotifier extends StateNotifier<TutorListState> {
  final TutorsRepository _tutorsRepository;
  static const int _pageSize = 10;

  TutorListNotifier(this._tutorsRepository) : super(TutorListState());

  Future<void> loadTutors({
    String? subject,
    String? search,
    String? ordering = '-rating',
    bool refresh = false,
  }) async {
    if (state.isLoading) return;

    if (refresh) {
      state = TutorListState(isLoading: true);
    } else {
      state = state.copyWith(isLoading: true, clearError: true);
    }

    try {
      final offset = refresh ? 0 : state.tutors.length;
      
      final response = await _tutorsRepository.getTutors(
        subject: subject,
        search: search,
        ordering: ordering,
        limit: _pageSize,
        offset: offset,
      );

      final newTutors = response.results;
      final hasMore = response.hasNext;

      if (refresh) {
        state = state.copyWith(
          tutors: newTutors,
          isLoading: false,
          hasMore: hasMore,
          currentPage: 1,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          tutors: [...state.tutors, ...newTutors],
          isLoading: false,
          hasMore: hasMore,
          currentPage: state.currentPage + 1,
          clearError: true,
        );
      }
    } catch (e) {
      String errorMessage = 'Failed to load tutors';
      if (e is ErrorResponse) {
        errorMessage = e.message;
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
    }
  }

  Future<void> refreshTutors({
    String? subject,
    String? search,
    String? ordering = '-rating',
  }) async {
    await loadTutors(
      subject: subject,
      search: search,
      ordering: ordering,
      refresh: true,
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Tutor detail state
class TutorDetailState {
  final User? tutor;
  final bool isLoading;
  final String? error;

  TutorDetailState({
    this.tutor,
    this.isLoading = false,
    this.error,
  });

  TutorDetailState copyWith({
    User? tutor,
    bool? isLoading,
    String? error,
  }) {
    return TutorDetailState(
      tutor: tutor ?? this.tutor,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Tutor detail notifier
class TutorDetailNotifier extends StateNotifier<TutorDetailState> {
  final TutorsRepository _tutorsRepository;

  TutorDetailNotifier(this._tutorsRepository) : super(TutorDetailState());

  Future<void> loadTutor(int tutorId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final tutor = await _tutorsRepository.getTutorById(tutorId);
      state = state.copyWith(tutor: tutor, isLoading: false);
    } catch (e) {
      String errorMessage = 'Failed to load tutor details';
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

// Subjects state
class SubjectsState {
  final List<Subject> subjects;
  final bool isLoading;
  final String? error;

  SubjectsState({
    this.subjects = const [],
    this.isLoading = false,
    this.error,
  });

  SubjectsState copyWith({
    List<Subject>? subjects,
    bool? isLoading,
    String? error,
  }) {
    return SubjectsState(
      subjects: subjects ?? this.subjects,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Subjects notifier
class SubjectsNotifier extends StateNotifier<SubjectsState> {
  final TutorsRepository _tutorsRepository;

  SubjectsNotifier(this._tutorsRepository) : super(SubjectsState());

  Future<void> loadSubjects() async {
    if (state.subjects.isNotEmpty && !state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _tutorsRepository.getSubjects();
      state = state.copyWith(
        subjects: response.results,
        isLoading: false,
      );
    } catch (e) {
      String errorMessage = 'Failed to load subjects';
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

// Providers
final tutorListProvider = StateNotifierProvider<TutorListNotifier, TutorListState>((ref) {
  final tutorsRepository = ref.watch(tutorsRepositoryProvider);
  return TutorListNotifier(tutorsRepository);
});

final tutorDetailProvider = StateNotifierProvider.family<TutorDetailNotifier, TutorDetailState, int>((ref, tutorId) {
  final tutorsRepository = ref.watch(tutorsRepositoryProvider);
  final notifier = TutorDetailNotifier(tutorsRepository);
  notifier.loadTutor(tutorId);
  return notifier;
});

final subjectsProvider = StateNotifierProvider<SubjectsNotifier, SubjectsState>((ref) {
  final tutorsRepository = ref.watch(tutorsRepositoryProvider);
  final notifier = SubjectsNotifier(tutorsRepository);
  notifier.loadSubjects();
  return notifier;
});
