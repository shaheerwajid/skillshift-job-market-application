# SkillShift - Micro-Job Marketplace

A Flutter application for students and freelancers to find and post short-term micro jobs.

## 🚀 Features

- **View Jobs**: Browse all available micro jobs in a clean card layout
- **Post Jobs**: Create new job postings with title, description, skill, and pay
- **Apply to Jobs**: Submit applications with name and email
- **Real-time Updates**: Jobs sync automatically using Firebase Firestore
- **Material 3 Design**: Modern, responsive UI that works on mobile and web

## 📋 Prerequisites

- Flutter SDK (latest stable version)
- Firebase account
- Android Studio / VS Code with Flutter extensions

## 🛠️ Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Firebase Setup

#### For Android:
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select an existing one
3. Add an Android app to your project
4. Download `google-services.json`
5. Place it in `android/app/google-services.json`
6. Make sure `android/build.gradle` has the Google services plugin

#### For iOS:
1. Add an iOS app to your Firebase project
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/GoogleService-Info.plist`

#### For Web:
1. Add a Web app to your Firebase project
2. Copy the Firebase configuration
3. Update `lib/main.dart` with your Firebase config (or use Firebase CLI)

### 3. Enable Firestore

1. In Firebase Console, go to **Firestore Database**
2. Click **Create Database**
3. Start in **test mode** (for development)
4. Choose your preferred location

### 4. Run the App

```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point with Firebase initialization
├── models/
│   └── job_model.dart       # Job and JobApplication data models
├── services/
│   └── firebase_service.dart # Firestore operations
├── providers/
│   └── job_provider.dart    # State management with Provider
└── pages/
    ├── home_page.dart       # Main page with job listings
    ├── add_job_page.dart    # Form to post new jobs
    └── job_detail_page.dart # Job details and application
```

## 🗄️ Firestore Structure

```
jobs (collection)
└── {jobId}
    ├── title: string
    ├── description: string
    ├── skill: string
    ├── pay: string
    ├── createdAt: timestamp
    └── applications (subcollection)
        └── {applicationId}
            ├── name: string
            ├── email: string
            └── appliedAt: timestamp
```

## 🎨 UI Features

- Material 3 design system
- Responsive layout (mobile + web)
- Loading indicators
- Error handling with retry options
- Smooth page transitions
- Color-coded skill tags and pay badges

## 📝 Notes

- No authentication required for MVP (uses local temporary user)
- All data is stored in Firestore
- Real-time updates using Firestore streams
- Optimized for fast performance

## 🔧 Troubleshooting

### Firebase not initialized
- Make sure `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is in the correct location
- Run `flutter clean` and `flutter pub get`

### Firestore permission errors
- Check Firestore security rules in Firebase Console
- For development, use test mode rules

### Build errors
- Ensure Flutter SDK is up to date: `flutter upgrade`
- Clean and rebuild: `flutter clean && flutter pub get`

## 📄 License

This project is created for educational purposes.



