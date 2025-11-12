import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/job_model.dart';
import '../models/application_model.dart';
import 'demo_data_service.dart';

/// Local job service for demo mode
class LocalJobService {
  final DemoDataService _demoDataService = DemoDataService();
  static const String _demoJobsKey = 'demo_jobs';
  static const String _demoApplicationsKey = 'demo_applications';

  /// Get all jobs
  Future<List<Job>> getJobs() async {
    final jobsData = await _demoDataService.getDemoJobs();
    return jobsData.map((jobData) => _jobFromMap(jobData)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Get a single job by ID
  Future<Job?> getJobById(String jobId) async {
    final jobs = await getJobs();
    try {
      return jobs.firstWhere((job) => job.id == jobId);
    } catch (e) {
      return null;
    }
  }

  /// Add a new job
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
      final prefs = await SharedPreferences.getInstance();
      final jobsJson = prefs.getString(_demoJobsKey);
      final jobs = jobsJson != null
          ? List<Map<String, dynamic>>.from(jsonDecode(jobsJson))
          : <Map<String, dynamic>>[];

      final jobId = DateTime.now().millisecondsSinceEpoch.toString();
      final job = {
        'id': jobId,
        'title': title,
        'description': description,
        'skill': skill,
        'pay': pay,
        'duration': duration,
        'employerId': employerId,
        'attachmentUrls': attachmentUrls,
        'createdAt': DateTime.now().toIso8601String(),
      };

      jobs.add(job);
      await prefs.setString(_demoJobsKey, jsonEncode(jobs));
      return jobId;
    } catch (e) {
      print('Error adding job: $e');
      return null;
    }
  }

  /// Update a job
  Future<bool> updateJob(String jobId, Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jobsJson = prefs.getString(_demoJobsKey);
      if (jobsJson == null) return false;

      final jobs = List<Map<String, dynamic>>.from(jsonDecode(jobsJson));
      final jobIndex = jobs.indexWhere((job) => job['id'] == jobId);
      if (jobIndex == -1) return false;

      jobs[jobIndex].addAll(data);
      await prefs.setString(_demoJobsKey, jsonEncode(jobs));
      return true;
    } catch (e) {
      print('Error updating job: $e');
      return false;
    }
  }

  /// Delete a job
  Future<bool> deleteJob(String jobId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jobsJson = prefs.getString(_demoJobsKey);
      if (jobsJson == null) return false;

      final jobs = List<Map<String, dynamic>>.from(jsonDecode(jobsJson));
      jobs.removeWhere((job) => job['id'] == jobId);
      await prefs.setString(_demoJobsKey, jsonEncode(jobs));
      return true;
    } catch (e) {
      print('Error deleting job: $e');
      return false;
    }
  }

  /// Get jobs by employer
  Future<List<Job>> getJobsByEmployer(String employerId) async {
    final jobs = await getJobs();
    return jobs.where((job) => job.employerId == employerId).toList();
  }

  /// Apply to a job
  Future<bool> applyToJob({
    required String jobId,
    required String freelancerId,
    required String name,
    required String email,
    String? coverLetter,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final applicationsJson = prefs.getString(_demoApplicationsKey);
      final applications = applicationsJson != null
          ? Map<String, List<Map<String, dynamic>>>.from(
              jsonDecode(applicationsJson).map((key, value) =>
                  MapEntry(key, List<Map<String, dynamic>>.from(value))))
          : <String, List<Map<String, dynamic>>>{};

      if (!applications.containsKey(jobId)) {
        applications[jobId] = [];
      }

      final application = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'jobId': jobId,
        'freelancerId': freelancerId,
        'name': name,
        'email': email,
        'coverLetter': coverLetter,
        'status': 'pending',
        'appliedAt': DateTime.now().toIso8601String(),
      };

      applications[jobId]!.add(application);
      await prefs.setString(_demoApplicationsKey, jsonEncode(applications));
      return true;
    } catch (e) {
      print('Error applying to job: $e');
      return false;
    }
  }

  /// Get all applications for a specific job
  Future<List<Application>> getJobApplications(String jobId) async {
    final applicationsData = await _demoDataService.getJobApplications(jobId);
    return applicationsData.map((appData) => _applicationFromMap(appData)).toList()
      ..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
  }

  /// Update application status
  Future<bool> updateApplicationStatus({
    required String jobId,
    required String applicationId,
    required String status,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final applicationsJson = prefs.getString(_demoApplicationsKey);
      if (applicationsJson == null) return false;

      final applications = Map<String, List<Map<String, dynamic>>>.from(
        jsonDecode(applicationsJson).map((key, value) =>
            MapEntry(key, List<Map<String, dynamic>>.from(value)))
      );

      if (!applications.containsKey(jobId)) return false;

      final appIndex = applications[jobId]!.indexWhere(
        (app) => app['id'] == applicationId
      );
      if (appIndex == -1) return false;

      applications[jobId]![appIndex]['status'] = status;
      await prefs.setString(_demoApplicationsKey, jsonEncode(applications));
      return true;
    } catch (e) {
      print('Error updating application status: $e');
      return false;
    }
  }

  /// Convert map to Job model
  Job _jobFromMap(Map<String, dynamic> data) {
    return Job(
      id: data['id'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      skill: data['skill'] ?? '',
      pay: data['pay'] ?? '',
      duration: data['duration'] ?? '1 day',
      employerId: data['employerId'] ?? '',
      attachmentUrls: List<String>.from(data['attachmentUrls'] ?? []),
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }

  /// Convert map to Application model
  Application _applicationFromMap(Map<String, dynamic> data) {
    return Application(
      id: data['id'] ?? '',
      jobId: data['jobId'] ?? '',
      freelancerId: data['freelancerId'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      coverLetter: data['coverLetter'],
      appliedAt: data['appliedAt'] != null
          ? DateTime.parse(data['appliedAt'])
          : DateTime.now(),
      status: data['status'] ?? 'pending',
    );
  }
}

