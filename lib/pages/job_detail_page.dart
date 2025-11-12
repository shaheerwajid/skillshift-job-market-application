import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/job_model.dart';
import '../models/user_model.dart';
import '../models/application_model.dart';
import '../services/local_job_service.dart';
import '../providers/auth_provider.dart';
import '../providers/job_provider.dart';
import '../widgets/skill_chip.dart';
import '../widgets/animated_button.dart';

/// Page displaying full job details with apply/view applicants functionality
class JobDetailPage extends StatefulWidget {
  final String jobId;

  const JobDetailPage({super.key, required this.jobId});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  final LocalJobService _jobService = LocalJobService();
  Job? _job;
  List<Application> _applications = [];
  bool _isLoading = true;
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    _loadJob();
  }

  Future<void> _loadJob() async {
    setState(() {
      _isLoading = true;
    });

    // Try to get from provider first
    final jobProvider = Provider.of<JobProvider>(context, listen: false);
    final jobFromProvider = jobProvider.jobs.firstWhere(
      (job) => job.id == widget.jobId,
      orElse: () => Job(
        id: '',
        title: '',
        description: '',
        skill: '',
        pay: '',
        duration: '1 day',
        employerId: '',
        createdAt: DateTime.now(),
      ),
    );

    if (jobFromProvider.id.isNotEmpty) {
      setState(() {
        _job = jobFromProvider;
        _isLoading = false;
      });
    } else {
      // Fallback to local service
      final job = await _jobService.getJobById(widget.jobId);
      setState(() {
        _job = job;
        _isLoading = false;
      });
    }

    // Load applications if user is employer
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.userData != null &&
        authProvider.userData!.role == UserRole.employer &&
        _job != null &&
        _job!.employerId == authProvider.userData!.id) {
      _loadApplications();
    }
  }

  Future<void> _loadApplications() async {
    final applications = await _jobService.getJobApplications(widget.jobId);
    if (mounted) {
      setState(() {
        _applications = applications;
      });
    }
  }

  Future<void> _showApplyDialog() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.userData == null || authProvider.currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to apply'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final coverLetterController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply to Job'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: coverLetterController,
                  decoration: const InputDecoration(
                    labelText: 'Cover Letter (Optional)',
                    hintText: 'Tell the employer why you\'re a good fit...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey.shade600,
            ),
            child: const Text('Cancel'),
          ),
          AnimatedButton(
            text: 'Apply',
            onPressed: () async {
              Navigator.pop(context);
              await _applyToJob(coverLetterController.text.trim());
            },
            backgroundColor: Theme.of(context).colorScheme.primary,
            textColor: Theme.of(context).colorScheme.onPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ],
      ),
    );

    coverLetterController.dispose();
  }

  Future<void> _applyToJob(String coverLetter) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.userData == null || authProvider.currentUserId == null) {
      return;
    }

    setState(() {
      _isApplying = true;
    });

    final success = await _jobService.applyToJob(
      jobId: widget.jobId,
      freelancerId: authProvider.currentUserId!,
      name: authProvider.userData!.name,
      email: authProvider.userData!.email,
      coverLetter: coverLetter.isEmpty ? null : coverLetter,
    );

    setState(() {
      _isApplying = false;
    });

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Application submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to submit application. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Job Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_job == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Job Details')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text('Job not found'),
            ],
          ),
        ),
      );
    }

    final job = _job!;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isEmployer = authProvider.userData != null &&
        authProvider.userData!.role == UserRole.employer &&
        job.employerId == authProvider.userData!.id;
    final isFreelancer = authProvider.userData != null &&
        authProvider.userData!.role == UserRole.freelancer;

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SkillChip(skill: job.skill),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.payments,
                              size: 16,
                              color: Theme.of(context).colorScheme.onSecondaryContainer,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              job.pay,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Theme.of(context).colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              job.duration,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    job.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                      height: 1.5,
                    ),
                  ),
                  if (job.attachmentUrls.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Attachments',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: job.attachmentUrls.map((url) => Chip(
                            label: Text(url),
                          )).toList(),
                    ),
                  ],
                  // Applications section (for employers)
                  if (isEmployer) ...[
                    const SizedBox(height: 32),
                    const Text(
                      'Applications',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_applications.isEmpty)
                      const Text('No applications yet.')
                    else
                      ..._applications.map((app) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(app.name),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(app.email),
                                  if (app.coverLetter != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      app.coverLetter!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Chip(
                                    label: Text(app.status),
                                    labelStyle: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton(
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    child: const Text('Accept'),
                                    onTap: () async {
                                      await _jobService.updateApplicationStatus(
                                        jobId: widget.jobId,
                                        applicationId: app.id,
                                        status: 'accepted',
                                      );
                                      _loadApplications();
                                    },
                                  ),
                                  PopupMenuItem(
                                    child: const Text('Reject'),
                                    onTap: () async {
                                      await _jobService.updateApplicationStatus(
                                        jobId: widget.jobId,
                                        applicationId: app.id,
                                        status: 'rejected',
                                      );
                                      _loadApplications();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          )),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: isFreelancer && !isEmployer
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AnimatedButton(
                  text: 'Apply Now',
                  icon: Icons.send,
                  isLoading: _isApplying,
                  onPressed: _showApplyDialog,
                ),
              ),
            )
          : null,
    );
  }
}
