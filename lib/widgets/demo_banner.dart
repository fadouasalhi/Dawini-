// lib/widgets/demo_banner.dart
// ─────────────────────────────────────────────────────────────────────────────
// DemoBanner – small notice banner shown on simulated teleconsultation screens.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';

/// Displays "Demo - no real payment or doctor" using AppColors tokens.
class DemoBanner extends StatelessWidget {
  final String? extraText;

  const DemoBanner({super.key, this.extraText});

  @override
  Widget build(BuildContext context) {
    final text = extraText == null
        ? context.tr('tele_demo_banner')
        : '${context.tr('tele_demo_banner')} · $extraText';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.alertSoft,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.pinkAccent.withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.science_outlined,
              color: AppColors.textOnAlert, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textOnAlert,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
