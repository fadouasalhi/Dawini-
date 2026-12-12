// Who is signed in to the backend.
// Patients never type anything: they get an anonymous Supabase account in the
// background. Doctors create an account once (license + verification code +
// email + password) and then sign in with email and password.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/dummy_data.dart';
import '../models/doctor.dart';

// doctor is set on success, otherwise errorKey (a key from strings.dart).
typedef DoctorAuthResult = ({Doctor? doctor, String? errorKey});

abstract class AuthRepository {
  // The Supabase user right now (it changes when a doctor signs in or out).
  String? get currentUserId;

  // Makes sure there is a patient (anonymous) session. Returns the user id.
  // Throws when the server cannot be reached.
  Future<String> ensurePatientSession();

  Future<DoctorAuthResult> signInDoctor(String email, String password);

  Future<DoctorAuthResult> registerDoctor({
    required String license,
    required String code,
    required String email,
    required String password,
  });

  // Back to a patient session. Returns the new user id.
  Future<String> signOutDoctor();
}

// Checks done before calling the server, shared by both versions.
String? validateDoctorForm(String email, String password) {
  if (email.trim().isEmpty || password.isEmpty) return 'doc_err_fields';
  if (password.length < 6) return 'doc_err_password_short';
  return null;
}

class SupabaseAuthRepository implements AuthRepository {
  GoTrueClient get _auth => Supabase.instance.client.auth;
  SupabaseClient get _db => Supabase.instance.client;

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  Future<String> ensurePatientSession() async {
    final user = _auth.currentUser;
    if (user != null && user.isAnonymous) return user.id;
    // The app always opens on the patient side, so an old doctor session
    // is closed and the doctor signs in again from the doctor screen.
    return _backToPatient();
  }

  // A patient has no password, so their session is the only way back to their
  // chats. Keep it while a doctor uses the same phone.
  static const _patientTokenKey = 'patient_refresh_token';

  Future<void> _rememberPatient() async {
    final session = _auth.currentSession;
    final token = session?.refreshToken;
    if (session == null || !session.user.isAnonymous || token == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_patientTokenKey, token);
  }

  @override
  Future<DoctorAuthResult> signInDoctor(String email, String password) async {
    final formError = validateDoctorForm(email, password);
    if (formError != null) return (doctor: null, errorKey: formError);
    try {
      await _rememberPatient();
      await _auth.signInWithPassword(email: email.trim(), password: password);
    } on AuthException catch (e) {
      return (doctor: null, errorKey: _authErrorKey(e, 'doc_err_login'));
    } catch (_) {
      return (doctor: null, errorKey: 'tele_err_offline');
    }
    return _doctorForCurrentUser();
  }

  @override
  Future<DoctorAuthResult> registerDoctor({
    required String license,
    required String code,
    required String email,
    required String password,
  }) async {
    if (license.trim().isEmpty || code.trim().isEmpty) {
      return (doctor: null, errorKey: 'doc_err_fields');
    }
    final formError = validateDoctorForm(email, password);
    if (formError != null) return (doctor: null, errorKey: formError);

    try {
      // 1. Check the license before creating any account.
      final check = await _db.rpc(
        'check_doctor_license',
        params: {'p_license': license, 'p_code': code},
      );
      final licenseError = _licenseErrorKey(check as String?);
      if (licenseError != null) return (doctor: null, errorKey: licenseError);

      // 2. Create the email/password account ("Confirm email" is off).
      await _rememberPatient();
      final res = await _auth.signUp(email: email.trim(), password: password);
      if (res.session == null) {
        await _backToPatient();
        return (doctor: null, errorKey: 'doc_err_confirm_email');
      }

      // 3. Link the new account to the doctor row.
      final claim = await _db.rpc(
        'claim_doctor_license',
        params: {'p_license': license, 'p_code': code},
      );
      final claimError = _licenseErrorKey(claim as String?);
      if (claimError != null) {
        await _backToPatient();
        return (doctor: null, errorKey: claimError);
      }
    } on AuthException catch (e) {
      await _tryBackToPatient();
      return (doctor: null, errorKey: _authErrorKey(e, 'error_generic'));
    } catch (_) {
      await _tryBackToPatient();
      return (doctor: null, errorKey: 'tele_err_offline');
    }
    return _doctorForCurrentUser(pendingKey: 'doc_reg_pending');
  }

  @override
  Future<String> signOutDoctor() => _backToPatient();

  // After sign-in: is this account a doctor, and is it verified yet?
  Future<DoctorAuthResult> _doctorForCurrentUser({
    String pendingKey = 'doc_err_pending',
  }) async {
    try {
      final uid = _auth.currentUser!.id;
      final row = await _db
          .from('doctors')
          .select()
          .eq('user_id', uid)
          .maybeSingle();
      if (row == null) {
        await _backToPatient();
        return (doctor: null, errorKey: 'doc_err_not_doctor');
      }
      final doctor = Doctor.fromMap(row);
      if (!doctor.isVerified) {
        await _backToPatient();
        return (doctor: null, errorKey: pendingKey);
      }
      return (doctor: doctor, errorKey: null);
    } catch (_) {
      await _tryBackToPatient();
      return (doctor: null, errorKey: 'tele_err_offline');
    }
  }

  // Leaves the doctor account and reopens the patient session of this phone.
  // A new patient is only created when there is no old one to go back to.
  Future<String> _backToPatient() async {
    final user = _auth.currentUser;
    if (user != null && user.isAnonymous) return user.id;
    if (user != null) {
      try {
        await _auth.signOut();
      } catch (_) {
        // No internet: the doctor is already signed out on this phone.
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_patientTokenKey);
    if (token != null) {
      try {
        final res = await _auth.setSession(token);
        await prefs.remove(_patientTokenKey);
        return res.user!.id;
      } on AuthException catch (e) {
        // Only give up on the old session when the server refuses it. Without
        // internet we keep it and try again later.
        const refused = {'400', '401', '403', '404'};
        if (!refused.contains(e.statusCode)) rethrow;
        debugPrint('Old patient session refused: ${e.code} ${e.message}');
        await prefs.remove(_patientTokenKey);
      }
    }
    final res = await _auth.signInAnonymously();
    return res.user!.id;
  }

  // After a failed doctor sign-in: never stay half signed in as the doctor.
  Future<void> _tryBackToPatient() async {
    try {
      await _backToPatient();
    } catch (_) {
      // Offline: AuthCubit tries again when a doctor screen opens.
    }
  }

  static String? _licenseErrorKey(String? result) => switch (result) {
    'ok' => null,
    'taken' => 'doc_err_license_taken',
    _ => 'doc_err_invalid',
  };

  static String _authErrorKey(AuthException e, String fallback) {
    // The real reason, for us in the terminal (the user gets a short text).
    debugPrint('Supabase auth error: ${e.code} ${e.message}');
    if (e is AuthRetryableFetchException) return 'tele_err_offline';
    return switch (e.code) {
      // Email sign-in switched off in Supabase > Authentication.
      'email_provider_disabled' || 'signup_disabled' => 'doc_err_signup_off',
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => 'doc_err_too_many',
      'invalid_credentials' => 'doc_err_login',
      'user_already_exists' || 'email_exists' => 'doc_err_email_used',
      'weak_password' => 'doc_err_password_short',
      'email_not_confirmed' => 'doc_err_confirm_email',
      _ => fallback,
    };
  }
}

// Same rules without a server, used by the unit tests. The verification codes
// are the demo ones from dummy_data.dart.
class MemoryAuthRepository implements AuthRepository {
  final List<Doctor> _doctors;
  final Map<String, ({String password, String doctorId})> _accounts = {};
  int _nextUser = 1;
  String? _currentUser;

  @override
  String? get currentUserId => _currentUser;

  MemoryAuthRepository([List<Doctor>? doctors])
    : _doctors = doctors ?? List.of(seedDoctors);

  String _newUser() => _currentUser = 'patient_${_nextUser++}';

  @override
  Future<String> ensurePatientSession() async => _newUser();

  @override
  Future<DoctorAuthResult> signInDoctor(String email, String password) async {
    final formError = validateDoctorForm(email, password);
    if (formError != null) return (doctor: null, errorKey: formError);
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      return (doctor: null, errorKey: 'doc_err_login');
    }
    final doctor = _doctors.firstWhere((d) => d.id == account.doctorId);
    if (!doctor.isVerified) return (doctor: null, errorKey: 'doc_err_pending');
    _currentUser = 'doctor_${doctor.id}';
    return (doctor: doctor, errorKey: null);
  }

  @override
  Future<DoctorAuthResult> registerDoctor({
    required String license,
    required String code,
    required String email,
    required String password,
  }) async {
    if (license.trim().isEmpty || code.trim().isEmpty) {
      return (doctor: null, errorKey: 'doc_err_fields');
    }
    final formError = validateDoctorForm(email, password);
    if (formError != null) return (doctor: null, errorKey: formError);

    final lic = license.trim().toUpperCase();
    final doctor = _doctors.where((d) => d.licenseNumber == lic).firstOrNull;
    if (doctor == null || seedDoctorCredentials[lic] != code.trim()) {
      return (doctor: null, errorKey: 'doc_err_invalid');
    }
    if (_accounts.values.any((a) => a.doctorId == doctor.id)) {
      return (doctor: null, errorKey: 'doc_err_license_taken');
    }
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      return (doctor: null, errorKey: 'doc_err_email_used');
    }
    _accounts[key] = (password: password, doctorId: doctor.id);
    if (!doctor.isVerified) return (doctor: null, errorKey: 'doc_reg_pending');
    _currentUser = 'doctor_${doctor.id}';
    return (doctor: doctor, errorKey: null);
  }

  @override
  Future<String> signOutDoctor() async => _newUser();
}
