import 'package:cloud_firestore/cloud_firestore.dart';

/// Model class representing a Job Application
class Application {
  final String id;
  final String jobId;
  final String freelancerId;
  final String name;
  final String email;
  final String? coverLetter;
  final DateTime appliedAt;
  final String status; // 'pending', 'accepted', 'rejected'

  Application({
    required this.id,
    required this.jobId,
    required this.freelancerId,
    required this.name,
    required this.email,
    this.coverLetter,
    required this.appliedAt,
    this.status = 'pending',
  });

  /// Create an Application from Firestore document
  factory Application.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Application(
      id: doc.id,
      jobId: data['jobId'] ?? '',
      freelancerId: data['freelancerId'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      coverLetter: data['coverLetter'],
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'pending',
    );
  }

  /// Convert Application to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'jobId': jobId,
      'freelancerId': freelancerId,
      'name': name,
      'email': email,
      'coverLetter': coverLetter,
      'appliedAt': Timestamp.fromDate(appliedAt),
      'status': status,
    };
  }
}

