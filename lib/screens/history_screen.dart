// lib/screens/history_screen.dart  (Phase 1 placeholder)
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../l10n/strings.dart';

/// History screen – full implementation in Phase 2.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('history_title'))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history_rounded,
                size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(context.tr('history_title'), style: AppTextStyles.heading),
            const SizedBox(height: 8),
            Text('Full implementation – Phase 2',
                style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
