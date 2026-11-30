// lib/data/dummy_data.dart
// ─────────────────────────────────────────────────────────────────────────────
// Dawini – in-memory seed data
// All app state starts from these lists.  No backend, no database.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../models/medicine.dart';
import '../models/dose_log.dart';
import '../models/check_in.dart';
import '../models/doctor.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';

// ── Profiles ─────────────────────────────────────────────────────────────────

/// The two seed profiles shipped with the app.
final List<Profile> seedProfiles = [
  const Profile(
    id: 'p1',
    name: 'Nadia',
    relationship: Relationship.me,
    photoAsset: 'assets/images/nadia.jpg',
    hasConsent: true,
  ),
  const Profile(
    id: 'p2',
    name: 'Mama',
    relationship: Relationship.mother,
    photoAsset: 'assets/images/mama.jpg',
    hasConsent: true,
  ),
];

// ── Medicines ─────────────────────────────────────────────────────────────────

/// Helper: every day of the week is active.
const List<bool> _everyday = [true, true, true, true, true, true, true];

/// Reference date – used to build relative expiry dates below.
final DateTime _now = DateTime.now();

/// Seed medicines for Mama (profileId = 'p2').
final List<Medicine> seedMedicines = [
  // ── Metformin 500 mg ──────────────────────────────────────────────────────
  Medicine(
    id: 'm1',
    profileId: 'p2',
    name: 'Metformin',
    dose: '500 mg',
    pillsPerDose: 1,
    // Taken at 8:00 AM and 8:00 PM every day
    times: const [TimeOfDay(hour: 8, minute: 0), TimeOfDay(hour: 20, minute: 0)],
    weekdays: _everyday,
    pharmacistNote:
        'Take with food to reduce stomach upset. Store below 25 °C.',
    expiryDate: DateTime(2026, 9, 30),
    pillsLeft: 42,
    photoAsset: 'assets/images/pills.jpg',
  ),

  // ── Amlodipine 5 mg ───────────────────────────────────────────────────────
  Medicine(
    id: 'm2',
    profileId: 'p2',
    name: 'Amlodipine',
    dose: '5 mg',
    pillsPerDose: 1,
    // Once daily at 8:00 PM
    times: const [TimeOfDay(hour: 20, minute: 0)],
    weekdays: _everyday,
    pharmacistNote: 'May cause mild ankle swelling. Contact doctor if severe.',
    expiryDate: DateTime(2026, 12, 31),
    pillsLeft: 28,
    photoAsset: 'assets/images/pills.jpg',
  ),

  // ── Paracetamol – expiring in 10 days ────────────────────────────────────
  Medicine(
    id: 'm3',
    profileId: 'p2',
    name: 'Paracetamol',
    dose: '500 mg',
    pillsPerDose: 2,
    // Twice daily: 8 AM and 8 PM (as needed)
    times: const [TimeOfDay(hour: 8, minute: 0), TimeOfDay(hour: 20, minute: 0)],
    weekdays: _everyday,
    pharmacistNote: 'Do not exceed 8 tablets (4 g) per day.',
    // Set to 10 days from now so the "expiring soon" warning triggers
    expiryDate: _now.add(const Duration(days: 10)),
    pillsLeft: 10,
    photoAsset: 'assets/images/pills.jpg',
  ),
];

// ── Dose Logs ─────────────────────────────────────────────────────────────────

/// Generates 30 days of dose history for Mama's medicines.
///
/// Pattern:
///  - Metformin AM  : mostly taken, 2 missed, 1 late
///  - Metformin PM  : mostly taken, 1 missed, 1 skipped
///  - Amlodipine PM : mostly taken, 1 missed
///  - Paracetamol   : all pending (recently added)
List<DoseLog> _buildDoseLogs() {
  final logs = <DoseLog>[];
  final today = DateTime(_now.year, _now.month, _now.day);

  // Days where specific overrides apply (index = days ago, 1 = yesterday)
  const metforminAmMissed = {3, 15};
  const metforminAmLate = {7};
  const metforminPmMissed = {5};
  const metforminPmSkipped = {12};
  const amlodipineMissed = {8};

  for (int daysAgo = 29; daysAgo >= 0; daysAgo--) {
    final date = today.subtract(Duration(days: daysAgo));
    final isPast = daysAgo > 0;

    // ── Metformin AM ──────────────────────────────────────────────────────
    final metAmStatus = isPast
        ? (metforminAmMissed.contains(daysAgo)
            ? DoseStatus.missed
            : metforminAmLate.contains(daysAgo)
                ? DoseStatus.late
                : DoseStatus.taken)
        : DoseStatus.pending;

    logs.add(DoseLog(
      medicineId: 'm1',
      scheduledTime: const TimeOfDay(hour: 8, minute: 0),
      status: metAmStatus,
      date: date,
    ));

    // ── Metformin PM ──────────────────────────────────────────────────────
    final metPmStatus = isPast
        ? (metforminPmMissed.contains(daysAgo)
            ? DoseStatus.missed
            : metforminPmSkipped.contains(daysAgo)
                ? DoseStatus.skipped
                : DoseStatus.taken)
        : DoseStatus.pending;

    logs.add(DoseLog(
      medicineId: 'm1',
      scheduledTime: const TimeOfDay(hour: 20, minute: 0),
      status: metPmStatus,
      date: date,
    ));

    // ── Amlodipine PM ─────────────────────────────────────────────────────
    final amlStatus = isPast
        ? (amlodipineMissed.contains(daysAgo)
            ? DoseStatus.missed
            : DoseStatus.taken)
        : DoseStatus.pending;

    logs.add(DoseLog(
      medicineId: 'm2',
      scheduledTime: const TimeOfDay(hour: 20, minute: 0),
      status: amlStatus,
      date: date,
    ));

    // ── Paracetamol – only add for the last 5 days (recently prescribed) ──
    if (daysAgo <= 5) {
      logs.add(DoseLog(
        medicineId: 'm3',
        scheduledTime: const TimeOfDay(hour: 8, minute: 0),
        status: daysAgo == 0 ? DoseStatus.pending : DoseStatus.taken,
        date: date,
      ));
      logs.add(DoseLog(
        medicineId: 'm3',
        scheduledTime: const TimeOfDay(hour: 20, minute: 0),
        status: daysAgo == 0 ? DoseStatus.pending : DoseStatus.taken,
        date: date,
      ));
    }
  }

  return logs;
}

/// The seed dose logs (computed once at startup).
final List<DoseLog> seedDoseLogs = _buildDoseLogs();

// ── Check-Ins ─────────────────────────────────────────────────────────────────

/// A handful of daily health check-ins for Mama.
final List<CheckIn> seedCheckIns = [
  CheckIn(
    date: _now.subtract(const Duration(days: 1)),
    mood: 4,
    symptoms: ['Mild headache'],
    glucose: 128.0,
    notes: 'Felt better after lunch.',
  ),
  CheckIn(
    date: _now.subtract(const Duration(days: 3)),
    mood: 3,
    symptoms: ['Fatigue', 'Dizziness'],
    glucose: 145.0,
    notes: 'Skipped breakfast today.',
  ),
  CheckIn(
    date: _now.subtract(const Duration(days: 6)),
    mood: 5,
    symptoms: [],
    glucose: 110.0,
    notes: 'Great day! Went for a walk.',
  ),
  CheckIn(
    date: _now.subtract(const Duration(days: 10)),
    mood: 2,
    symptoms: ['Nausea', 'Stomach pain'],
    glucose: 157.0,
    notes: 'Metformin upset stomach – reported to doctor.',
  ),
  CheckIn(
    date: _now.subtract(const Duration(days: 14)),
    mood: 4,
    symptoms: ['Slight cold'],
    glucose: 118.0,
    notes: '',
  ),
  CheckIn(
    date: _now.subtract(const Duration(days: 20)),
    mood: 5,
    symptoms: [],
    glucose: 103.0,
    notes: 'Blood sugar well controlled.',
  ),
  CheckIn(
    date: _now.subtract(const Duration(days: 25)),
    mood: 3,
    symptoms: ['Ankle swelling'],
    glucose: 132.0,
    notes: 'Doctor said swelling is a known Amlodipine side effect.',
  ),
];

// ── Doctors (Simulated Teleconsultation) ──────────────────────────────────────

/// Dummy verification codes keyed by license number (demo only).
const Map<String, String> seedDoctorCredentials = {
  'DZ-DOC-1001': '123456',
  'DZ-DOC-1002': '123456',
  'DZ-DOC-1003': '123456',
  'DZ-DOC-1004': '123456',
  'DZ-DOC-1005': '123456',
};

/// 5 dummy doctors across different specialties.
final List<Doctor> seedDoctors = [
  const Doctor(
    id: 'd1',
    name: 'Dr. Amira Benali',
    specialty: 'General medicine',
    yearsExperience: 12,
    languages: ['Arabic', 'French', 'English'],
    bio: 'Family physician helping patients manage daily medications, blood pressure, and routine check-ups.',
    photoAsset: 'assets/images/nadia.jpg',
    rating: 4.9,
    consultationPrice: 2000,
    licenseNumber: 'DZ-DOC-1001',
    isVerified: true,
    isAvailable: true,
  ),
  const Doctor(
    id: 'd2',
    name: 'Dr. Karim Mansouri',
    specialty: 'Cardiology',
    yearsExperience: 15,
    languages: ['Arabic', 'French'],
    bio: 'Cardiologist focused on hypertension, heart-safe prescriptions, and long-term adherence.',
    photoAsset: 'assets/images/mama.jpg',
    rating: 4.8,
    consultationPrice: 3500,
    licenseNumber: 'DZ-DOC-1002',
    isVerified: true,
    isAvailable: true,
  ),
  const Doctor(
    id: 'd3',
    name: 'Dr. Salima Haddad',
    specialty: 'Endocrinology / Diabetes',
    yearsExperience: 10,
    languages: ['Arabic', 'English'],
    bio: 'Endocrinologist supporting diabetes care, blood glucose monitoring, and Metformin guidance.',
    photoAsset: 'assets/images/nadia.jpg',
    rating: 4.9,
    consultationPrice: 3000,
    licenseNumber: 'DZ-DOC-1003',
    isVerified: true,
    isAvailable: false,
  ),
  const Doctor(
    id: 'd4',
    name: 'Dr. Youssef Khelifi',
    specialty: 'Geriatrics',
    yearsExperience: 18,
    languages: ['Arabic', 'French', 'English'],
    bio: 'Geriatric specialist helping elderly patients and family caregivers simplify multi-medicine schedules.',
    photoAsset: 'assets/images/mama.jpg',
    rating: 4.7,
    consultationPrice: 4000,
    licenseNumber: 'DZ-DOC-1004',
    isVerified: false, // Pending verification demo case
    isAvailable: true,
  ),
  const Doctor(
    id: 'd5',
    name: 'Dr. Meriem Toumi',
    specialty: 'Pharmacy',
    yearsExperience: 8,
    languages: ['Arabic', 'English'],
    bio: 'Clinical pharmacist answering general questions about medicine timing, food interactions, and storage.',
    photoAsset: 'assets/images/pills.jpg',
    rating: 4.8,
    consultationPrice: 1500,
    licenseNumber: 'DZ-DOC-1005',
    isVerified: true,
    isAvailable: true,
  ),
];

/// Pre-existing simulated consultation so the doctor inbox is populated.
final List<Consultation> seedConsultations = [
  Consultation(
    id: 'c1',
    doctorId: 'd1',
    patientProfileId: 'p2',
    status: ConsultationStatus.active,
    paidAmount: 2000,
    createdAt: _now.subtract(const Duration(hours: 2)),
    messages: [
      ChatMessage(
        id: 'msg1',
        consultationId: 'c1',
        senderRole: SenderRole.patient,
        text: 'Hello Doctor, Mama felt mild stomach discomfort after Metformin.',
        timestamp: _now.subtract(const Duration(hours: 2)),
      ),
      ChatMessage(
        id: 'msg2',
        consultationId: 'c1',
        senderRole: SenderRole.doctor,
        text: 'Hello! Taking Metformin with a meal often helps. Please monitor and let me know if it continues.',
        timestamp: _now.subtract(const Duration(hours: 1, minutes: 55)),
      ),
    ],
  ),
];
