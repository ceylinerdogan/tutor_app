import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  final int id;
  final String username;
  final String email;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  final String role;
  @JsonKey(name: 'date_joined')
  final DateTime dateJoined;
  @JsonKey(name: 'tutor_profile')
  final TutorProfile? tutorProfile;
  @JsonKey(name: 'student_profile')
  final StudentProfile? studentProfile;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.dateJoined,
    this.tutorProfile,
    this.studentProfile,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  bool get isTutor => role == 'tutor';
  bool get isStudent => role == 'student';
  
  String get fullName => '$firstName $lastName';
}

@JsonSerializable()
class TutorProfile {
  final int id;
  final String bio;
  @JsonKey(name: 'hourly_rate')
  final String hourlyRate;
  final String rating;
  final List<Subject> subjects;

  TutorProfile({
    required this.id,
    required this.bio,
    required this.hourlyRate,
    required this.rating,
    required this.subjects,
  });

  factory TutorProfile.fromJson(Map<String, dynamic> json) => _$TutorProfileFromJson(json);
  Map<String, dynamic> toJson() => _$TutorProfileToJson(this);

  double get hourlyRateDouble => double.tryParse(hourlyRate) ?? 0.0;
  double get ratingDouble => double.tryParse(rating) ?? 0.0;
}

@JsonSerializable()
class StudentProfile {
  final int id;
  @JsonKey(name: 'grade_level')
  final String gradeLevel;

  StudentProfile({
    required this.id,
    required this.gradeLevel,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) => _$StudentProfileFromJson(json);
  Map<String, dynamic> toJson() => _$StudentProfileToJson(this);
}

@JsonSerializable()
class Subject {
  final int id;
  final String name;

  Subject({
    required this.id,
    required this.name,
  });

  factory Subject.fromJson(Map<String, dynamic> json) => _$SubjectFromJson(json);
  Map<String, dynamic> toJson() => _$SubjectToJson(this);
}
