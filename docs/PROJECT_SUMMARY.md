# Dawini: project summary, testing and demo plan

Dawini is a medicine reminder app for families (English and Arabic), with a
paid doctor teleconsultation. This file explains what was built for the final
version, what is still left to test, and what to show in the demo videos.

## 1. Course requirements and where they are

| Requirement | How Dawini does it | Main files |
|---|---|---|
| Cubit | One Cubit per feature: settings, profiles, medicines, check-ins, doctors, auth, medicine search | `lib/cubits/` |
| Local database | sqflite: profiles, medicines, dose logs, check-ins. Settings in shared_preferences | `lib/database/app_database.dart`, `lib/repositories/` |
| Localisation | English and Arabic (right to left), 3 text sizes | `lib/l10n/strings.dart` |
| Backend (partial) | Supabase: doctor accounts, doctors list, consultations, live chat, device tokens | `supabase/schema.sql`, `lib/repositories/doctor_repository.dart`, `auth_repository.dart` |
| External service | openFDA: medicine name and strength suggestions in "Add medicine" | `lib/repositories/drug_info_repository.dart`, `lib/cubits/drug_search/` |
| FCM | Firebase Cloud Messaging: topic push from the console, and a push for each new chat message | `lib/services/push_notifications.dart`, `supabase/functions/push-new-message/` |

Firebase is used only for FCM (no Firebase Auth, no Firestore). Medicine and
health records stay on the phone. Only consultation messages are stored
online, after the patient agrees.

## 2. What was done, branch by branch

All branches build on the previous one. Merge them into `main` in this order.

### `feature/cubit`: state management
- Replaced `provider` and the big `AppState` class with Cubits (flutter_bloc + equatable).
- Each Cubit has an immutable state; screens use BlocBuilder, BlocSelector and BlocListener.
- Data access goes through repositories, so the Cubits do not know where data is stored.
- `pubspec.lock` is now tracked so everyone builds with the same package versions.

### `feature/local-db`: local database
- sqflite database with 4 tables: `profiles`, `medicines`, `dose_logs`, `check_ins`.
- Demo data is added on first launch only. Settings has a "Reset demo data" button.
- Medicine photos are saved as files, not inside the database.
- Each new day, today's doses are created and unanswered past doses become "missed".
- Works on Windows too (sqflite_common_ffi), which makes testing easier.

### `feature/supabase`: backend
- 5 tables: `doctors`, `doctor_license_codes`, `consultations`, `messages`, `device_tokens`.
- Row Level Security on every table: a patient only sees their own consultations, a doctor only theirs, and nobody can read the license codes.
- Patients sign in anonymously (no password). Doctors create an account once with their license number and a verification code, then sign in with email and password.
- Live chat with Supabase Realtime. Offline errors are shown as a message with a Retry button.

### `feature/final`: external service, notifications, FCM
- openFDA suggestions while typing a medicine name (waits for typing to stop, works without internet too).
- Real phone reminders at each dose time for the next 7 days, with Taken and Skip buttons.
- Dose status chips are now translated to Arabic.
- Privacy texts updated (records on the phone, only consultation messages online).
- FCM: Firebase starts on the phone, subscribes to topic `dawini` and saves the token in Supabase.
- Supabase Edge Function `push-new-message` sends a push to the other person when a chat message is saved.

Tests: 25 unit and widget tests (`flutter test`), `flutter analyze` is clean.

## 3. Setup for a new computer

These files are secret and are NOT in GitHub. Ask the team for them.

| File | Where it goes |
|---|---|
| `supabase_config.dart` (project URL and publishable key) | `lib/config/` (copy the format from `supabase_config.example.dart`) |
| `google-services.json` | `android/app/` |

Then run `flutter pub get`.

Never put the Firebase admin key (`...firebase-adminsdk...json`) or the
Supabase `service_role` key in the project. The admin key only goes in
Supabase > Edge Functions > Secrets.

## 4. One-time setup in the Supabase dashboard

- [x] Run `supabase/schema.sql` in SQL Editor (done, the 5 demo doctors are there).
- [x] Anonymous sign-ins are on.
- [ ] Authentication > Sign In / Providers > Email: turn **Confirm email** OFF.
- [ ] Edge Functions > Secrets: add `FIREBASE_SERVICE_ACCOUNT` with the whole admin key JSON.
- [ ] Edge Functions > Deploy a new function > Via Editor: name `push-new-message`, paste `supabase/functions/push-new-message/index.ts`, Deploy.
- [ ] Database > Webhooks > Create: table `messages`, event Insert, type Supabase Edge Functions, function `push-new-message`, turn on "Add auth header with service key".

## 5. What is left to test

### On Windows (`flutter run -d windows`)
- [ ] Add Medicine: type `metf`, a suggestion fills the name and the dose.
- [ ] Wi-Fi off: the "no internet" hint shows, the name can still be typed.
- [ ] Arabic: status chips on Home are in Arabic, privacy texts are updated.
- [ ] Doctors list (Assistant tab): the 5 doctors load.
- [ ] Create doctor account: `DZ-DOC-1001`, code `123456`, any email, password of 6+ characters.
- [ ] Wrong code says invalid, `DZ-DOC-1004` says pending, `DZ-DOC-1001` a second time says taken.
- [ ] Chat: patient pays (simulated) and writes, the doctor replies, the patient sees the reply.
- [ ] Supabase > Edge Functions > push-new-message > Logs shows one call per message ("no device" is normal on Windows).
- [ ] Old features: add, edit, delete medicine, take and skip a dose, check-in, restart the app and data is still there.

### On an Android phone (install `app-release.apk`)
- [ ] Allow notifications when asked.
- [ ] Add a medicine due in 2 minutes, close the app: the reminder arrives. Press Taken, then check the dose is Taken and pills left went down.
- [ ] Skip button and tapping the reminder (opens the reminder screen).
- [ ] Firebase console > Messaging > New campaign > Notification > target topic `dawini` > Send: the push arrives.
- [ ] Chat push: phone is the patient, Windows is the doctor. The doctor replies and the phone gets a push, even with the app closed.

Build the APK with `flutter build apk --release`. The file is in
`build/app/outputs/flutter-apk/app-release.apk`.

## 6. Demo videos: what to show

Keep each video short and show one requirement at a time.

1. **Cubit**: change the language and text size and show that every screen updates at once. Switch the care profile and show the medicines list follows it. Briefly show `lib/cubits/` in the code.
2. **Local database**: add a medicine with a photo, take a dose, do a check-in. Close the app completely, reopen it, everything is still there. Turn on airplane mode to show it works offline.
3. **Localisation**: switch to Arabic, show the right-to-left layout, the Arabic status chips and the dates. Show the 3 text sizes.
4. **Backend (Supabase)**: create a doctor account with the license, log in, then show the patient paying (simulated) and the live chat between patient and doctor. Show the rows appearing in the Supabase Table Editor. Mention that health records are not sent.
5. **External service (openFDA)**: type a medicine name and pick a suggestion that fills the name and dose. Show the offline hint.
6. **FCM**: send a push from the Firebase console to topic `dawini`, then show a chat reply arriving as a push on the phone. Also show a dose reminder with Taken and Skip.

## 7. Known limits

- Payment is simulated, no real card data is asked for or stored.
- openFDA is a US database, so Algerian brand names may not appear (the name can always be typed by hand).
- Push notifications and reminders only work on Android, not on Windows.
- The doctor verification codes are demo codes (`123456`). In real life a medical council would check the license.
