import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../../../../core/models/user.dart';
import '../../../tutors/providers/tutors_provider.dart';
import '../../providers/lesson_requests_provider.dart';

class CreateLessonRequestPage extends ConsumerStatefulWidget {
  final int? tutorId;
  final int? subjectId;

  const CreateLessonRequestPage({
    super.key,
    this.tutorId,
    this.subjectId,
  });

  @override
  ConsumerState<CreateLessonRequestPage> createState() => _CreateLessonRequestPageState();
}

class _CreateLessonRequestPageState extends ConsumerState<CreateLessonRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  // Form fields
  int? _selectedTutorId;
  int? _selectedSubjectId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _selectedDuration = 60; // in minutes

  // Available options
  final List<int> _durationOptions = [30, 45, 60, 90, 120];

  @override
  void initState() {
    super.initState();
    _selectedTutorId = widget.tutorId;
    _selectedSubjectId = widget.subjectId;
    
    // Load subjects and tutors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(subjectsProvider.notifier).loadSubjects();
      ref.read(tutorListProvider.notifier).loadTutors(refresh: true);
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final firstDate = now;
    final lastDate = now.add(const Duration(days: 30));

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 10, minute: 0),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  DateTime? get _combinedDateTime {
    if (_selectedDate == null || _selectedTime == null) return null;
    
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedTutorId == null) {
      _showError('Please select a tutor');
      return;
    }

    if (_selectedSubjectId == null) {
      _showError('Please select a subject');
      return;
    }

    if (_combinedDateTime == null) {
      _showError('Please select date and time');
      return;
    }

    // Check if the selected time is in the future
    if (_combinedDateTime!.isBefore(DateTime.now())) {
      _showError('Please select a future date and time');
      return;
    }

    final success = await ref.read(createLessonRequestProvider.notifier).createRequest(
      tutorId: _selectedTutorId!,
      subjectId: _selectedSubjectId!,
      startTime: _combinedDateTime!,
      durationMinutes: _selectedDuration,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lesson request submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/lesson-requests');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjectsState = ref.watch(subjectsProvider);
    final tutorsState = ref.watch(tutorListProvider);
    final createState = ref.watch(createLessonRequestProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Lesson'),
        elevation: 0,
      ),
      body: _buildBody(subjectsState, tutorsState, createState),
    );
  }

  Widget _buildBody(SubjectsState subjectsState, TutorListState tutorsState, CreateLessonRequestState createState) {
    if (subjectsState.isLoading || tutorsState.isLoading) {
      return const Center(
        child: SpinKitFadingCircle(
          color: Colors.blue,
          size: 50,
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Book Your Lesson',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Fill in the details below to request a lesson with your chosen tutor.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Tutor selection
            Text(
              'Select Tutor',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _selectedTutorId,
              decoration: const InputDecoration(
                hintText: 'Choose a tutor',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              items: tutorsState.tutors.map((tutor) {
                return DropdownMenuItem<int>(
                  value: tutor.id,
                  child: Text('Tutor #${tutor.id} - \$${tutor.tutorProfile?.hourlyRate ?? "0"}/hr'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedTutorId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a tutor';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Subject selection
            Text(
              'Select Subject',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _selectedSubjectId,
              decoration: const InputDecoration(
                hintText: 'Choose a subject',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
              items: subjectsState.subjects.map((subject) {
                return DropdownMenuItem<int>(
                  value: subject.id,
                  child: Text(subject.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSubjectId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a subject';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Date selection
            Text(
              'Select Date',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today),
                    const SizedBox(width: 12),
                    Text(
                      _selectedDate != null
                          ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                          : 'Choose a date',
                      style: TextStyle(
                        color: _selectedDate != null
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Time selection
            Text(
              'Select Time',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectTime,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time),
                    const SizedBox(width: 12),
                    Text(
                      _selectedTime != null
                          ? _selectedTime!.format(context)
                          : 'Choose a time',
                      style: TextStyle(
                        color: _selectedTime != null
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Duration selection
            Text(
              'Lesson Duration',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _selectedDuration,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.timer),
              ),
              items: _durationOptions.map((duration) {
                final hours = duration ~/ 60;
                final minutes = duration % 60;
                final label = hours > 0 
                    ? '${hours}h ${minutes > 0 ? '${minutes}m' : ''}'
                    : '${minutes}m';
                
                return DropdownMenuItem<int>(
                  value: duration,
                  child: Text('$label ($duration minutes)'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDuration = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Note (optional)
            Text(
              'Additional Notes (Optional)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                hintText: 'Any specific topics or requirements...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Error message
            if (createState.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  createState.error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),

            // Submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: createState.isLoading ? null : _submitRequest,
                icon: createState.isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(createState.isLoading ? 'Submitting...' : 'Submit Request'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
