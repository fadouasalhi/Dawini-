// Who is using the app: a patient (default) or a signed-in doctor.

import 'package:equatable/equatable.dart';

enum AppUserRole { patient, doctor }

class AuthState extends Equatable {
  final AppUserRole role;
  // Only the id is kept here, the doctor itself lives in DoctorsCubit
  // so profile edits are stored in one place.
  final String? doctorId;
  final String? errorKey; // last sign-in error, shown under the form

  const AuthState({
    this.role = AppUserRole.patient,
    this.doctorId,
    this.errorKey,
  });

  bool get isDoctor => role == AppUserRole.doctor && doctorId != null;

  @override
  List<Object?> get props => [role, doctorId, errorKey];
}
