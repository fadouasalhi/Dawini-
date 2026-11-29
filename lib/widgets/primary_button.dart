// lib/widgets/primary_button.dart
// ─────────────────────────────────────────────────────────────────────────────
// PrimaryButton – the main call-to-action button with a teal gradient.
// Large touch target for elderly-friendly UI.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A full-width button with the Dawini teal gradient.
///
/// Example:
/// ```dart
/// PrimaryButton(
///   label: 'Take Medicine',
///   onPressed: () { ... },
/// )
/// ```
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Height of the button (default 56 – large enough for elderly users).
  final double height;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Opacity(
        // Dim the button if disabled
        opacity: onPressed == null ? 0.5 : 1.0,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: onPressed != null
                ? AppColors.tealGradient
                : const LinearGradient(
                    colors: [Colors.grey, Colors.grey],
                  ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.tealStart.withAlpha(60),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(label, style: AppTextStyles.button),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
