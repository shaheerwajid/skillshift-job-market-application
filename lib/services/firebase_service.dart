import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/job_model.dart';
import '../models/user_model.dart';
import '../models/application_model.dart';

/// Service class for all Firestore operations
class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Collection references
  CollectionReference get _jobsCollection => _firestore.collection('jobs');
  CollectionReference get _usersCollection => _firestore.collection('users');

  /// Get all jobs ordered by creation date (newest first)
  Stream<List<Job>> getJobs() {
    return _jobsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Job.fromFirestore(doc))
            .toList());
  }

  /// Get a single job by ID
  Future<Job?> getJobById(String jobId) async {
    try {
      final doc = await _jobsCollection.doc(jobId).get();
      if (doc.exists) {
        return Job.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting job: $e');
      return null;
    }
  }

  /// Add a new job to Firestore
  Future<String?> addJob({
    required String title,
    required String description,
    required String skill,
    required String pay,
    required String duration,
    required String employerId,
    List<String> attachmentUrls = const [],
  }) async {
    try {
      final job = Job(
        id: '',
        title: title,
        description: description,
        skill: skill,
        pay: pay,
        duration: duration,
        employerId: employerId,
        attachmentUrls: attachmentUrls,
        createdAt: DateTime.now(),
      );

      final docRef = await _jobsCollection.add(job.toFirestore());
      return docRef.id;
    } catch (e) {
      print('Error adding job: $e');
      return null;
    }
  }

  /// Update a job
  Future<bool> updateJob(String jobId, Map<String, dynamic> data) async {
    try {
      await _jobsCollection.doc(jobId).update(data);
      return true;
    } catch (e) {
      print('Error updating job: $e');
      return false;
    }
  }

  /// Delete a job
  Future<bool> deleteJob(String jobId) async {
    try {
      await _jobsCollection.doc(jobId).delete();
      return true;
    } catch (e) {
      print('Error deleting job: $e');
      return false;
    }
  }

  /// Get jobs by employer
  Stream<List<Job>> getJobsByEmployer(String employerId) {
    return _jobsCollection
        .where('employerId', isEqualTo: employerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Job.fromFirestore(doc))
            .toList());
  }

  /// Apply to a job (adds application to subcollection)
  Future<bool> applyToJob({
    required String jobId,
    required String freelancerId,
    required String name,
    required String email,
    String? coverLetter,
  }) async {
    try {
      final application = Application(
        id: '',
        jobId: jobId,
        freelancerId: freelancerId,
        name: name,
        email: email,
        coverLetter: coverLetter,
        appliedAt: DateTime.now(),
      );

      await _jobsCollection
          .doc(jobId)
          .collection('applications')
          .add(application.toFirestore());
      return true;
    } catch (e) {
      print('Error applying to job: $e');
      return false;
    }
  }

  /// Get all applications for a specific job
  Stream<List<Application>> getJobApplications(String jobId) {
    return _jobsCollection
        .doc(jobId)
        .collection('applications')
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Application.fromFirestore(doc))
            .toList());
  }

  /// Get user data
  Future<User?> getUserData(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists) {
        return User.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  /// Update user data
  Future<bool> updateUserData(String userId, Map<String, dynamic> data) async {
    try {
      await _usersCollection.doc(userId).update(data);
      return true;
    } catch (e) {
      print('Error updating user data: $e');
      return false;
    }
  }

  /// Add XP to user
  Future<bool> addXP(String userId, int xp) async {
    try {
      await _usersCollection.doc(userId).update({
        'xp': FieldValue.increment(xp),
      });
      return true;
    } catch (e) {
      print('Error adding XP: $e');
      return false;
    }
  }

  /// Add badge to user
  Future<bool> addBadge(String userId, String badgeId) async {
    try {
      await _usersCollection.doc(userId).update({
        'badges': FieldValue.arrayUnion([badgeId]),
      });
      return true;
    } catch (e) {
      print('Error adding badge: $e');
      return false;
    }
  }

  /// Update application status
  Future<bool> updateApplicationStatus({
    required String jobId,
    required String applicationId,
    required String status,
  }) async {
    try {
      await _jobsCollection
          .doc(jobId)
          .collection('applications')
          .doc(applicationId)
          .update({'status': status});
      return true;
    } catch (e) {
      print('Error updating application status: $e');
      return false;
    }
  }
}

