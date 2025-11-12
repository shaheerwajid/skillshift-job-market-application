import 'package:cloud_firestore/cloud_firestore.dart';

/// User roles in the SkillShift marketplace
enum UserRole {
  freelancer,
  employer,
}

/// Model class representing a User in the SkillShift marketplace
class User {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final int xp;
  final List<String> badges;
  final String? profilePicUrl;
  final List<String> skills;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.xp = 0,
    this.badges = const [],
    this.profilePicUrl,
    this.skills = const [],
    required this.createdAt,
  });

  /// Create a User from Firestore document
  factory User.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return User(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] == 'EMPLOYER'
          ? UserRole.employer
          : UserRole.freelancer,
      xp: data['xp'] ?? 0,
      badges: List<String>.from(data['badges'] ?? []),
      profilePicUrl: data['profilePicUrl'],
      skills: List<String>.from(data['skills'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert User to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'role': role == UserRole.employer ? 'EMPLOYER' : 'FREELANCER',
      'xp': xp,
      'badges': badges,
      'profilePicUrl': profilePicUrl,
      'skills': skills,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create a copy of User with updated fields
  User copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    int? xp,
    List<String>? badges,
    String? profilePicUrl,
    List<String>? skills,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      xp: xp ?? this.xp,
      badges: badges ?? this.badges,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      skills: skills ?? this.skills,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Create a User from local JSON (for local storage)
  factory User.fromLocalJson(Map<String, dynamic> data) {
    return User(
      id: data['id'] ?? '',
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] == 'EMPLOYER' || data['role'] == 'employer'
          ? UserRole.employer
          : UserRole.freelancer,
      xp: data['xp'] ?? 0,
      badges: List<String>.from(data['badges'] ?? []),
      profilePicUrl: data['profilePicUrl'],
      skills: List<String>.from(data['skills'] ?? []),
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }

  /// Convert User to Map for local storage
  Map<String, dynamic> toLocalJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role == UserRole.employer ? 'EMPLOYER' : 'FREELANCER',
      'xp': xp,
      'badges': badges,
      'profilePicUrl': profilePicUrl,
      'skills': skills,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}


