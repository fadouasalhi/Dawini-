// screens\my_consultations_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../cubits/profiles/profiles_state.dart';
import '../cubits/doctors/doctors_cubit.dart';
import '../cubits/doctors/doctors_state.dart';
import '../l10n/strings.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_time.dart';
import 'consultation_chat_screen.dart';

class MyConsultationsScreen extends StatelessWidget {
  const MyConsultationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfilesCubit, ProfilesState>(
      builder: (context, profiles) => BlocBuilder<DoctorsCubit, DoctorsState>(
        builder: (context, state) => _buildPage(context, profiles, state),
      ),
    );
  }

  Widget _buildPage(
      BuildContext context, ProfilesState profiles, DoctorsState state) {
    // Everyone I care for, or only me after "I take medicines".
    final items = state.consultationsForProfiles({
      for (final p in profiles.visibleProfiles) p.id,
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('tele_my_consults'))),
      body: SafeArea(
        child: items.isEmpty
            ? Center(
                child: Text(
                  context.tr('tele_no_consults'),
                  style: AppTextStyles.body.copyWith(color: AppColors.muted),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final c = items[i];
                  final doc = state.doctorById(c.doctorId);
                  final last = c.messages.lastOrNull;
                  final lastMsg = last == null
                      ? context.tr('tele_no_message')
                      : last.senderRole == SenderRole.patient
                      ? context.trArgs('tele_you', {'text': last.text})
                      : last.text;
                  final isClosed = c.status == ConsultationStatus.closed;

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConsultationChatScreen(
                            consultationId: c.id,
                            asDoctor: false,
                          ),
                        ),
                      );
                    },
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: Image.asset(
                              doc?.photoAsset ?? 'assets/images/nadia.jpg',
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                width: 52,
                                height: 52,
                                color: AppColors.primarySoft,
                                child: const Icon(Icons.person_rounded,
                                    color: AppColors.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(doc?.name ?? 'Doctor',
                                    style: AppTextStyles.heading),
                                Text(
                                  '${context.trArgs('detail_for_profile', {'name': c.patientName})}'
                                  ' · ${chatListTime(context, c.lastActivity)}',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  lastMsg,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isClosed
                                  ? AppColors.noDayBg
                                  : AppColors.greenSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              context.tr(isClosed
                                  ? 'tele_closed_badge'
                                  : 'tele_active_badge'),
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
                },
              ),
      ),
    );
  }
}
