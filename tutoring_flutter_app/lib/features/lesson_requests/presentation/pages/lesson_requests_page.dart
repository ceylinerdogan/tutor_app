import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../providers/lesson_requests_provider.dart';
import '../widgets/lesson_request_card.dart';

class LessonRequestsPage extends ConsumerStatefulWidget {
  const LessonRequestsPage({super.key});

  @override
  ConsumerState<LessonRequestsPage> createState() => _LessonRequestsPageState();
}

class _LessonRequestsPageState extends ConsumerState<LessonRequestsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _scrollController = ScrollController();

  String _selectedStatus = 'all';
  final List<String> _statusOptions = ['all', 'pending', 'approved', 'rejected'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController.addListener(_onScroll);

    // Initial load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRequests(refresh: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _loadRequests({bool refresh = false}) {
    final authState = ref.read(authProvider);
    final userRole = authState.user?.role;
    
    final status = _selectedStatus == 'all' ? null : _selectedStatus;
    
    if (refresh) {
      ref.read(lessonRequestsProvider.notifier).refreshRequests(
        role: userRole,
        status: status,
        ordering: '-created_at',
      );
    } else {
      ref.read(lessonRequestsProvider.notifier).loadRequests(
        role: userRole,
        status: status,
        ordering: '-created_at',
      );
    }
  }

  void _loadMore() {
    final state = ref.read(lessonRequestsProvider);
    if (!state.isLoading && state.hasMore) {
      _loadRequests();
    }
  }

  void _onStatusChanged(String status) {
    setState(() {
      _selectedStatus = status;
    });
    _loadRequests(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final requestsState = ref.watch(lessonRequestsProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.isStudent == true ? 'My Lesson Requests' : 'Incoming Requests'),
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: _onStatusChanged,
            itemBuilder: (context) => _statusOptions.map((status) {
              return PopupMenuItem<String>(
                value: status,
                child: Row(
                  children: [
                    if (_selectedStatus == status)
                      Icon(
                        Icons.check,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    else
                      const SizedBox(width: 16),
                    const SizedBox(width: 8),
                    Text(_getStatusLabel(status)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
        bottom: user?.isStudent == true ? null : _buildTutorTabs(),
      ),
      body: user?.isStudent == true 
          ? _buildStudentView(requestsState)
          : _buildTutorView(requestsState),
      floatingActionButton: user?.isStudent == true
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/lesson-requests/create'),
              icon: const Icon(Icons.add),
              label: const Text('Book Lesson'),
            )
          : null,
    );
  }

  PreferredSizeWidget _buildTutorTabs() {
    return TabBar(
      controller: _tabController,
      tabs: const [
        Tab(text: 'All'),
        Tab(text: 'Pending'),
        Tab(text: 'Approved'),
        Tab(text: 'Rejected'),
      ],
      onTap: (index) {
        final statuses = ['all', 'pending', 'approved', 'rejected'];
        _onStatusChanged(statuses[index]);
      },
    );
  }

  Widget _buildStudentView(LessonRequestsState state) {
    return Column(
      children: [
        // Status filter chips for students
        Container(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statusOptions.map((status) {
                final isSelected = _selectedStatus == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_getStatusLabel(status)),
                    selected: isSelected,
                    onSelected: (_) => _onStatusChanged(status),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(child: _buildContent(state)),
      ],
    );
  }

  Widget _buildTutorView(LessonRequestsState state) {
    return TabBarView(
      controller: _tabController,
      children: const [
        // We'll use the same content for all tabs since filtering is handled by status
        // In a real app, you might want separate providers for each tab
      ].map((widget) => _buildContent(state)).toList()
        ..addAll([
          _buildContent(state),
          _buildContent(state),
          _buildContent(state),
        ]),
    );
  }

  Widget _buildContent(LessonRequestsState state) {
    if (state.isLoading && state.requests.isEmpty) {
      return const Center(
        child: SpinKitFadingCircle(
          color: Colors.blue,
          size: 50,
        ),
      );
    }

    if (state.error != null && state.requests.isEmpty) {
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
              'Error loading requests',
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
              onPressed: () => _loadRequests(refresh: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.requests.isEmpty) {
      final user = ref.read(authProvider).user;
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_note,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              user?.isStudent == true 
                  ? 'No lesson requests found'
                  : 'No incoming requests',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              user?.isStudent == true
                  ? 'Start by booking your first lesson!'
                  : 'Students will see your profile and can request lessons.',
              textAlign: TextAlign.center,
            ),
            if (user?.isStudent == true) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => context.go('/lesson-requests/create'),
                icon: const Icon(Icons.add),
                label: const Text('Book Lesson'),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadRequests(refresh: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: state.requests.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.requests.length) {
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

          final request = state.requests[index];
          final user = ref.read(authProvider).user;
          
          return LessonRequestCard(
            request: request,
            isForTutor: user?.isTutor == true,
            onApprove: user?.isTutor == true 
                ? () => _updateRequestStatus(request.id, 'approved')
                : null,
            onReject: user?.isTutor == true 
                ? () => _updateRequestStatus(request.id, 'rejected')
                : null,
          );
        },
      ),
    );
  }

  Future<void> _updateRequestStatus(int requestId, String status) async {
    final success = await ref.read(lessonRequestsProvider.notifier).updateRequestStatus(requestId, status);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Request ${status == 'approved' ? 'approved' : 'rejected'} successfully!'),
          backgroundColor: status == 'approved' ? Colors.green : Colors.orange,
        ),
      );
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'all':
        return 'All';
      case 'pending':
        return 'Pending';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }
}
