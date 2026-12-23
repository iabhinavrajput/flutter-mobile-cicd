# Flutter Todo App with GetX MVVM & Firebase

A modern Flutter todo application built with GetX state management, MVVM architecture pattern, and Firebase backend.

[![ci](https://github.com/iabhinavrajput/flutter-mobile-cicd/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/iabhinavrajput/flutter-mobile-cicd/actions/workflows/ci.yml)

## From a change to an app

Every pull request is checked and builds a real Android app. What is merged to `main` goes to the testers:

```mermaid
flowchart LR
  C[Change] --> F[Format, analyze] --> T[Tests] --> B[Build APK] --> V[Check version and signature]
  V -->|pull request| D[Download from the run]
  V -->|main| A[Testers get it through Firebase]
```

- **Tests** run without Firebase: stand-ins play the server, so also "offline", "wrong password" and "permission denied" are tried every time.
- **The same versions everywhere:** Flutter is fixed in the workflow, packages by `pubspec.lock`, actions by their commit.
- **Build number** comes from the run and always grows, as Android accepts no update without a higher one.
- **Signing key:** only builds of `main` get it, a pull request never does. `scripts/make-signing-key.sh` makes it. Without a key the app gets Android's debug key and is only for trying.
- `scripts/check-apk.sh` opens the finished app and reads version and signer from it, instead of trusting the settings.
- **No stored key for Google:** GitHub proves which repository and branch a run belongs to, and gets a pass for ten minutes. `scripts/setup-distribution.sh` sets this up, only for `main` and only for sending apps to testers.

```bash
flutter analyze && flutter test
```

## Features

- ✅ **GetX State Management** - Reactive state management with GetX
- 🏗️ **MVVM Architecture** - Clean separation of concerns
- 🔥 **Firebase Integration** - Firestore database and Authentication
- 👤 **Multiple Auth Options** - Email/Password, Anonymous sign-in
- 📱 **Responsive Design** - Works on all screen sizes
- 🌙 **Dark/Light Theme** - System theme support
- 📊 **Progress Tracking** - Visual progress indicators
- 🔍 **Filter & Search** - Filter by status, search functionality
- ⚡ **Real-time Updates** - Live synchronization with Firebase
- 🎨 **Material 3 Design** - Modern UI components

## Architecture

This app follows the **MVVM (Model-View-ViewModel)** pattern with GetX:

```
lib/
├── models/           # Data models
├── repositories/     # Data layer (Firebase operations)
├── controllers/      # ViewModels (Business logic)
├── views/           # UI screens
├── services/        # External services
└── main.dart        # App entry point
```

### Key Components

- **Models**: `TodoModel` - Data structure for todos
- **Repositories**: `TodoRepository`, `AuthRepository` - Data access layer
- **Controllers**: `TodoController`, `AuthController` - Business logic & state management
- **Views**: `HomeView`, `AuthView`, `AddTodoView`, `TodoDetailView` - UI screens

## Setup Instructions

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Firebase project
- Android Studio or VS Code
- Git

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd todo-app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Setup

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable **Firestore Database**
4. Enable **Authentication** (Email/Password and Anonymous)

#### Configure Firebase using FlutterFire CLI (Recommended)

**Step 1: Install Firebase CLI**
```bash
# Install Firebase CLI (if not already installed)
npm install -g firebase-tools

# Login to Firebase
firebase login
```

**Step 2: Install FlutterFire CLI**
```bash
dart pub global activate flutterfire_cli
```

**Step 3: Configure Firebase for your Flutter project**
```bash
# Run this in your project root directory
flutterfire configure
```

This command will:
- Generate `lib/firebase_options.dart` with your project configuration
- Set up Firebase for all platforms (Android, iOS, Web, etc.)
- Configure the necessary Firebase files automatically

**Alternative Manual Setup:**

**For Android:**
1. Download `google-services.json` from Firebase Console
2. Place it in `android/app/`

**For iOS:**
1. Download `GoogleService-Info.plist` from Firebase Console
2. Place it in `ios/Runner/`

The Firebase service is already configured to use the generated configuration from FlutterFire CLI.

### 4. Firestore Security Rules

Set up Firestore security rules in Firebase Console:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own todos
    match /todos/{document} {
      allow read, write: if request.auth != null 
        && request.auth.uid == resource.data.userId;
      allow create: if request.auth != null 
        && request.auth.uid == request.resource.data.userId;
    }
  }
}
```

### 5. Run the App

```bash
flutter run
```

## Usage

### Authentication
- **Sign Up**: Create new account with email/password
- **Sign In**: Login with existing credentials
- **Guest Mode**: Continue anonymously
- **Password Reset**: Reset forgotten password

### Todo Management
- **Add Todo**: Create new tasks with title and description
- **Edit Todo**: Update existing tasks
- **Toggle Status**: Mark tasks as complete/pending
- **Delete Todo**: Remove individual tasks
- **Bulk Delete**: Remove all completed tasks

### Filtering & Organization
- **All Tasks**: View all todos
- **Pending**: View incomplete tasks
- **Completed**: View finished tasks
- **Progress Tracking**: Visual completion percentage

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  
  # State Management
  get: ^4.6.6
  
  # Firebase
  firebase_core: ^3.6.0
  cloud_firestore: ^5.4.4
  firebase_auth: ^5.3.1
  
  # Additional packages
  intl: ^0.19.0
  uuid: ^4.5.1
```

## File Structure

```
lib/
├── controllers/
│   ├── auth_controller.dart      # Authentication logic
│   └── todo_controller.dart      # Todo CRUD operations
├── models/
│   └── todo_model.dart           # Todo data model
├── repositories/
│   ├── auth_repository.dart      # Auth data layer
│   └── todo_repository.dart      # Todo data layer
├── services/
│   └── firebase_service.dart     # Firebase configuration
├── views/
│   ├── home_view.dart           # Main todo list screen
│   ├── auth_view.dart           # Authentication screen
│   ├── add_todo_view.dart       # Add new todo screen
│   └── todo_detail_view.dart    # Todo details screen
└── main.dart                    # App entry point
```

## Key Features Implementation

### GetX State Management
- Reactive programming with `Obx()` widgets
- Dependency injection with `Get.put()` and `Get.find()`
- Navigation with `Get.to()` and `Get.back()`
- Snackbars with `Get.snackbar()`

### MVVM Pattern
- **Models**: Pure data classes
- **Views**: UI components that observe ViewModels
- **ViewModels (Controllers)**: Business logic and state management
- **Repositories**: Data access abstraction

### Firebase Integration
- **Firestore**: Real-time database for todos
- **Authentication**: User management
- **Security Rules**: Data protection
- **Real-time Listeners**: Live updates

## Customization

### Themes
The app supports both light and dark themes. Customize colors in `main.dart`:

```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: Colors.deepPurple, // Change primary color
  brightness: Brightness.light,
),
```

### Add New Features
1. Create new model in `models/`
2. Add repository methods in `repositories/`
3. Extend controllers in `controllers/`
4. Create UI in `views/`

## Troubleshooting

### Common Issues

**Firebase not initialized:**
- Ensure `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is in correct location
- Verify Firebase configuration in `firebase_service.dart`

**Authentication errors:**
- Enable Authentication methods in Firebase Console
- Check Firestore security rules

**Build errors:**
- Run `flutter clean && flutter pub get`
- Ensure Flutter SDK version compatibility

## Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/new-feature`)
3. Commit changes (`git commit -am 'Add new feature'`)
4. Push to branch (`git push origin feature/new-feature`)
5. Create Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions or issues:
- Create an issue on GitHub
- Check Flutter and Firebase documentation
- Review GetX documentation

---

**Built with ❤️ using Flutter, GetX, and Firebase**
