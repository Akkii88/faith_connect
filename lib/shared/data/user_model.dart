import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

enum UserRole {
  worshiper,
  leader,
}

@JsonSerializable()
class UserModel {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String faith;
  final String? avatarUrl;
  final String? bio;
  final List<String> following; // List of UIDs
  final List<String> followers; // List of UIDs
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.faith,
    this.avatarUrl,
    this.bio,
    this.following = const [],
    this.followers = const [],
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
