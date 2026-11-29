// lib/screens/checkin_screen.dart  (Phase 1 placeholder)
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../l10n/strings.dart';

/// Daily check-in screen – full implementation in Phase 2.
class CheckInScreen extends StatelessWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('checkin_title'))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_outline,
                size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              context.tr('checkin_title'),
              style: AppTextStyles.heading,
            ),
            const SizedBox(height: 8),
            Text(
              'Full implementation – Phase 2',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }
}
