// screens\doctor_home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth/auth_cubit.dart';
import '../cubits/auth/auth_state.dart';
import '../cubits/doctors/doctors_cubit.dart';
import '../cubits/doctors/doctors_state.dart';
import '../l10n/strings.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../models/doctor.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_time.dart';
import '../widgets/demo_banner.dart';
import '../widgets/section_card.dart';
import 'consultation_chat_screen.dart';
import 'doctor_account_screen.dart';
import 'language_screen.dart';

class DoctorHomeScreen extends StatelessWidget {
  const DoctorHomeScreen({super.key});

  void _logout(BuildContext context) {
    context.read<AuthCubit>().logoutDoctor();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LanguageScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthCubit, AuthState, String?>(
      selector: (auth) => auth.doctorId,
      builder: (context, doctorId) => BlocBuilder<DoctorsCubit, DoctorsState>(
        builder: (context, state) =>
            _buildPage(context, state.doctorById(doctorId), state),
      ),
    );
  }

  Widget _buildPage(BuildContext context, Doctor? doctor, DoctorsState state) {
    if (doctor == null) {
      // Still loading, or no internet: never a blank page without a way out.
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(context.tr('doc_inbox_title')),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: context.tr('doc_logout'),
              onPressed: () => _logout(context),
            ),
          ],
        ),
        body: Center(
          child: state.offline
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr('tele_err_offline'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () =>
                            context.read<DoctorsCubit>().refreshDoctors(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(context.tr('tele_retry')),
                      ),
                    ],
                  ),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    final inbox = state.consultationsForDoctor(doctor.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('doc_inbox_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.manage_accounts_outlined),
            tooltip: context.tr('doc_account_title'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DoctorAccountScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: context.tr('doc_logout'),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoBanner(),
              const SizedBox(height: 16),

              SectionCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            doctor.photoAsset,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              width: 60,
                              height: 60,
                              color: AppColors.primarySoft,
                              child: const Icon(Icons.person_rounded,
                                  color: AppColors.primary),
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
                                    child: Text(doctor.name,
                                        style: AppTextStyles.heading),
                                  ),
                                  if (doctor.isVerified)
                                    const Icon(Icons.verified_rounded,
                                        color: AppColors.primary, size: 20),
                                ],
                              ),
                              Text(
                                doctor.specialty,
                                style: AppTextStyles.body
                                    .copyWith(color: AppColors.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    SwitchListTile(
                      value: doctor.isAvailable,
                      onChanged: (v) => context
                          .read<DoctorsCubit>()
                          .updateDoctorProfile(doctor.id, isAvailable: v),
                      activeThumbColor: AppColors.green,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.tr('doc_availability'),
                        style: AppTextStyles.subheading,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Text(
                context.tr('doc_inbox_title'),
                style: AppTextStyles.heading,
              ),
              const SizedBox(height: 10),

              if (inbox.isEmpty)
                SectionCard(
                  child: Center(
                    child: Text(
                      context.tr('tele_no_consults'),
                      style: AppTextStyles.body.copyWith(color: AppColors.muted),
                    ),
                  ),
                )
              else
                for (final c in inbox) ...[
                  _ConsultationInboxTile(
                    consultation: c,
                    patientName: c.patientName,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConsultationChatScreen(
                            consultationId: c.id,
                            asDoctor: true,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsultationInboxTile extends StatelessWidget {
  final Consultation consultation;
  final String patientName;
  final VoidCallback onTap;

  const _ConsultationInboxTile({
    required this.consultation,
    required this.patientName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lastMsg =
        consultation.messages.isEmpty ? null : consultation.messages.last;
    final needsReply = consultation.status == ConsultationStatus.active &&
        lastMsg?.senderRole == SenderRole.patient;
    final isClosed = consultation.status == ConsultationStatus.closed;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            if (needsReply)
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsetsDirectional.only(end: 10),
                decoration: const BoxDecoration(
                  color: AppColors.pink,
                  shape: BoxShape.circle,
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(patientName, style: AppTextStyles.heading),
                  Text(
                    [
                      chatListTime(context, consultation.lastActivity),
                      if (needsReply) context.tr('tele_needs_reply'),
                    ].join(' · '),
                    style: AppTextStyles.caption.copyWith(
                      color: needsReply ? AppColors.pink : AppColors.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    lastMsg == null
                        ? context.tr('tele_no_message')
                        : lastMsg.senderRole == SenderRole.doctor
                        ? context.trArgs('tele_you', {'text': lastMsg.text})
                        : lastMsg.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isClosed ? AppColors.noDayBg : AppColors.greenSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                context.tr(
                    isClosed ? 'tele_closed_badge' : 'tele_active_badge'),
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isClosed
                      ? AppColors.noDayText
                      : AppColors.textOnGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
