import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class representing a Job in the SkillShift marketplace
class Job {
  final String id;
  final String title;
  final String description;
  final String skill;
  final String pay;
  final String duration; // e.g., "1 day", "1 week", "2 weeks"
  final String employerId;
  final List<String> attachmentUrls;
  final DateTime createdAt;

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.skill,
    required this.pay,
    this.duration = '1 day',
    required this.employerId,
    this.attachmentUrls = const [],
    required this.createdAt,
  });

  /// Create a Job from Firestore document
  factory Job.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Job(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      skill: data['skill'] ?? '',
      pay: data['pay'] ?? '',
      duration: data['duration'] ?? '1 day',
      employerId: data['employerId'] ?? '',
      attachmentUrls: List<String>.from(data['attachmentUrls'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert Job to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'skill': skill,
      'pay': pay,
      'duration': duration,
      'employerId': employerId,
      'attachmentUrls': attachmentUrls,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// Model class representing a Job Application
class JobApplication {
  final String id;
  final String name;
  final String email;
  final DateTime appliedAt;

  JobApplication({
    required this.id,
    required this.name,
    required this.email,
    required this.appliedAt,
  });

  /// Create a JobApplication from Firestore document
  factory JobApplication.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return JobApplication(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert JobApplication to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'appliedAt': Timestamp.fromDate(appliedAt),
    };
  }
}

