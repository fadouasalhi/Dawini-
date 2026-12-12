// Checks the doctor flow on the in-memory backend: account creation with the
// license, sign-in, consultation, chat, close and profile edits.

import 'package:flutter_test/flutter_test.dart';
import 'package:dawini/cubits/auth/auth_cubit.dart';
import 'package:dawini/cubits/auth/auth_state.dart';
import 'package:dawini/cubits/doctors/doctors_cubit.dart';
import 'package:dawini/data/dummy_data.dart';
import 'package:dawini/models/chat_message.dart';
import 'package:dawini/models/consultation.dart';
import 'package:dawini/repositories/auth_repository.dart';
import 'package:dawini/repositories/doctor_repository.dart';

// Lets the stream listeners run.
Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late AuthCubit auth;
  late DoctorsCubit doctors;

  setUp(() async {
    auth = AuthCubit(MemoryAuthRepository());
    doctors = DoctorsCubit(MemoryDoctorRepository(), auth);
    await auth.connect();
    await settle();
  });

  tearDown(() async {
    await doctors.close();
    await auth.close();
  });

  test('a doctor creates the account once, then signs in by email', () async {
    await auth.registerDoctor(
      license: 'DZ-DOC-1001',
      code: '000000',
      email: 'amira@test.dz',
      password: 'secret1',
    );
    expect(auth.state.errorKey, 'doc_err_invalid');

    await auth.registerDoctor(
      license: 'dz-doc-1001',
      code: '123456',
      email: 'amira@test.dz',
      password: 'secret1',
    );
    expect(auth.state.isDoctor, true);

    // the same license cannot be claimed twice
    await auth.logoutDoctor();
    await auth.registerDoctor(
      license: 'DZ-DOC-1001',
      code: '123456',
      email: 'other@test.dz',
      password: 'secret1',
    );
    expect(auth.state.errorKey, 'doc_err_license_taken');

    await auth.loginDoctor('amira@test.dz', 'wrong!!');
    expect(auth.state.errorKey, 'doc_err_login');
    await auth.loginDoctor('amira@test.dz', 'secret1');
    expect(auth.state.isDoctor, true);

    await auth.logoutDoctor();
    expect(auth.state.role, AppUserRole.patient);
  });

  test('an unverified doctor gets "verification pending"', () async {
    // DZ-DOC-1004 is not verified in the demo data
    await auth.registerDoctor(
      license: 'DZ-DOC-1004',
      code: '123456',
      email: 'youssef@test.dz',
      password: 'secret1',
    );
    expect(auth.state.errorKey, 'doc_reg_pending');
    await auth.loginDoctor('youssef@test.dz', 'secret1');
    expect(auth.state.errorKey, 'doc_err_pending');
    expect(auth.state.isDoctor, false);
  });

  test('consultation: no fake messages, chat works, close stops it', () async {
    final doctor = doctors.state.doctorById('d2')!;
    final patient = seedProfiles[1];

    final c = (await doctors.startConsultation(doctor.id, patient))!;
    await settle();
    expect(doctors.state.consultationById(c.id)!.messages, isEmpty);
    expect(doctors.state.consultationById(c.id)!.patientName, patient.name);

    expect(await doctors.sendMessage(c.id, 'Hello', SenderRole.patient), true);
    await settle();
    expect(doctors.state.consultationById(c.id)!.messages.length, 1);

    // no automatic doctor reply anymore
    await Future<void>.delayed(const Duration(milliseconds: 2300));
    expect(doctors.state.consultationById(c.id)!.messages.length, 1);

    await doctors.closeConsultation(c.id);
    await settle();
    expect(
      doctors.state.consultationById(c.id)!.status,
      ConsultationStatus.closed,
    );
    expect(
      await doctors.sendMessage(c.id, 'Ignored', SenderRole.patient),
      false,
    );
  });

  test('an open chat is continued, not paid for twice', () async {
    final patient = seedProfiles[1];
    final first = (await doctors.startConsultation('d2', patient))!;
    await settle();
    final again = (await doctors.startConsultation('d2', patient))!;
    expect(again.id, first.id);

    // someone else in the family gets their own chat
    final other = (await doctors.startConsultation('d2', seedProfiles[0]))!;
    expect(other.id, isNot(first.id));
    await settle();

    // once it has ended, a new one can start
    await doctors.closeConsultation(first.id);
    await settle();
    final fresh = (await doctors.startConsultation('d2', patient))!;
    expect(fresh.id, isNot(first.id));
  });

  test('no consultation with a doctor who cannot answer', () async {
    // d4 (DZ-DOC-1004) is not verified in the demo data
    expect(doctors.state.doctorById('d4')!.canConsult, false);
    expect(await doctors.startConsultation('d4', seedProfiles[1]), null);
  });

  test('updating availability changes the doctor in the list', () async {
    final doctor = doctors.state.doctors.first;
    await doctors.updateDoctorProfile(
      doctor.id,
      isAvailable: !doctor.isAvailable,
    );
    expect(
      doctors.state.doctorById(doctor.id)!.isAvailable,
      !doctor.isAvailable,
    );
  });
}
