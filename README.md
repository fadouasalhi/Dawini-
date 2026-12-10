# Dawini

Dawini is a Flutter medicine-management application with caregiver profiles, dose tracking, health check-ins, adherence history, and a doctor-consultation demo flow. App state is managed with Cubit (`flutter_bloc`); profiles, medicines, dose logs, check-ins, and preferences are stored locally in SQLite.

## Local development

Install the Flutter SDK compatible with the Dart constraint in `pubspec.yaml`, then run:

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

The app loads its sample profiles and history into SQLite on first launch. Changes to profiles, medicines, dose records, check-ins, language, and text size are persisted and should remain after closing and reopening the app.

## Firebase setup (Android)

Firebase is an optional project-specific setup and is not checked into this repository. Until it is configured, local storage and location continue to work; Firebase UI reports that setup is needed.

1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Register an Android app with package name `com.example.dawini` (the current `applicationId` in `android/app/build.gradle.kts`).
3. Download that app's `google-services.json` and place it at `android/app/google-services.json`.
4. In **Authentication → Sign-in method**, enable **Anonymous** sign-in.
5. Create the project's Cloud Firestore database.
6. Install and sign in to the Firebase CLI, select the project, then deploy the checked-in UID-scoped rules:

   ```sh
   firebase login
   firebase use --add
   firebase deploy --only firestore:rules
   ```

   The rules in `firebase/firestore.rules` restrict each user's documents to their Firebase Auth UID. Do not replace these with public read/write rules.
7. Rebuild and install the app. In **Settings → Firebase and push notifications**, tap **Connect Firebase**, then **Request notification permission and get token**. On Android 13 and later, accept the notification permission prompt. Copy the displayed FCM device token if needed.
8. For a push demonstration, open **Firebase Console → Messaging**, create a test notification, use **Send test message**, and paste the device token. Test once with Dawini in the foreground (the app displays a local notification) and once in the background (Android displays the push); tap the notification and check the recorded opened-message status in Settings.
9. To demonstrate the Firestore backend, use **Sync local data to Firestore** and confirm the explicit health-data upload prompt. Verify the signed-in anonymous user's `users/{uid}` subcollections (`profiles`, `medicines`, `dose_logs`, `check_ins`, `settings`) in Firestore. This sync is an explicit local-to-cloud snapshot; it does not merge multiple devices.

The FCM token is registered at `users/{uid}/devices/current`. The anonymous account is local to the app installation; there is no account-recovery or cross-device sign-in flow. The doctor directory, doctor credentials, payment screen, and consultation replies remain demo functionality and are not represented as a production medical backend.

## Android location

Open **Settings → Device location → Get my location**. Allow foreground location access and verify that latitude, longitude, and accuracy are shown. Location is not stored. To verify permission handling, deny the permission, try again, then use the app/device settings button when permission is blocked or location services are off. No background tracking is requested.

## Supabase setup

The app is configured for the Supabase project `https://trhdkyisqjhvmwjgogqd.supabase.co` using the provided publishable key. The publishable key is safe to include in the Flutter client and must not be replaced with a service-role key.

1. Open the Supabase project **Authentication → Providers** and enable **Anonymous sign-ins**.
2. Open **SQL Editor**, create a new query, and execute the complete contents of `supabase/schema.sql`.
3. Confirm **Table Editor** contains `dawini_profiles`, `dawini_medicines`, `dawini_dose_logs`, `dawini_check_ins`, and `dawini_settings`.
4. Confirm **Authentication → Policies** or the Table Editor RLS switch shows Row Level Security enabled for each Dawini table.
5. Run the app and open **Settings → Supabase remote database**.
6. Tap **Test Supabase connection**. The card should show the anonymous Supabase user ID.
7. Tap **Sync to Supabase**, confirm the upload, and verify remote record counts.
8. Open Supabase **Table Editor** and inspect only the row with the displayed `user_id`; no other anonymous session can read or change that row.

The schema grants only the authenticated role CRUD access. Every table has RLS policies requiring `auth.uid()` to equal `user_id`. The app signs in anonymously to Supabase independently of the existing Firebase anonymous authentication. Firebase remains responsible for FCM and its existing Firestore backend.

The SQL script in `supabase/schema.sql` also creates an updated-at trigger. It does not seed data, expose secret keys, or grant anonymous/public table access.

## Android APK

After Firebase setup (or without it for local-only use), generate the release APK with:

```sh
flutter pub get
flutter test
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. The existing Android release build uses the debug signing configuration, which is suitable for a classroom install/demo but not store distribution. Configure a private release keystore before publishing; never commit signing passwords or private keys.

## Supabase connectivity verification

The remote repository provides real create, read, update, and delete operations for profiles, medicines, dose logs, and check-ins. The sync button performs snapshot create/update/delete operations, then reads the resulting rows back for counts.

The dashboard verification should use two separate anonymous app sessions if testing RLS isolation. Each session may sign in to a different Supabase anonymous user and must see only its own rows.

## Requirement verification

- **Cubit:** run `flutter test`; the Cubit test checks state emission, hydration, and persistence calls.
- **Local database:** add a medicine, mark a dose, and save a check-in; close and relaunch and verify the information remains.
- **Location:** retrieve the current position and demonstrate both permission and device-service handling.
- **Backend:** enable Anonymous Authentication, deploy Firestore rules, explicitly sync, and confirm UID-scoped records in Firestore.
- **FCM:** request permission, copy the token, send a Firebase Console test notification in foreground and background, then tap it.
- **APK:** install the generated release APK on a physical Android device or emulator with Google Play services for FCM testing.

## Suggested demonstration recording

Record one continuous walkthrough (about 4–6 minutes): show the home screen and existing features; add a medicine, mark a dose, and create a check-in; restart the app to prove SQLite persistence; retrieve location and show a permission-denied/recovery flow; show the FCM permission and token, send a Console test notification in foreground and background, then open it; explicitly sync and show the matching UID-scoped Firestore records; finish by showing the release APK installed on Android. Do not expose real personal health details or credentials in the recording.
