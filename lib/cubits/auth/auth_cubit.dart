// Patient session in the background, doctor sign-up, sign-in and sign-out.
// The doctor screens react with a BlocListener (navigation, errors).

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(const AuthState());

  // Not awaited in main(): the app opens even without internet.
  Future<void> connect() async {
    emit(AuthState(attempt: state.attempt));
    try {
      final userId = await _repository.ensurePatientSession();
      emit(AuthState(status: AuthStatus.ready, userId: userId));
    } catch (_) {
      emit(AuthState(status: AuthStatus.offline, attempt: state.attempt));
    }
  }

  // Called when a doctor screen opens, to try again after being offline.
  Future<void> connectIfNeeded() async {
    if (state.status == AuthStatus.offline) await connect();
  }

  Future<void> loginDoctor(String email, String password) =>
      _run(() => _repository.signInDoctor(email, password));

  Future<void> registerDoctor({
    required String license,
    required String code,
    required String email,
    required String password,
  }) => _run(
    () => _repository.registerDoctor(
      license: license,
      code: code,
      email: email,
      password: password,
    ),
  );

  Future<void> logoutDoctor() async {
    try {
      final userId = await _repository.signOutDoctor();
      emit(AuthState(status: AuthStatus.ready, userId: userId));
    } catch (_) {
      emit(const AuthState(status: AuthStatus.offline));
    }
  }

  Future<void> _run(Future<DoctorAuthResult> Function() action) async {
    if (state.busy) return;
    emit(_copy(busy: true));
    final result = await action();
    // The Supabase user may have changed (doctor signed in, or back to a new
    // patient session after a refused sign-in). DoctorsCubit reloads for it.
    final userId = _repository.currentUserId;
    final doctor = result.doctor;
    if (doctor == null) {
      emit(
        _copy(
          // No session at all (internet lost half-way): reconnect later.
          status: userId == null ? AuthStatus.offline : null,
          userId: userId,
          errorKey: result.errorKey,
          attempt: state.attempt + 1,
        ),
      );
      return;
    }
    emit(
      AuthState(
        status: AuthStatus.ready,
        userId: userId,
        role: AppUserRole.doctor,
        doctorId: doctor.id,
        attempt: state.attempt + 1,
      ),
    );
  }

  AuthState _copy({
    AuthStatus? status,
    bool busy = false,
    String? errorKey,
    int? attempt,
    String? userId,
  }) => AuthState(
    status: status ?? state.status,
    userId: userId ?? state.userId,
    role: state.role,
    doctorId: state.doctorId,
    busy: busy,
    errorKey: errorKey,
    attempt: attempt ?? state.attempt,
  );
}
