// screens\doctors_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth/auth_cubit.dart';
import '../cubits/doctors/doctors_cubit.dart';
import '../cubits/doctors/doctors_state.dart';
import '../l10n/strings.dart';
import '../models/doctor.dart';
import '../theme/app_theme.dart';
import 'doctor_profile_screen.dart';
import 'my_consultations_screen.dart';

class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  String _query = '';
  String _selectedSpecialty = '';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  // Fresh list from Supabase each time the screen opens (and after offline).
  void _reload() {
    context.read<AuthCubit>().connectIfNeeded();
    context.read<DoctorsCubit>().refreshDoctors();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorsCubit, DoctorsState>(
      buildWhen: (prev, curr) =>
          prev.doctors != curr.doctors || prev.offline != curr.offline,
      builder: (context, state) =>
          _buildPage(context, state.doctors, state.offline),
    );
  }

  Widget _buildPage(BuildContext context, List<Doctor> doctors, bool offline) {
    final specialties = <String>[
      '',
      ...doctors.map((d) => d.specialty).toSet(),
    ];

    final filtered = doctors.where((d) {
      final matchesSpec =
          _selectedSpecialty.isEmpty || d.specialty == _selectedSpecialty;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q);
      return matchesSpec && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('tele_doctors_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.forum_outlined),
            tooltip: context.tr('tele_my_consults'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyConsultationsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: TextField(
                style: AppTextStyles.inputText,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: context.tr('tele_search_hint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: specialties.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final spec = specialties[i];
                  final label =
                      spec.isEmpty ? context.tr('tele_all_spec') : spec;
                  final selected = _selectedSpecialty == spec;
                  return ChoiceChip(
                    label: Text(
                      label,
                      style: AppTextStyles.caption.copyWith(
                        color:
                            selected ? AppColors.primaryDark : AppColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.line,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _selectedSpecialty = spec),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            if (doctors.isEmpty && offline)
              Expanded(child: _OfflineMessage(onRetry: _reload))
            else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: filtered.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, i) => _DoctorCard(
                  doctor: filtered[i],
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DoctorProfileScreen(doctor: filtered[i]),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final VoidCallback onTap;

  const _DoctorCard({required this.doctor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                doctor.photoAsset,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 68,
                  height: 68,
                  color: AppColors.primarySoft,
                  child: const Icon(Icons.person_rounded,
                      color: AppColors.primary, size: 34),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(doctor.name, style: AppTextStyles.heading),
                      ),
                      if (doctor.isVerified)
                        const Icon(Icons.verified_rounded,
                            color: AppColors.primary, size: 18),
                    ],
                  ),
                  Text(
                    doctor.specialty,
                    style: AppTextStyles.subheading
                        .copyWith(color: AppColors.primaryDark, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              color: AppColors.pinkAccent, size: 16),
                          const SizedBox(width: 2),
                          Text('${doctor.rating}',
                              style: AppTextStyles.caption
                                  .copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                      Text(
                        context.trArgs('tele_years_exp',
                            {'years': '${doctor.yearsExperience}'}),
                        style: AppTextStyles.caption,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: doctor.canConsult
                              ? AppColors.greenSoft
                              : AppColors.noDayBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          context.tr(doctor.canConsult
                              ? 'tele_available'
                              : 'tele_offline'),
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: doctor.canConsult
                                ? AppColors.textOnGreen
                                : AppColors.noDayText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          doctor.languages.join(' · '),
                          style: AppTextStyles.caption,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        context.trArgs('tele_price_dzd',
                            {'price': '${doctor.consultationPrice.toInt()}'}),
                        style: AppTextStyles.subheading
                            .copyWith(color: AppColors.green),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Shown when the doctors cannot be loaded (no internet).
class _OfflineMessage extends StatelessWidget {
  final VoidCallback onRetry;

  const _OfflineMessage({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: AppColors.muted,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('tele_err_offline'),
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.tr('tele_retry')),
            ),
          ],
        ),
      ),
    );
  }
}
