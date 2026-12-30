# Flutter mobile CI/CD

[![ci](https://github.com/iabhinavrajput/flutter-mobile-cicd/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/iabhinavrajput/flutter-mobile-cicd/actions/workflows/ci.yml)

A pipeline that takes a Flutter app from a change to the phones of its testers: checked, tested, signed and sent, without a step by hand. The app is a todo list with Firebase.

```mermaid
flowchart LR
  C[Change] --> F[Format, analyze] --> T[Tests] --> B[Build APK] --> V[Check version and signature]
  V -->|pull request| D[Download from the run]
  V -->|main| A[Testers get it through Firebase]
```

## How it works

| Step | What happens |
|---|---|
| **Check** | Format, analyzer (a hint is enough to fail) and tests, on every pull request |
| **Build** | A release APK. The build number comes from the run and always grows, as Android accepts no update without a higher one |
| **Sign** | Only builds of `main` get the release key. A pull request never sees it, and gets Android's debug key. The key is applied with `apksigner` after the build |
| **Verify** | The finished app is opened, and its version and signer are read from it, instead of trusting the settings |
| **Send** | The app is uploaded to Firebase App Distribution and given to the group `testers` |

Build, sign, verify and send are done by [flutter-android-release](https://github.com/iabhinavrajput/flutter-android-release), the same steps made into reusable GitHub Actions. This repository is their first user.

**No Google key is stored.** GitHub proves which repository and branch a run belongs to, and Google gives it a pass for ten minutes. The pass is only for `main` of this repository and only for App Distribution. Sending is a job of its own, so the packages used in the build never get near it.

**The same versions everywhere:** Flutter is fixed in the workflow, packages by `pubspec.lock`, actions by their commit.

## Results

| | |
|---|---|
| Analyzer findings | 85 before, 0 now |
| Tests | 13; before there was one, which did not compile |
| A pull request, from start to finished app | 8 min the first time, 5.5 min with caches |
| From the merge to the testers | under 7 min |

The tests need no network and no account. Stand-ins play Firebase, so "offline", "wrong password" and "permission denied" are tried every time. One test makes sure that sign-up never saves the password.

## Try it

You need Flutter 3.41.6 and an Android phone or emulator.

```bash
git clone https://github.com/iabhinavrajput/flutter-mobile-cicd.git
cd flutter-mobile-cicd
flutter pub get
flutter analyze && flutter test
flutter run
```

To use your own Firebase project, run `flutterfire configure`, and turn on login with email and password, the Realtime Database and Storage. Every user should reach only their own data. These rules for the Realtime Database do that:

```json
{
  "rules": {
    "users": {
      "$uid": {
        ".read": "auth != null && auth.uid === $uid",
        ".write": "auth != null && auth.uid === $uid"
      }
    }
  }
}
```

## Set up the pipeline in your own copy

1. `scripts/make-signing-key.sh` makes the signing key and helps to put it into GitHub. Keep a copy of the key: without it there are no more updates for installed apps.
2. In Firebase, open App Distribution and make a group called `testers`.
3. `scripts/setup-distribution.sh`, run in Google Cloud Shell, lets GitHub send apps without a key.

The scripts and the workflow name this repository and its Firebase project. Put in your own first.

## The app

Sign up, log in and reset the password; add tasks, tick them off and delete them, live on every device; profile with a photo; light and dark theme; a page for "no internet". Built with GetX, Firebase Authentication, Realtime Database and Storage. The pipeline builds it for Android.

```
lib/src/
├── bindings/      what each page needs
├── controllers/   the logic; login, sign-up and tasks can be tested without Firebase
├── views/         the pages
├── services/      the saved theme
└── routes/        the addresses of the pages
```
