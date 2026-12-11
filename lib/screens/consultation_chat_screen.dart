// screens\consultation_chat_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/doctors/doctors_cubit.dart';
import '../cubits/doctors/doctors_state.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../cubits/profiles/profiles_state.dart';
import '../l10n/strings.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_banner.dart';

class ConsultationChatScreen extends StatefulWidget {
  final String consultationId;
  final bool asDoctor;

  const ConsultationChatScreen({
    super.key,
    required this.consultationId,
    required this.asDoctor,
  });

  @override
  State<ConsultationChatScreen> createState() => _ConsultationChatScreenState();
}

class _ConsultationChatScreenState extends State<ConsultationChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<DoctorsCubit>().sendMessage(
          widget.consultationId,
          text,
          widget.asDoctor ? SenderRole.doctor : SenderRole.patient,
        );
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorsCubit, DoctorsState>(
      builder: (context, state) => BlocBuilder<ProfilesCubit, ProfilesState>(
        builder: (context, profiles) => _buildPage(context, state, profiles),
      ),
    );
  }

  Widget _buildPage(
      BuildContext context, DoctorsState state, ProfilesState profiles) {
    final consultation = state.consultationById(widget.consultationId);

    if (consultation == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.tr('error_generic'))),
      );
    }

    final doctor = state.doctorById(consultation.doctorId);
    final patient = profiles.profileById(consultation.patientProfileId);

    final headerName = widget.asDoctor
        ? (patient?.name ?? 'Patient')
        : (doctor?.name ?? 'Doctor');
    final headerPhoto = widget.asDoctor
        ? (patient?.photoAsset ?? 'assets/images/mama.jpg')
        : (doctor?.photoAsset ?? 'assets/images/nadia.jpg');
    final isClosed = consultation.status == ConsultationStatus.closed;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.asset(
                headerPhoto,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 40,
                  height: 40,
                  color: AppColors.primarySoft,
                  child: const Icon(Icons.person_rounded,
                      color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                headerName,
                style: AppTextStyles.heading,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (!isClosed)
            TextButton(
              onPressed: () =>
                  context.read<DoctorsCubit>().closeConsultation(consultation.id),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: Text(context.tr('tele_close_consult')),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.chatBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: DemoBanner(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.pinkSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.tr('assistant_disclaimer_short'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textOnPinkDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: consultation.messages.length,
                  itemBuilder: (context, i) {
                    final msg = consultation.messages[i];
                    final isMe = widget.asDoctor
                        ? msg.senderRole == SenderRole.doctor
                        : msg.senderRole == SenderRole.patient;
                    return Align(
                      alignment: isMe
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.8,
                        ),
                        decoration: BoxDecoration(
                          color: isMe ? AppColors.primary : AppColors.surface,
                          borderRadius: isMe
                              ? const BorderRadiusDirectional.only(
                                  topStart: Radius.circular(15),
                                  topEnd: Radius.circular(5),
                                  bottomStart: Radius.circular(15),
                                  bottomEnd: Radius.circular(15),
                                )
                              : const BorderRadiusDirectional.only(
                                  topStart: Radius.circular(5),
                                  topEnd: Radius.circular(15),
                                  bottomStart: Radius.circular(15),
                                  bottomEnd: Radius.circular(15),
                                ),
                          boxShadow: isMe
                              ? null
                              : const [
                                  BoxShadow(
                                    color: AppColors.shadowSoft,
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Text(
                          msg.text,
                          style: AppTextStyles.body.copyWith(
                            color: isMe ? AppColors.surface : AppColors.ink,
                            fontWeight:
                                isMe ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (isClosed)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  color: AppColors.noDayBg,
                  child: Text(
                    context.tr('tele_closed_badge'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subheading
                        .copyWith(color: AppColors.noDayText),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border:
                        Border(top: BorderSide(color: AppColors.line, width: 1)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: AppTextStyles.inputText,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: context.tr('tele_chat_hint'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.surface,
                          minimumSize: const Size(48, 48),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
