import 'package:flutter/material.dart';

import '../../../../core/models/user.dart';

class TutorCard extends StatelessWidget {
  final User tutor;
  final VoidCallback onTap;

  const TutorCard({
    super.key,
    required this.tutor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with name and rating
              Row(
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      _getInitials(),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Name and rating
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getTutorName(),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tutor.tutorProfile?.rating ?? '0.0',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Price
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${tutor.tutorProfile?.hourlyRate ?? '0'}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      Text(
                        'per hour',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Bio
              if (tutor.tutorProfile?.bio.isNotEmpty == true)
                Text(
                  tutor.tutorProfile!.bio,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              
              const SizedBox(height: 12),
              
              // Subjects
              if (tutor.tutorProfile?.subjects.isNotEmpty == true)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: tutor.tutorProfile!.subjects.take(3).map((subject) {
                    return Chip(
                      label: Text(subject.name),
                      labelStyle: Theme.of(context).textTheme.bodySmall,
                      visualDensity: VisualDensity.compact,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
                      ),
                    );
                  }).toList()
                    ..addAll(
                      tutor.tutorProfile!.subjects.length > 3
                          ? [
                              Chip(
                                label: Text('+${tutor.tutorProfile!.subjects.length - 3} more'),
                                labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                visualDensity: VisualDensity.compact,
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                                ),
                              )
                            ]
                          : [],
                    ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials() {
    if (tutor.firstName.isNotEmpty) {
      return tutor.firstName[0].toUpperCase();
    }
    return tutor.username[0].toUpperCase();
  }

  String _getTutorName() {
    return tutor.fullName;
  }
}
