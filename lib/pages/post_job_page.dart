import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/auth_provider.dart';
import '../services/local_job_service.dart';
import '../widgets/animated_button.dart';

/// Page for employers to post new jobs
class PostJobPage extends StatefulWidget {
  const PostJobPage({super.key});

  @override
  State<PostJobPage> createState() => _PostJobPageState();
}

class _PostJobPageState extends State<PostJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _skillController = TextEditingController();
  final _payController = TextEditingController();
  final _durationController = TextEditingController();
  
  final LocalJobService _jobService = LocalJobService();
  
  List<String> _attachmentUrls = [];
  bool _isSubmitting = false;
  bool _isUploading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _skillController.dispose();
    _payController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachments() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _isUploading = true;
        });

        // For now, just store file names (in production, upload to Firebase Storage)
        final fileNames = result.files.map((file) => file.name).toList();
        setState(() {
          _attachmentUrls = fileNames;
          _isUploading = false;
        });
      }
    } catch (e) {
      print('Error picking files: $e');
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<void> _submitJob() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.userData == null || authProvider.currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to post a job'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final jobId = await _jobService.addJob(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      skill: _skillController.text.trim(),
      pay: _payController.text.trim(),
      duration: _durationController.text.trim().isEmpty
          ? '1 day'
          : _durationController.text.trim(),
      employerId: authProvider.currentUserId!,
      attachmentUrls: _attachmentUrls,
    );

    setState(() {
      _isSubmitting = false;
    });

    if (!mounted) return;

    if (jobId != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Job posted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to post job. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post New Job'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title field
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Job Title',
                  hintText: 'e.g., Design a simple logo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a job title';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              // Description field
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the job requirements...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),
              // Skill field
              TextFormField(
                controller: _skillController,
                decoration: const InputDecoration(
                  labelText: 'Required Skill',
                  hintText: 'e.g., Graphic Design, Web Development',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a skill';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              // Pay field
              TextFormField(
                controller: _payController,
                decoration: const InputDecoration(
                  labelText: 'Pay',
                  hintText: 'e.g., ₨ 1000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.payments),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the pay amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Duration field
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(
                  labelText: 'Duration',
                  hintText: 'e.g., 1 day, 1 week, 2 weeks',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.access_time),
                ),
              ),
              const SizedBox(height: 16),
              // Attachments
              OutlinedButton.icon(
                onPressed: _isUploading ? null : _pickAttachments,
                icon: _isUploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.attach_file),
                label: Text(_isUploading
                    ? 'Uploading...'
                    : _attachmentUrls.isEmpty
                        ? 'Add Attachments (Optional)'
                        : '${_attachmentUrls.length} file(s) selected'),
              ),
              if (_attachmentUrls.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _attachmentUrls.map((url) => Chip(
                        label: Text(url),
                        onDeleted: () {
                          setState(() {
                            _attachmentUrls.remove(url);
                          });
                        },
                      )).toList(),
                ),
              ],
              const SizedBox(height: 32),
              // Submit button
              AnimatedButton(
                text: 'Post Job',
                icon: Icons.post_add,
                isLoading: _isSubmitting,
                onPressed: _submitJob,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

