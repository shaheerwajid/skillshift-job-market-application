/// Model class representing a Badge/Achievement in the SkillShift marketplace
class Badge {
  final String id;
  final String name;
  final String description;
  final String iconUrl;
  final int xpRequired;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.iconUrl,
    required this.xpRequired,
  });

  /// Predefined badges for the app
  static List<Badge> get predefinedBadges => [
        Badge(
          id: 'first_job',
          name: 'First Job',
          description: 'Complete your first job',
          iconUrl: '🎯',
          xpRequired: 10,
        ),
        Badge(
          id: 'five_jobs',
          name: 'Rising Star',
          description: 'Complete 5 jobs',
          iconUrl: '⭐',
          xpRequired: 50,
        ),
        Badge(
          id: 'ten_jobs',
          name: 'Expert',
          description: 'Complete 10 jobs',
          iconUrl: '🏆',
          xpRequired: 100,
        ),
        Badge(
          id: 'twenty_jobs',
          name: 'Master',
          description: 'Complete 20 jobs',
          iconUrl: '👑',
          xpRequired: 200,
        ),
        Badge(
          id: 'fifty_jobs',
          name: 'Legend',
          description: 'Complete 50 jobs',
          iconUrl: '💎',
          xpRequired: 500,
        ),
      ];
}



