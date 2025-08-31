import 'package:json_annotation/json_annotation.dart';

import 'user.dart';

part 'lesson_request.g.dart';

@JsonSerializable()
class LessonRequest {
  final int id;
  final User student;
  final User tutor;
  final Subject subject;
  @JsonKey(name: 'start_time')
  final DateTime startTime;
  @JsonKey(name: 'duration_minutes')
  final int durationMinutes;
  final String status;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  LessonRequest({
    required this.id,
    required this.student,
    required this.tutor,
    required this.subject,
    required this.startTime,
    required this.durationMinutes,
    required this.status,
    required this.createdAt,
  });

  factory LessonRequest.fromJson(Map<String, dynamic> json) => _$LessonRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LessonRequestToJson(this);

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  String get statusDisplay {
    switch (status) {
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

  String get durationDisplay {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}m';
    }
  }
}

@JsonSerializable()
class CreateLessonRequestData {
  @JsonKey(name: 'tutor_id')
  final int tutorId;
  @JsonKey(name: 'subject_id')
  final int subjectId;
  @JsonKey(name: 'start_time')
  final String startTime;
  @JsonKey(name: 'duration_minutes')
  final int durationMinutes;

  CreateLessonRequestData({
    required this.tutorId,
    required this.subjectId,
    required this.startTime,
    required this.durationMinutes,
  });

  factory CreateLessonRequestData.fromJson(Map<String, dynamic> json) => 
      _$CreateLessonRequestDataFromJson(json);
  Map<String, dynamic> toJson() => _$CreateLessonRequestDataToJson(this);
}
