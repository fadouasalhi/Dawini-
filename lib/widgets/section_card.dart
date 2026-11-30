// lib/widgets/section_card.dart
// ─────────────────────────────────────────────────────────────────────────────
// SectionCard – rounded white card with a 1px line border.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A rounded white card (radius 18, 1px line border) with optional title.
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(title!, style: AppTextStyles.heading)),
                  // ignore: use_null_aware_elements
                  if (trailing != null) trailing!,
                ],
              ),
            ),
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
