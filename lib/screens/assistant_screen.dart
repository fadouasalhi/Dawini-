// lib/screens/assistant_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 13: Dawini Assistant
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import 'doctors_list_screen.dart';

class _ChatEntry {
  final bool isUser;
  final String text;
  final bool showSourceAndDisclaimer;

  const _ChatEntry({
    required this.isUser,
    required this.text,
    this.showSourceAndDisclaimer = false,
  });
}

/// Offline safety assistant screen with fixed questions only.
class AssistantScreen extends StatefulWidget {
  final bool showBackButton;

  const AssistantScreen({super.key, this.showBackButton = false});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<({String qKey, String aKey})> _asked = [];

  static const List<({String qKey, String aKey})> _questions = [
    (qKey: 'assistant_q_missed', aKey: 'assistant_a_missed'),
    (qKey: 'assistant_q_store', aKey: 'assistant_a_store'),
    (qKey: 'assistant_q_food', aKey: 'assistant_a_food'),
    (qKey: 'assistant_q_doctor', aKey: 'assistant_a_doctor'),
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _askQuestion(({String qKey, String aKey}) qa) {
    setState(() => _asked.add(qa));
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
    final messages = <_ChatEntry>[
      _ChatEntry(isUser: false, text: context.tr('assistant_greeting')),
      for (final qa in _asked) ...[
        _ChatEntry(isUser: true, text: context.tr(qa.qKey)),
        _ChatEntry(
          isUser: false,
          text: context.tr(qa.aKey),
          showSourceAndDisclaimer: true,
        ),
      ],
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBackButton,
        titleSpacing: widget.showBackButton ? 0 : 20,
        title: Row(
          children: [
            // Avatar 44px radius 15 with assistantAvatarGradient
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppColors.assistantAvatarGradient,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.favorite_rounded,
                  color: AppColors.surface, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('assistant_app_title'),
                    style: AppTextStyles.heading,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    context.tr('assistant_subtitle'),
                    style: AppTextStyles.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.chatBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, i) => _ChatBubble(entry: messages[i]),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border:
                      Border(top: BorderSide(color: AppColors.line, width: 1)),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.tr('assistant_choose_q'),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final qa in _questions) ...[
                          OutlinedButton(
                            onPressed: () => _askQuestion(qa),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.ink,
                              side: const BorderSide(
                                  color: AppColors.line, width: 1.5),
                              minimumSize: const Size.fromHeight(54),
                              alignment: AlignmentDirectional.centerStart,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ).copyWith(
                              overlayColor: WidgetStateProperty.all(
                                  AppColors.primarySoft),
                            ),
                            child: Text(
                              context.tr(qa.qKey),
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 6),
                        PrimaryButton(
                          label: context.tr('tele_talk_doctor'),
                          icon: Icons.medical_services_outlined,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DoctorsListScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _ChatEntry entry;

  const _ChatBubble({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isUser = entry.isUser;

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.surface,
          borderRadius: isUser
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
          boxShadow: isUser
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
          children: [
            Text(
              entry.text,
              style: AppTextStyles.body.copyWith(
                color: isUser ? AppColors.surface : AppColors.ink,
                fontWeight: isUser ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            if (entry.showSourceAndDisclaimer) ...[
              const SizedBox(height: 10),
              // Source: WHO chip = greenSoft, green text, pill, 11px w900
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  context.tr('assistant_source'),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.green,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Disclaimer = pinkSoft, textOnPinkDark, radius 12
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.pinkSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  context.tr('assistant_disclaimer_short'),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textOnPinkDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
