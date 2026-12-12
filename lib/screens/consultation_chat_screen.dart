// screens\consultation_chat_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/doctors/doctors_cubit.dart';
import '../cubits/doctors/doctors_state.dart';
import '../l10n/strings.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_time.dart';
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

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    final sent = await context.read<DoctorsCubit>().sendMessage(
          widget.consultationId,
          text,
          widget.asDoctor ? SenderRole.doctor : SenderRole.patient,
        );
    // Not sent (offline): give the text back so it is not lost.
    if (!sent && mounted && _controller.text.isEmpty) _controller.text = text;
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0, // the list is reversed: 0 is the newest message
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Ending cannot be undone, and it is easy to think it only leaves the chat.
  Future<void> _confirmEnd() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(context.tr('tele_close_title')),
        content: Text(context.tr('tele_close_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(context.tr('tele_close_consult')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    context.read<DoctorsCubit>().closeConsultation(widget.consultationId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorsCubit, DoctorsState>(
      builder: (context, state) => _buildPage(context, state),
    );
  }

  Widget _buildPage(BuildContext context, DoctorsState state) {
    final consultation = state.consultationById(widget.consultationId);

    if (consultation == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.tr('error_generic'))),
      );
    }

    final doctor = state.doctorById(consultation.doctorId);

    final headerName = widget.asDoctor
        ? consultation.patientName
        : (doctor?.name ?? 'Doctor');
    final headerPhoto = widget.asDoctor
        ? consultation.patientPhoto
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    headerName,
                    style: AppTextStyles.heading,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Who is this chat about?
                  Text(
                    widget.asDoctor
                        ? context.tr('tele_patient_label')
                        : context.trArgs('detail_for_profile', {
                            'name': consultation.patientName,
                          }),
                    style: AppTextStyles.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!isClosed)
            TextButton(
              onPressed: _confirmEnd,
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
              // Notes for the patient only.
              if (!widget.asDoctor) ...[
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
                      context.tr('tele_emergency_note'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textOnPinkDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              Expanded(
                child: consultation.messages.isEmpty
                    ? _EmptyChat(
                        text: context.tr(
                          widget.asDoctor
                              ? 'tele_empty_doctor'
                              : 'tele_empty_patient',
                        ),
                      )
                    : _buildMessages(context, consultation.messages),
              ),
              if (isClosed)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  color: AppColors.noDayBg,
                  child: Text(
                    context.tr('tele_closed_note'),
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

  // Reversed, so the chat opens on the newest message and follows new ones.
  Widget _buildMessages(BuildContext context, List<ChatMessage> messages) {
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, i) {
        final index = messages.length - 1 - i;
        final msg = messages[index];
        final newDay =
            index == 0 ||
            !isSameDay(messages[index - 1].timestamp, msg.timestamp);
        final isMe = widget.asDoctor
            ? msg.senderRole == SenderRole.doctor
            : msg.senderRole == SenderRole.patient;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (newDay)
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 12),
                child: Text(
                  chatDay(context, msg.timestamp),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption,
                ),
              ),
            _MessageBubble(message: msg, isMe: isMe),
          ],
        );
      },
    );
  }
}

class _EmptyChat extends StatelessWidget {
  final String text;

  const _EmptyChat({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.muted),
        ),
      ),
    );
  }
}

// Mine on one side in blue, the other person's on the other side in white.
class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(isMe ? 15 : 5),
            topEnd: Radius.circular(isMe ? 5 : 15),
            bottomStart: const Radius.circular(15),
            bottomEnd: const Radius.circular(15),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.text,
              style: AppTextStyles.body.copyWith(
                color: isMe ? AppColors.surface : AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              chatTime(context, message.timestamp),
              style: AppTextStyles.caption.copyWith(
                fontSize: 12,
                color: isMe ? AppColors.surface : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
