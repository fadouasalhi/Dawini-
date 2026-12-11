// Teleconsultation with Supabase: doctors list, start after the simulated
// payment, real-time chat, close, and the doctor editing their own profile.
// It follows AuthCubit: when the signed-in user changes (patient <-> doctor)
// the live lists are opened again for that user.

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/chat_message.dart';
import '../../models/consultation.dart';
import '../../models/profile.dart';
import '../../repositories/doctor_repository.dart';
import '../auth/auth_cubit.dart';
import 'doctors_state.dart';

class DoctorsCubit extends Cubit<DoctorsState> {
  final DoctorRepository _repository;
  late final StreamSubscription _authSub;
  StreamSubscription? _consultationsSub;
  StreamSubscription? _messagesSub;

  String? _userId;
  // Latest rows from the two live streams, merged in _publish().
  List<Consultation> _rows = [];
  List<ChatMessage> _messages = [];

  DoctorsCubit(this._repository, AuthCubit auth) : super(const DoctorsState()) {
    _authSub = auth.stream.listen((s) => _onUser(s.userId));
    _onUser(auth.state.userId);
  }

  void _onUser(String? userId) {
    if (userId == null || userId == _userId) return;
    _userId = userId;
    _start();
  }

  Future<void> _start() async {
    await _consultationsSub?.cancel();
    await _messagesSub?.cancel();
    _rows = [];
    _messages = [];
    if (isClosed) return;
    emit(state.copyWith(consultations: const []));

    await refreshDoctors();
    if (isClosed) return;
    _consultationsSub = _repository.watchConsultations().listen((rows) {
      _rows = rows;
      _publish(online: true);
    }, onError: (_) => _fail('tele_err_offline'));
    _messagesSub = _repository.watchMessages().listen((messages) {
      _messages = messages;
      _publish(online: true);
    }, onError: (_) => _fail('tele_err_offline'));
  }

  // Doctors screen opened: load the list again (and reopen the live lists
  // if they failed while offline).
  Future<void> refreshDoctors() async {
    try {
      final doctors = await _repository.fetchDoctors();
      if (isClosed) return;
      emit(state.copyWith(doctors: doctors, offline: false));
    } catch (_) {
      _fail('tele_err_offline');
    }
  }

  Future<void> retry() async {
    if (_userId != null) await _start();
  }

  // Called after the simulated payment. Returns null if it could not be saved.
  Future<Consultation?> startConsultation(
    String doctorId,
    Profile patient,
  ) async {
    final doctor = state.doctorById(doctorId);
    if (doctor == null) return null;
    try {
      final c = await _repository.createConsultation(doctor, patient);
      // Add it now so the chat can open before the live list catches up.
      if (!_rows.any((r) => r.id == c.id)) _rows = [..._rows, c];
      _publish(online: true);
      return c;
    } catch (_) {
      _fail('tele_err_offline');
      return null;
    }
  }

  // Returns false if the message could not be sent (offline, closed).
  Future<bool> sendMessage(
    String consultationId,
    String text,
    SenderRole senderRole,
  ) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    final current = state.consultationById(consultationId);
    if (current == null || current.status == ConsultationStatus.closed) {
      return false;
    }
    try {
      final m = await _repository.sendMessage(
        consultationId,
        senderRole,
        trimmed,
      );
      if (!_messages.any((x) => x.id == m.id)) _messages = [..._messages, m];
      _publish(online: true);
      return true;
    } catch (_) {
      _fail('tele_err_send');
      return false;
    }
  }

  Future<void> closeConsultation(String consultationId) async {
    try {
      await _repository.closeConsultation(consultationId);
      _rows = [
        for (final c in _rows)
          c.id == consultationId
              ? c.copyWith(status: ConsultationStatus.closed)
              : c,
      ];
      _publish(online: true);
    } catch (_) {
      _fail('tele_err_offline');
    }
  }

  Future<void> updateDoctorProfile(
    String doctorId, {
    String? specialty,
    String? bio,
    double? consultationPrice,
    List<String>? languages,
    bool? isAvailable,
  }) async {
    final doc = state.doctorById(doctorId);
    if (doc == null) return;
    final updated = doc.copyWith(
      specialty: specialty,
      bio: bio,
      consultationPrice: consultationPrice,
      languages: languages,
      isAvailable: isAvailable,
    );
    final before = state.doctors;
    emit(
      state.copyWith(
        doctors: [for (final d in before) d.id == doctorId ? updated : d],
      ),
    );
    try {
      await _repository.updateDoctor(updated);
    } catch (_) {
      // Not saved: put the old values back.
      emit(state.copyWith(doctors: before));
      _fail('tele_err_offline');
    }
  }

  // Each consultation gets its messages, newest consultation first.
  void _publish({required bool online}) {
    if (isClosed) return;
    final byConsultation = <String, List<ChatMessage>>{};
    for (final m in _messages) {
      byConsultation.putIfAbsent(m.consultationId, () => []).add(m);
    }
    final list = [
      for (final c in _rows)
        c.copyWith(
          messages: (byConsultation[c.id] ?? [])
            ..sort((a, b) => a.timestamp.compareTo(b.timestamp)),
        ),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(state.copyWith(consultations: list, offline: !online));
  }

  void _fail(String key) {
    if (isClosed) return;
    emit(
      state.copyWith(
        offline: true,
        errorKey: key,
        errorCount: state.errorCount + 1,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _authSub.cancel();
    await _consultationsSub?.cancel();
    await _messagesSub?.cancel();
    return super.close();
  }
}
