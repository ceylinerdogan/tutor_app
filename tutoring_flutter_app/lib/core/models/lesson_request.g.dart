// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LessonRequest _$LessonRequestFromJson(Map<String, dynamic> json) =>
    LessonRequest(
      id: (json['id'] as num).toInt(),
      student: User.fromJson(json['student'] as Map<String, dynamic>),
      tutor: User.fromJson(json['tutor'] as Map<String, dynamic>),
      subject: Subject.fromJson(json['subject'] as Map<String, dynamic>),
      startTime: DateTime.parse(json['start_time'] as String),
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$LessonRequestToJson(LessonRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'student': instance.student,
      'tutor': instance.tutor,
      'subject': instance.subject,
      'start_time': instance.startTime.toIso8601String(),
      'duration_minutes': instance.durationMinutes,
      'status': instance.status,
      'created_at': instance.createdAt.toIso8601String(),
    };

CreateLessonRequestData _$CreateLessonRequestDataFromJson(
        Map<String, dynamic> json) =>
    CreateLessonRequestData(
      tutorId: (json['tutor_id'] as num).toInt(),
      subjectId: (json['subject_id'] as num).toInt(),
      startTime: json['start_time'] as String,
      durationMinutes: (json['duration_minutes'] as num).toInt(),
    );

Map<String, dynamic> _$CreateLessonRequestDataToJson(
        CreateLessonRequestData instance) =>
    <String, dynamic>{
      'tutor_id': instance.tutorId,
      'subject_id': instance.subjectId,
      'start_time': instance.startTime,
      'duration_minutes': instance.durationMinutes,
    };
