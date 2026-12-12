// screens\doctor_profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/doctors/doctors_cubit.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../l10n/strings.dart';
import '../models/doctor.dart';
import '../theme/app_theme.dart';
import '../widgets/info_tile.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';
import 'consultation_chat_screen.dart';
import 'payment_screen.dart';

class DoctorProfileScreen extends StatelessWidget {
  final Doctor doctor;

  const DoctorProfileScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    final priceText = '${doctor.consultationPrice.toInt()}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('tele_doc_profile'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  doctor.photoAsset,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 200,
                    color: AppColors.primarySoft,
                    child: const Icon(Icons.person_rounded,
                        size: 72, color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(doctor.name, style: AppTextStyles.displayTitle),
                  ),
                  if (doctor.isVerified)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified_rounded,
                              color: AppColors.primary, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            context.tr('tele_verified'),
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                doctor.specialty,
                style: AppTextStyles.heading
                    .copyWith(color: AppColors.primaryDark),
              ),
              const SizedBox(height: 16),

              SectionCard(
                title: context.tr('tele_about'),
                child: Text(doctor.bio, style: AppTextStyles.body),
              ),
              const SizedBox(height: 16),

              SectionCard(
                child: Column(
                  children: [
                    InfoTile(
                      icon: Icons.work_outline_rounded,
                      label: context.trArgs('tele_years_exp',
                          {'years': '${doctor.yearsExperience}'}),
                      value: '${doctor.rating} ★',
                    ),
                    const Divider(height: 1),
                    InfoTile(
                      icon: Icons.translate_rounded,
                      label: context.tr('tele_languages'),
                      value: doctor.languages.join(' · '),
                    ),
                    const Divider(height: 1),
                    InfoTile(
                      icon: Icons.payments_outlined,
                      iconColor: AppColors.green,
                      label: context.tr('doc_price'),
                      value: context.trArgs(
                          'tele_price_dzd', {'price': priceText}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.pinkSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.emergency_outlined,
                        color: AppColors.textOnPinkDark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr('tele_emergency_note'),
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.textOnPinkDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _ConsultButton(doctor: doctor),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// Continue the open chat with this doctor, or pay to start a new one.
class _ConsultButton extends StatelessWidget {
  final Doctor doctor;

  const _ConsultButton({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoctorsCubit>().state;
    final patient = context.watch<ProfilesCubit>().state.activeProfile;
    final current = state.doctorById(doctor.id) ?? doctor;
    final open = state.openConsultation(doctor.id, patient.id);

    if (open != null) {
      return PrimaryButton(
        label: context.tr('tele_continue_chat'),
        icon: Icons.chat_rounded,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ConsultationChatScreen(
              consultationId: open.id,
              asDoctor: false,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!current.canConsult) ...[
          Text(
            context.tr('tele_not_available_note'),
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 10),
        ],
        PrimaryButton(
          label: context.trArgs('tele_start_consult', {
            'price': '${current.consultationPrice.toInt()}',
          }),
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: current.canConsult
              ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentScreen(doctor: current),
                  ),
                )
              : null,
        ),
      ],
    );
  }
}
