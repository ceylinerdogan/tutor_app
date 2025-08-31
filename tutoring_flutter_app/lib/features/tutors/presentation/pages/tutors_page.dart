import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../../../../core/models/user.dart';
import '../../providers/tutors_provider.dart';
import '../widgets/tutor_card.dart';
import '../widgets/tutor_filters.dart';

class TutorsPage extends ConsumerStatefulWidget {
  const TutorsPage({super.key});

  @override
  ConsumerState<TutorsPage> createState() => _TutorsPageState();
}

class _TutorsPageState extends ConsumerState<TutorsPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  
  String? _selectedSubject;
  String _selectedOrdering = '-rating';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    // Initial load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTutors(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _loadTutors({bool refresh = false}) {
    if (refresh) {
      ref.read(tutorListProvider.notifier).refreshTutors(
        subject: _selectedSubject,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        ordering: _selectedOrdering,
      );
    } else {
      ref.read(tutorListProvider.notifier).loadTutors(
        subject: _selectedSubject,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        ordering: _selectedOrdering,
      );
    }
  }

  void _loadMore() {
    final state = ref.read(tutorListProvider);
    if (!state.isLoading && state.hasMore) {
      _loadTutors();
    }
  }

  void _onSubjectChanged(String? subject) {
    setState(() {
      _selectedSubject = subject;
    });
    _loadTutors(refresh: true);
  }

  void _onOrderingChanged(String ordering) {
    setState(() {
      _selectedOrdering = ordering;
    });
    _loadTutors(refresh: true);
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query != _searchQuery) {
      setState(() {
        _searchQuery = query;
      });
      _loadTutors(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tutorState = ref.watch(tutorListProvider);
    final subjectsState = ref.watch(subjectsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Tutors'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilters(context, subjectsState.subjects),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search tutors...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              ),
              onSubmitted: (_) => _onSearchChanged(),
            ),
          ),

          // Active filters
          if (_selectedSubject != null || _selectedOrdering != '-rating')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (_selectedSubject != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text('Subject: $_selectedSubject'),
                        onDeleted: () => _onSubjectChanged(null),
                        deleteIcon: const Icon(Icons.close, size: 16),
                      ),
                    ),
                  if (_selectedOrdering != '-rating')
                    Chip(
                      label: Text(_getOrderingLabel(_selectedOrdering)),
                      onDeleted: () => _onOrderingChanged('-rating'),
                      deleteIcon: const Icon(Icons.close, size: 16),
                    ),
                ],
              ),
            ),

          // Content
          Expanded(
            child: _buildContent(tutorState),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(TutorListState state) {
    if (state.isLoading && state.tutors.isEmpty) {
      return const Center(
        child: SpinKitFadingCircle(
          color: Colors.blue,
          size: 50,
        ),
      );
    }

    if (state.error != null && state.tutors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading tutors',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadTutors(refresh: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.tutors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No tutors found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Try adjusting your search or filters',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                _searchController.clear();
                _selectedSubject = null;
                _selectedOrdering = '-rating';
                _searchQuery = '';
                _loadTutors(refresh: true);
              },
              child: const Text('Clear Filters'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadTutors(refresh: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: state.tutors.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.tutors.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SpinKitFadingCircle(
                  color: Colors.blue,
                  size: 30,
                ),
              ),
            );
          }

          final tutor = state.tutors[index];
          return TutorCard(
            tutor: tutor,
            onTap: () => context.go('/tutors/${tutor.id}'),
          );
        },
      ),
    );
  }

  String _getOrderingLabel(String ordering) {
    switch (ordering) {
      case '-rating':
        return 'Highest rated';
      case 'rating':
        return 'Lowest rated';
      case '-hourly_rate':
        return 'Highest price';
      case 'hourly_rate':
        return 'Lowest price';
      default:
        return ordering;
    }
  }

  void _showFilters(BuildContext context, List<Subject> subjects) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => TutorFilters(
        subjects: subjects,
        selectedSubject: _selectedSubject,
        selectedOrdering: _selectedOrdering,
        onSubjectChanged: _onSubjectChanged,
        onOrderingChanged: _onOrderingChanged,
      ),
    );
  }
}
