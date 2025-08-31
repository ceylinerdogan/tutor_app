// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      id: (json['id'] as num).toInt(),
      username: json['username'] as String,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      role: json['role'] as String,
      dateJoined: DateTime.parse(json['date_joined'] as String),
      tutorProfile: json['tutor_profile'] == null
          ? null
          : TutorProfile.fromJson(
              json['tutor_profile'] as Map<String, dynamic>),
      studentProfile: json['student_profile'] == null
          ? null
          : StudentProfile.fromJson(
              json['student_profile'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'id': instance.id,
      'username': instance.username,
      'email': instance.email,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'role': instance.role,
      'date_joined': instance.dateJoined.toIso8601String(),
      'tutor_profile': instance.tutorProfile,
      'student_profile': instance.studentProfile,
    };

TutorProfile _$TutorProfileFromJson(Map<String, dynamic> json) => TutorProfile(
      id: (json['id'] as num).toInt(),
      bio: json['bio'] as String,
      hourlyRate: json['hourly_rate'] as String,
      rating: json['rating'] as String,
      subjects: (json['subjects'] as List<dynamic>)
          .map((e) => Subject.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TutorProfileToJson(TutorProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'bio': instance.bio,
      'hourly_rate': instance.hourlyRate,
      'rating': instance.rating,
      'subjects': instance.subjects,
    };

StudentProfile _$StudentProfileFromJson(Map<String, dynamic> json) =>
    StudentProfile(
      id: (json['id'] as num).toInt(),
      gradeLevel: json['grade_level'] as String,
    );

Map<String, dynamic> _$StudentProfileToJson(StudentProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'grade_level': instance.gradeLevel,
    };

Subject _$SubjectFromJson(Map<String, dynamic> json) => Subject(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
    );

Map<String, dynamic> _$SubjectToJson(Subject instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };
