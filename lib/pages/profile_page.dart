import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../models/badge_model.dart' as badge_model;
import '../services/storage_service.dart';
import '../services/local_auth_service.dart';

/// Profile page showing user information, XP, and badges
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final StorageService _storageService = StorageService();
  final LocalAuthService _authService = LocalAuthService();
  bool _isUploading = false;

  Future<void> _uploadProfilePicture() async {
    setState(() {
      _isUploading = true;
    });

    final imageFile = await _storageService.pickImageFromGallery();
    if (imageFile == null) {
      setState(() {
        _isUploading = false;
      });
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUserId == null) return;

    final url = await _storageService.uploadProfilePicture(
      userId: authProvider.currentUserId!,
      imageFile: imageFile,
    );

    if (url != null) {
      await _authService.updateUserData(
        authProvider.currentUserId!,
        {'profilePicUrl': url},
      );
      // Reload user data
      final userData = await _authService.getUserData(authProvider.currentUserId!);
      if (userData != null && mounted) {
        // The auth provider will update automatically via its listener
        setState(() {});
      }
    }

    setState(() {
      _isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.userData == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = authProvider.userData!;
          final predefinedBadges = badge_model.Badge.predefinedBadges;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile header
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundImage: user.profilePicUrl != null
                                ? NetworkImage(user.profilePicUrl!)
                                : null,
                            child: user.profilePicUrl == null
                                ? Text(
                                    user.name[0].toUpperCase(),
                                    style: const TextStyle(fontSize: 48),
                                  )
                                : null,
                          ),
                          if (!_isUploading)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                child: IconButton(
                                  icon: Icon(Icons.camera_alt, size: 20),
                                  onPressed: _uploadProfilePicture,
                                  color: Theme.of(context).colorScheme.onPrimary,
                                ),
                              ),
                            )
                          else
                            const Positioned(
                              bottom: 0,
                              right: 0,
                              child: CircularProgressIndicator(),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          user.email,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(
                          user.role == UserRole.freelancer ? 'Freelancer' : 'Employer',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // XP Section
                if (user.role == UserRole.freelancer) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 32),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Experience Points',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '${user.xp} XP',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Badges Section
                  const Text(
                    'Badges',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (user.badges.isEmpty)
                    const Text('No badges yet. Complete jobs to earn badges!')
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: user.badges.map((badgeId) {
                        final badge = predefinedBadges.firstWhere(
                          (b) => b.id == badgeId,
                          orElse: () => badge_model.Badge(
                            id: badgeId,
                            name: badgeId,
                            description: '',
                            iconUrl: '🏅',
                            xpRequired: 0,
                          ),
                        );
                        return Chip(
                          avatar: Text(badge.iconUrl),
                          label: Text(badge.name),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 24),
                ],
                // Skills Section
                const Text(
                  'Skills',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (user.skills.isEmpty)
                  const Text('No skills added yet.')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: user.skills.map((skill) => Chip(
                          label: Text(skill),
                        )).toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

