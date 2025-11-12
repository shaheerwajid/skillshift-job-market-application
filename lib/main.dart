import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/job_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/freelancer_dashboard.dart';
import 'pages/employer_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  // Note: User needs to add google-services.json for Android
  // and GoogleService-Info.plist for iOS
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Firebase initialization error: $e');
    // Continue anyway - error will show when trying to use Firebase
  }
  
  runApp(const SkillShiftApp());
}

class SkillShiftApp extends StatelessWidget {
  const SkillShiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => JobProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          // Show loading screen while theme is initializing
          if (themeProvider.isLoading) {
            return MaterialApp(
              title: 'SkillShift',
              debugShowCheckedModeBanner: false,
              home: Scaffold(
                body: Center(
                  child: CircularProgressIndicator(
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
              ),
            );
          }
          
          return MaterialApp(
            title: 'SkillShift',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.light(
                primary: const Color(0xFF1E3A8A), // Modern dark blue
                secondary: const Color(0xFF3B82F6), // Lighter blue
                surface: Colors.white,
                background: const Color(0xFFF8FAFC), // Light gray background
                error: Colors.red,
                onPrimary: Colors.white,
                onSecondary: Colors.white,
                onSurface: const Color(0xFF1E293B), // Dark gray text
                onBackground: const Color(0xFF1E293B),
                onError: Colors.white,
                brightness: Brightness.light,
              ),
              cardTheme: CardThemeData(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
                color: Colors.white,
              ),
              appBarTheme: AppBarTheme(
                elevation: 0,
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1E293B),
                centerTitle: false,
                titleTextStyle: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              textTheme: GoogleFonts.interTextTheme().copyWith(
                displayLarge: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
                displayMedium: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
                headlineMedium: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
                titleLarge: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
                bodyLarge: GoogleFonts.inter(
                  fontSize: 16,
                  color: const Color(0xFF475569),
                ),
                bodyMedium: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.dark(
                primary: const Color(0xFF60A5FA), // Bright blue for dark mode
                secondary: const Color(0xFF3B82F6), // Medium blue
                surface: const Color(0xFF1E293B), // Dark slate
                background: const Color(0xFF0F172A), // Very dark blue-black
                error: const Color(0xFFEF4444), // Softer red
                onPrimary: Colors.white,
                onSecondary: Colors.white,
                onSurface: const Color(0xFFE2E8F0), // Light gray for text
                onBackground: const Color(0xFFE2E8F0),
                onError: Colors.white,
                brightness: Brightness.dark,
                primaryContainer: const Color(0xFF1E3A8A), // Dark blue container
                onPrimaryContainer: const Color(0xFFE2E8F0),
                secondaryContainer: const Color(0xFF1E40AF),
                onSecondaryContainer: Colors.white,
                tertiary: const Color(0xFF8B5CF6), // Purple accent
                onTertiary: Colors.white,
              ),
              cardTheme: CardThemeData(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade700.withOpacity(0.3), width: 1),
                ),
                color: const Color(0xFF1E293B),
              ),
              appBarTheme: AppBarTheme(
                elevation: 0,
                backgroundColor: const Color(0xFF1E293B),
                foregroundColor: const Color(0xFFE2E8F0),
                centerTitle: false,
                titleTextStyle: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  elevation: 2,
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              textTheme: GoogleFonts.interTextTheme().copyWith(
                displayLarge: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFE2E8F0),
                ),
                displayMedium: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFE2E8F0),
                ),
                headlineMedium: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFE2E8F0),
                ),
                titleLarge: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFE2E8F0),
                ),
                bodyLarge: GoogleFonts.inter(
                  fontSize: 16,
                  color: const Color(0xFFCBD5E1),
                ),
                bodyMedium: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ),
            themeMode: themeProvider.themeMode,
            home: const SplashPage(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/freelancer': (context) => const FreelancerDashboard(),
              '/employer': (context) => const EmployerDashboard(),
            },
          );
        },
      ),
    );
  }
}
