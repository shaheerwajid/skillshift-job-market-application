import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'local_auth_service.dart';

/// Service to populate demo data for the app
class DemoDataService {
  static const String _demoDataInitializedKey = 'demo_data_initialized';
  static const String _demoJobsKey = 'demo_jobs';
  static const String _demoApplicationsKey = 'demo_applications';
  
  final LocalAuthService _authService = LocalAuthService();

  /// Check if demo data has been initialized
  Future<bool> isInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_demoDataInitializedKey) ?? false;
  }

  /// Initialize all demo data
  Future<void> initializeDemoData() async {
    if (await isInitialized()) {
      print('Demo data already initialized');
      return;
    }

    print('Initializing demo data...');
    
    // Create sample users
    await _createSampleUsers();
    
    // Create sample jobs
    await _createSampleJobs();
    
    // Create sample applications
    await _createSampleApplications();
    
    // Mark as initialized
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_demoDataInitializedKey, true);
    
    print('Demo data initialized successfully!');
  }

  /// Create sample users with profile pictures
  Future<void> _createSampleUsers() async {
    final sampleUsers = [
      // Employers
      {
        'email': 'john@techcorp.com',
        'password': 'password123',
        'name': 'John Smith',
        'role': UserRole.employer,
        'profilePicUrl': 'https://i.pravatar.cc/150?img=12',
        'xp': 0,
        'badges': [],
        'skills': ['Project Management', 'Business Development'],
      },
      {
        'email': 'sarah@designstudio.com',
        'password': 'password123',
        'name': 'Sarah Johnson',
        'role': UserRole.employer,
        'profilePicUrl': 'https://i.pravatar.cc/150?img=47',
        'xp': 0,
        'badges': [],
        'skills': ['Creative Direction'],
      },
      {
        'email': 'mike@startup.io',
        'password': 'password123',
        'name': 'Mike Chen',
        'role': UserRole.employer,
        'profilePicUrl': 'https://i.pravatar.cc/150?img=33',
        'xp': 0,
        'badges': [],
        'skills': ['Entrepreneurship', 'Marketing'],
      },
      
      // Freelancers
      {
        'email': 'alex@freelancer.com',
        'password': 'password123',
        'name': 'Alex Rodriguez',
        'role': UserRole.freelancer,
        'profilePicUrl': 'https://i.pravatar.cc/150?img=51',
        'xp': 250,
        'badges': ['First Job', 'Top Performer'],
        'skills': ['Graphic Design', 'UI/UX Design', 'Logo Design'],
      },
      {
        'email': 'emma@designer.com',
        'password': 'password123',
        'name': 'Emma Wilson',
        'role': UserRole.freelancer,
        'profilePicUrl': 'https://i.pravatar.cc/150?img=20',
        'xp': 500,
        'badges': ['First Job', 'Top Performer', 'Expert'],
        'skills': ['Web Development', 'React', 'Node.js'],
      },
      {
        'email': 'david@developer.com',
        'password': 'password123',
        'name': 'David Kim',
        'role': UserRole.freelancer,
        'profilePicUrl': 'https://i.pravatar.cc/150?img=15',
        'xp': 750,
        'badges': ['First Job', 'Top Performer', 'Expert', 'Master'],
        'skills': ['Mobile Development', 'Flutter', 'iOS', 'Android'],
      },
      {
        'email': 'lisa@writer.com',
        'password': 'password123',
        'name': 'Lisa Anderson',
        'role': UserRole.freelancer,
        'profilePicUrl': 'https://i.pravatar.cc/150?img=9',
        'xp': 300,
        'badges': ['First Job', 'Top Performer'],
        'skills': ['Content Writing', 'Copywriting', 'SEO'],
      },
      {
        'email': 'james@marketer.com',
        'password': 'password123',
        'name': 'James Brown',
        'role': UserRole.freelancer,
        'profilePicUrl': 'https://i.pravatar.cc/150?img=68',
        'xp': 400,
        'badges': ['First Job', 'Top Performer', 'Expert'],
        'skills': ['Digital Marketing', 'Social Media', 'SEO'],
      },
    ];

    for (var userData in sampleUsers) {
      try {
        await _authService.signUp(
          email: userData['email'] as String,
          password: userData['password'] as String,
          name: userData['name'] as String,
          role: userData['role'] as UserRole,
        );
        
        // Update user with additional data
        final users = await _authService.getUsers();
        final userId = users.entries.firstWhere(
          (entry) => entry.value['user']['email'] == userData['email'],
        ).key;
        
        await _authService.updateUserData(userId, {
          'profilePicUrl': userData['profilePicUrl'],
          'xp': userData['xp'],
          'badges': userData['badges'],
          'skills': userData['skills'],
        });
      } catch (e) {
        print('Error creating user ${userData['email']}: $e');
      }
    }
  }

  /// Create sample jobs
  Future<void> _createSampleJobs() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get employer user IDs
    final users = await _authService.getUsers();
    final employers = users.entries.where((entry) => 
      entry.value['user']['role'] == 'EMPLOYER'
    ).toList();
    
    if (employers.isEmpty) {
      print('No employers found, skipping job creation');
      return;
    }

    final sampleJobs = [
      {
        'title': 'Design a Modern Logo for Tech Startup',
        'description': 'Looking for a talented graphic designer to create a modern, minimalist logo for our tech startup. The logo should represent innovation and technology. We need vector files (AI, SVG) and different variations (horizontal, vertical, icon only).',
        'skill': 'Graphic Design',
        'pay': '₨ 5,000',
        'duration': '3 days',
        'employerId': employers[0].key,
        'createdAt': DateTime.now().subtract(const Duration(days: 2)),
      },
      {
        'title': 'Build a Responsive Landing Page',
        'description': 'Need a professional landing page for our new product launch. Should be fully responsive, modern design, and optimized for conversions. Technologies: React, Tailwind CSS preferred.',
        'skill': 'Web Development',
        'pay': '₨ 15,000',
        'duration': '1 week',
        'employerId': employers[0].key,
        'createdAt': DateTime.now().subtract(const Duration(days: 1)),
      },
      {
        'title': 'Create Social Media Content (10 Posts)',
        'description': 'Looking for a creative content creator to design 10 engaging social media posts for Instagram and Facebook. Should include graphics, captions, and hashtags. Brand guidelines will be provided.',
        'skill': 'Content Writing',
        'pay': '₨ 3,000',
        'duration': '2 days',
        'employerId': employers[1].key,
        'createdAt': DateTime.now().subtract(const Duration(hours: 12)),
      },
      {
        'title': 'Develop Flutter Mobile App UI',
        'description': 'Need a Flutter developer to create a beautiful UI for our mobile app. The app is for food delivery. Should follow Material Design 3 guidelines and be pixel-perfect.',
        'skill': 'Mobile Development',
        'pay': '₨ 25,000',
        'duration': '2 weeks',
        'employerId': employers[2].key,
        'createdAt': DateTime.now().subtract(const Duration(hours: 6)),
      },
      {
        'title': 'Write Blog Post About AI Trends',
        'description': 'Need a well-researched, SEO-optimized blog post (1500+ words) about current AI trends in 2024. Should be engaging, informative, and include proper citations.',
        'skill': 'Content Writing',
        'pay': '₨ 2,500',
        'duration': '2 days',
        'employerId': employers[0].key,
        'createdAt': DateTime.now().subtract(const Duration(hours: 3)),
      },
      {
        'title': 'Design Product Packaging',
        'description': 'Looking for a packaging designer to create eye-catching product packaging for our new line of organic skincare products. Need 3D mockups and print-ready files.',
        'skill': 'Graphic Design',
        'pay': '₨ 8,000',
        'duration': '5 days',
        'employerId': employers[1].key,
        'createdAt': DateTime.now().subtract(const Duration(hours: 1)),
      },
      {
        'title': 'Setup Digital Marketing Campaign',
        'description': 'Need an experienced digital marketer to set up and manage a Facebook and Google Ads campaign for our e-commerce store. Budget: ₨ 50,000/month.',
        'skill': 'Digital Marketing',
        'pay': '₨ 10,000',
        'duration': '1 month',
        'employerId': employers[2].key,
        'createdAt': DateTime.now(),
      },
    ];

    final jobsJson = prefs.getString(_demoJobsKey);
    final jobs = jobsJson != null 
        ? List<Map<String, dynamic>>.from(jsonDecode(jobsJson))
        : <Map<String, dynamic>>[];

    for (var jobData in sampleJobs) {
      final createdAt = jobData['createdAt'] as DateTime;
      final job = {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + 
              (jobs.length + sampleJobs.indexOf(jobData)).toString(),
        'title': jobData['title'],
        'description': jobData['description'],
        'skill': jobData['skill'],
        'pay': jobData['pay'],
        'duration': jobData['duration'],
        'employerId': jobData['employerId'],
        'createdAt': createdAt.toIso8601String(),
        'attachmentUrls': <String>[],
      };
      jobs.add(job);
    }

    await prefs.setString(_demoJobsKey, jsonEncode(jobs));
  }

  /// Create sample applications
  Future<void> _createSampleApplications() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get jobs
    final jobsJson = prefs.getString(_demoJobsKey);
    if (jobsJson == null) return;
    
    final jobs = List<Map<String, dynamic>>.from(jsonDecode(jobsJson));
    if (jobs.isEmpty) return;
    
    // Get freelancer user IDs
    final users = await _authService.getUsers();
    final freelancers = users.entries.where((entry) => 
      entry.value['user']['role'] == 'FREELANCER'
    ).toList();
    
    if (freelancers.isEmpty) return;

    final applicationsJson = prefs.getString(_demoApplicationsKey);
    final applications = applicationsJson != null
        ? Map<String, List<Map<String, dynamic>>>.from(
            jsonDecode(applicationsJson).map((key, value) => 
              MapEntry(key, List<Map<String, dynamic>>.from(value))
            )
          )
        : <String, List<Map<String, dynamic>>>{};

    // Create applications for some jobs
    final sampleApplications = [
      {
        'jobIndex': 0, // Logo design job
        'freelancerIndex': 0, // Alex Rodriguez
        'coverLetter': 'I have 5+ years of experience in logo design and have created logos for 50+ startups. I specialize in minimalist, modern designs that capture brand essence. I can deliver multiple concepts within 24 hours.',
      },
      {
        'jobIndex': 0,
        'freelancerIndex': 1, // Emma Wilson
        'coverLetter': 'As a UI/UX designer, I understand how logos work across different platforms. I can create a versatile logo system that works for both digital and print media.',
      },
      {
        'jobIndex': 1, // Landing page job
        'freelancerIndex': 1, // Emma Wilson
        'coverLetter': 'I\'m a full-stack developer with expertise in React and modern web technologies. I\'ve built 20+ landing pages with conversion rates above industry average. I can deliver a pixel-perfect, fast-loading page.',
      },
      {
        'jobIndex': 2, // Social media content
        'freelancerIndex': 3, // Lisa Anderson
        'coverLetter': 'I specialize in creating engaging social media content that drives engagement. I can create posts that align with your brand voice and resonate with your target audience.',
      },
      {
        'jobIndex': 3, // Flutter app UI
        'freelancerIndex': 2, // David Kim
        'coverLetter': 'I\'m a Flutter expert with 3+ years of experience. I\'ve built 10+ production apps with beautiful UIs following Material Design. I can create a stunning, performant UI for your food delivery app.',
      },
      {
        'jobIndex': 4, // Blog post
        'freelancerIndex': 3, // Lisa Anderson
        'coverLetter': 'I\'m a tech writer with expertise in AI and emerging technologies. I can write a comprehensive, well-researched blog post that\'s both informative and SEO-optimized.',
      },
      {
        'jobIndex': 5, // Product packaging
        'freelancerIndex': 0, // Alex Rodriguez
        'coverLetter': 'I have extensive experience in packaging design, especially for beauty and skincare brands. I can create packaging that stands out on shelves and reflects your brand values.',
      },
      {
        'jobIndex': 6, // Digital marketing
        'freelancerIndex': 4, // James Brown
        'coverLetter': 'I\'ve managed digital marketing campaigns for 30+ e-commerce stores with an average ROI of 300%. I can set up and optimize your Facebook and Google Ads campaigns for maximum results.',
      },
    ];

    for (var appData in sampleApplications) {
      final job = jobs[appData['jobIndex'] as int];
      final freelancer = freelancers[appData['freelancerIndex'] as int];
      final freelancerUser = User.fromLocalJson(freelancer.value['user']);
      
      if (!applications.containsKey(job['id'])) {
        applications[job['id']] = [];
      }
      
      final application = {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + 
              sampleApplications.indexOf(appData).toString(),
        'jobId': job['id'],
        'freelancerId': freelancer.key,
        'name': freelancerUser.name,
        'email': freelancerUser.email,
        'coverLetter': appData['coverLetter'],
        'status': 'pending',
        'appliedAt': DateTime.now()
            .subtract(Duration(hours: sampleApplications.indexOf(appData)))
            .toIso8601String(),
      };
      
      applications[job['id']]!.add(application);
    }

    await prefs.setString(_demoApplicationsKey, jsonEncode(applications));
  }

  /// Get all demo jobs
  Future<List<Map<String, dynamic>>> getDemoJobs() async {
    final prefs = await SharedPreferences.getInstance();
    final jobsJson = prefs.getString(_demoJobsKey);
    if (jobsJson == null) return [];
    
    return List<Map<String, dynamic>>.from(jsonDecode(jobsJson));
  }

  /// Get applications for a job
  Future<List<Map<String, dynamic>>> getJobApplications(String jobId) async {
    final prefs = await SharedPreferences.getInstance();
    final applicationsJson = prefs.getString(_demoApplicationsKey);
    if (applicationsJson == null) return [];
    
    final applications = Map<String, List<Map<String, dynamic>>>.from(
      jsonDecode(applicationsJson).map((key, value) => 
        MapEntry(key, List<Map<String, dynamic>>.from(value))
      )
    );
    
    return applications[jobId] ?? [];
  }

  /// Reset demo data (for testing)
  Future<void> resetDemoData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_demoDataInitializedKey);
    await prefs.remove(_demoJobsKey);
    await prefs.remove(_demoApplicationsKey);
    // Note: Users are kept in local_auth_service, so they won't be deleted
  }
}

