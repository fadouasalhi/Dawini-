// lib/screens/assistant_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 13: Dawini Assistant
// Fixed-question safety information chat with "Source: WHO" badge and
// non-medical-advice disclaimer. No AI, no network, no free text input.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';

/// A single message in the fixed-question assistant chat.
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
  const AssistantScreen({super.key});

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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: AppColors.tealGradient,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white30),
              ),
              child: const Icon(Icons.favorite_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('assistant_app_title'),
                    style: AppTextStyles.subheading.copyWith(
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    context.tr('assistant_subtitle'),
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Chat history ─────────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, i) => _ChatBubble(entry: messages[i]),
              ),
            ),

            // ── Fixed question picker ────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.tr('assistant_choose_q'),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.tealStart,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _questions.map((qa) {
                          return ActionChip(
                            label: Text(
                              context.tr(qa.qKey),
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            backgroundColor: AppColors.background,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            onPressed: () => _askQuestion(qa),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helper widget ─────────────────────────────────────────────────────────────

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
          color: isUser ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.text,
              style: AppTextStyles.body.copyWith(
                color: isUser ? Colors.white : AppColors.textDark,
              ),
            ),
            if (entry.showSourceAndDisclaimer) ...[
              const SizedBox(height: 10),
              // Green Source: WHO badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.taken.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  context.tr('assistant_source'),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.taken,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Pink disclaimer
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  context.tr('assistant_disclaimer_short'),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.missed,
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
