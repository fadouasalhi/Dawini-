// Who is using the app: a patient (default, anonymous account) or a doctor.

import 'package:equatable/equatable.dart';

enum AppUserRole { patient, doctor }

// connecting: first contact with Supabase, offline: no internet (medicines
// still work, only the doctor features wait).
enum AuthStatus { connecting, ready, offline }

class AuthState extends Equatable {
  final AuthStatus status;
  final String? userId;
  final AppUserRole role;
  // Only the id is kept here, the doctor itself lives in DoctorsCubit.
  final String? doctorId;
  final bool busy; // a sign-in or sign-up is running
  final String? errorKey; // shown under the form
  // Goes up on every sign-in/sign-up try, so the screen reacts even when
  // the same error comes twice.
  final int attempt;

  const AuthState({
    this.status = AuthStatus.connecting,
    this.userId,
    this.role = AppUserRole.patient,
    this.doctorId,
    this.busy = false,
    this.errorKey,
    this.attempt = 0,
  });

  bool get isDoctor => role == AppUserRole.doctor && doctorId != null;

  @override
  List<Object?> get props => [
    status,
    userId,
    role,
    doctorId,
    busy,
    errorKey,
    attempt,
  ];
}
