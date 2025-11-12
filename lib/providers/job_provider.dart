import 'package:flutter/foundation.dart';
import '../models/job_model.dart';
import '../services/local_job_service.dart';

/// Provider for managing job state across the app (LOCAL MODE - for demo)
class JobProvider with ChangeNotifier {
  final LocalJobService _jobService = LocalJobService();

  List<Job> _jobs = [];
  bool _isLoading = false;
  String? _error;

  List<Job> get jobs => _jobs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize and load jobs
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _jobs = await _jobService.getJobs();
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new job
  Future<bool> addJob({
    required String title,
    required String description,
    required String skill,
    required String pay,
    String duration = '1 day',
    required String employerId,
    List<String> attachmentUrls = const [],
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final jobId = await _jobService.addJob(
        title: title,
        description: description,
        skill: skill,
        pay: pay,
        duration: duration,
        employerId: employerId,
        attachmentUrls: attachmentUrls,
      );

      if (jobId != null) {
        // Reload jobs
        await initialize();
      }

      _isLoading = false;
      notifyListeners();

      return jobId != null;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

