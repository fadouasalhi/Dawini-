// lib/widgets/section_card.dart
// ─────────────────────────────────────────────────────────────────────────────
// SectionCard – a rounded white card used to group related content.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A rounded white card with an optional title and trailing widget.
///
/// Example:
/// ```dart
/// SectionCard(
///   title: "Today's Medicines",
///   child: Column(children: [...]),
/// )
/// ```
class SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    this.title,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(20),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Optional section header ──────────────────────────────────────
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title!, style: AppTextStyles.heading),
                  // ignore: use_null_aware_elements
                  if (trailing != null) trailing!,
                ],
              ),
            ),

          // ── Card body ────────────────────────────────────────────────────
          Padding(
            padding: title != null
                ? EdgeInsets.fromLTRB(
                    padding.horizontal / 2,
                    12,
                    padding.horizontal / 2,
                    padding.vertical / 2,
                  )
                : padding,
            child: child,
          ),
        ],
      ),
    );
  }
}
