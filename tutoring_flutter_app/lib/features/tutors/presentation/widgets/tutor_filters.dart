import 'package:flutter/material.dart';

import '../../../../core/models/user.dart';

class TutorFilters extends StatefulWidget {
  final List<Subject> subjects;
  final String? selectedSubject;
  final String selectedOrdering;
  final ValueChanged<String?> onSubjectChanged;
  final ValueChanged<String> onOrderingChanged;

  const TutorFilters({
    super.key,
    required this.subjects,
    required this.selectedSubject,
    required this.selectedOrdering,
    required this.onSubjectChanged,
    required this.onOrderingChanged,
  });

  @override
  State<TutorFilters> createState() => _TutorFiltersState();
}

class _TutorFiltersState extends State<TutorFilters> {
  late String? _selectedSubject;
  late String _selectedOrdering;

  @override
  void initState() {
    super.initState();
    _selectedSubject = widget.selectedSubject;
    _selectedOrdering = widget.selectedOrdering;
  }

  void _applyFilters() {
    widget.onSubjectChanged(_selectedSubject);
    widget.onOrderingChanged(_selectedOrdering);
    Navigator.of(context).pop();
  }

  void _clearFilters() {
    setState(() {
      _selectedSubject = null;
      _selectedOrdering = '-rating';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Tutors',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Clear All'),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Subject filter
          Text(
            'Subject',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            value: _selectedSubject,
            decoration: const InputDecoration(
              hintText: 'All subjects',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All subjects'),
              ),
              ...widget.subjects.map((subject) {
                return DropdownMenuItem<String?>(
                  value: subject.name,
                  child: Text(subject.name),
                );
              }),
            ],
            onChanged: (value) {
              setState(() {
                _selectedSubject = value;
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          // Sort by
          Text(
            'Sort by',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          Column(
            children: [
              RadioListTile<String>(
                title: const Text('Highest rating'),
                value: '-rating',
                groupValue: _selectedOrdering,
                onChanged: (value) {
                  setState(() {
                    _selectedOrdering = value!;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
              RadioListTile<String>(
                title: const Text('Lowest rating'),
                value: 'rating',
                groupValue: _selectedOrdering,
                onChanged: (value) {
                  setState(() {
                    _selectedOrdering = value!;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
              RadioListTile<String>(
                title: const Text('Lowest price'),
                value: 'hourly_rate',
                groupValue: _selectedOrdering,
                onChanged: (value) {
                  setState(() {
                    _selectedOrdering = value!;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
              RadioListTile<String>(
                title: const Text('Highest price'),
                value: '-hourly_rate',
                groupValue: _selectedOrdering,
                onChanged: (value) {
                  setState(() {
                    _selectedOrdering = value!;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Apply button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _applyFilters,
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }
}
