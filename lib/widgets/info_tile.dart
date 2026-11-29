// lib/widgets/info_tile.dart
// ─────────────────────────────────────────────────────────────────────────────
// InfoTile – a labeled row with a leading icon, used throughout the app
// for quick pieces of information (dose, expiry, stock count, etc.).
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A single row that shows an [icon], a [label], and an optional [value].
///
/// Example:
/// ```dart
/// InfoTile(
///   icon: Icons.calendar_today,
///   label: 'Expiry',
///   value: '30 Sep 2026',
/// )
/// ```
class InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Color iconColor;
  final VoidCallback? onTap;

  const InfoTile({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.iconColor = AppColors.primary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            // ── Leading icon in a soft circle ────────────────────────────
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconColor.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),

            // ── Label + value ─────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.caption),
                  if (value != null)
                    Text(value!, style: AppTextStyles.subheading),
                ],
              ),
            ),

            // ── Optional trailing chevron if tappable ─────────────────────
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
