import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  final int? count;
  final String? next;
  final String? previous;
  final List<T> results;

  ApiResponse({
    this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$ApiResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);

  bool get hasNext => next != null;
  bool get hasPrevious => previous != null;
}

@JsonSerializable()
class LoginResponse {
  final String access;
  final String refresh;
  final UserInfo user;

  LoginResponse({
    required this.access,
    required this.refresh,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);
}

@JsonSerializable()
class UserInfo {
  final int id;
  final String username;
  final String role;

  UserInfo({
    required this.id,
    required this.username,
    required this.role,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => _$UserInfoFromJson(json);
  Map<String, dynamic> toJson() => _$UserInfoToJson(this);

  bool get isTutor => role == 'tutor';
  bool get isStudent => role == 'student';
}

@JsonSerializable()
class ErrorResponse {
  final String? detail;
  final Map<String, dynamic>? errors;

  ErrorResponse({
    this.detail,
    this.errors,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) => _$ErrorResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ErrorResponseToJson(this);

  String get message {
    if (detail != null) return detail!;
    if (errors != null) {
      final firstError = errors!.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }
      return firstError.toString();
    }
    return 'An error occurred';
  }
}
