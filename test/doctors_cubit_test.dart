// Checks the simulated doctor flow: login, consultation, chat, close.

import 'package:flutter_test/flutter_test.dart';
import 'package:dawini/cubits/auth/auth_cubit.dart';
import 'package:dawini/cubits/doctors/doctors_cubit.dart';
import 'package:dawini/data/dummy_data.dart';
import 'package:dawini/models/chat_message.dart';
import 'package:dawini/models/consultation.dart';
import 'package:dawini/repositories/auth_repository.dart';
import 'package:dawini/repositories/doctor_repository.dart';

void main() {
  late DoctorsCubit doctors;
  late AuthCubit auth;

  setUp(() async {
    final repo = DoctorRepository();
    doctors = DoctorsCubit(repo);
    auth = AuthCubit(AuthRepository(repo));
    await doctors.load();
  });

  tearDown(() async {
    await doctors.close();
    await auth.close();
  });

  test('demo credentials sign the doctor in, a wrong code does not', () async {
    await auth.loginDoctor('DZ-DOC-1001', '000000');
    expect(auth.state.isDoctor, false);
    expect(auth.state.errorKey, 'doc_err_invalid');

    await auth.loginDoctor('dz-doc-1001 ', '123456');
    expect(auth.state.isDoctor, true);

    auth.logoutDoctor();
    expect(auth.state.isDoctor, false);
  });

  test('consultation: greeting, message, fake reply, close', () async {
    final doctor = doctors.state.doctors.first;
    final patient = seedProfiles[1];

    final c = await doctors.startConsultation(doctor.id, patient);
    expect(doctors.state.consultations.first.id, c.id);
    expect(c.messages.single.senderRole, SenderRole.doctor);

    await doctors.sendMessage(c.id, 'Hello', SenderRole.patient);
    expect(doctors.state.consultationById(c.id)!.messages.length, 2);

    // the fake doctor reply comes after 2 seconds
    await Future<void>.delayed(const Duration(milliseconds: 2300));
    expect(doctors.state.consultationById(c.id)!.messages.length, 3);

    await doctors.closeConsultation(c.id);
    expect(
      doctors.state.consultationById(c.id)!.status,
      ConsultationStatus.closed,
    );
    await doctors.sendMessage(c.id, 'Ignored', SenderRole.patient);
    expect(doctors.state.consultationById(c.id)!.messages.length, 3);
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
