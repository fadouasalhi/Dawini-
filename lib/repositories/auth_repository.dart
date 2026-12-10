// Doctor sign-in with the demo credentials (license number + code).
// Patients do not sign in for now.

import '../data/dummy_data.dart';
import '../models/doctor.dart';
import 'doctor_repository.dart';

class AuthRepository {
  final DoctorRepository _doctors;

  AuthRepository(this._doctors);

  // Returns the doctor, or an error key from strings.dart.
  Future<({Doctor? doctor, String? errorKey})> signInDoctor(
    String licenseNumber,
    String code,
  ) async {
    final license = licenseNumber.trim().toUpperCase();
    final expectedCode = seedDoctorCredentials[license];
    if (expectedCode == null || expectedCode != code.trim()) {
      return (doctor: null, errorKey: 'doc_err_invalid');
    }
    final doctors = await _doctors.fetchDoctors();
    final doc = doctors
        .where((d) => d.licenseNumber.toUpperCase() == license)
        .firstOrNull;
    if (doc == null) return (doctor: null, errorKey: 'doc_err_invalid');
    if (!doc.isVerified) return (doctor: null, errorKey: 'doc_err_pending');
    return (doctor: doc, errorKey: null);
  }
}
