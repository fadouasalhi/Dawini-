// Doctor sign-in and sign-out. The login screen reacts with a BlocListener.

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(const AuthState());

  Future<void> loginDoctor(String licenseNumber, String code) async {
    // Clear an old error first, so the same error twice still reaches the screen.
    if (state.errorKey != null) emit(const AuthState());
    final result = await _repository.signInDoctor(licenseNumber, code);
    final doctor = result.doctor;
    if (doctor == null) {
      emit(AuthState(errorKey: result.errorKey));
      return;
    }
    emit(AuthState(role: AppUserRole.doctor, doctorId: doctor.id));
  }

  void logoutDoctor() => emit(const AuthState());
}
