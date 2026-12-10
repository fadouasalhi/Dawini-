// screens\settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../providers/app_cubit.dart';
import '../l10n/strings.dart';
import '../providers/firebase_cubit.dart';
import '../providers/location_cubit.dart';
import '../providers/supabase_cubit.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppCubit>().state;
    final currentLang = state.locale.languageCode;

    return BlocProvider(
      create: (_) => LocationCubit(),
      child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('settings_title')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                title: context.tr('settings_language'),
                child: Row(
                  children: [
                    Expanded(
                      child: _LanguageButton(
                        label: context.tr('lang_card_en'),
                        isSelected: currentLang == 'en',
                        onTap: () => context.read<AppCubit>().setLocale(const Locale('en')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _LanguageButton(
                        label: context.tr('lang_card_ar'),
                        isSelected: currentLang == 'ar',
                        onTap: () => context.read<AppCubit>().setLocale(const Locale('ar')),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              SectionCard(
                title: context.tr('settings_text_size'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: AppColors.textPreviewGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('settings_preview_label'),
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('settings_preview_text'),
                            style: AppTextStyles.heading.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _TextSizeTile(
                      label: 'A  ${context.tr('settings_text_standard')}',
                      isSelected: state.textSize == TextSizeOption.standard,
                      onTap: () => context.read<AppCubit>().setTextSize(TextSizeOption.standard),
                    ),
                    const SizedBox(height: 8),
                    _TextSizeTile(
                      label: 'A  ${context.tr('settings_text_large')}',
                      isSelected: state.textSize == TextSizeOption.large,
                      onTap: () => context.read<AppCubit>().setTextSize(TextSizeOption.large),
                    ),
                    const SizedBox(height: 8),
                    _TextSizeTile(
                      label: 'A  ${context.tr('settings_text_xlarge')}',
                      isSelected: state.textSize == TextSizeOption.extraLarge,
                      onTap: () => context.read<AppCubit>().setTextSize(TextSizeOption.extraLarge),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const _LocationSettingsCard(),
              const SizedBox(height: 16),

              const _FirebaseSettingsCard(),
              const SizedBox(height: 16),

              const _SupabaseSettingsCard(),
              const SizedBox(height: 16),

              _NoticeCard(
                icon: Icons.lock_outline_rounded,
                iconColor: AppColors.textOnGreen,
                textColor: AppColors.textOnGreen,
                backgroundColor: AppColors.greenSoft,
                title: context.tr('settings_privacy_title'),
                body: context.tr('settings_privacy_body'),
              ),
              const SizedBox(height: 16),

              _NoticeCard(
                icon: Icons.info_outline_rounded,
                iconColor: AppColors.textOnPinkDeep,
                textColor: AppColors.textOnPinkDeep,
                backgroundColor: AppColors.pinkSoft,
                title: context.tr('settings_important_title'),
                body: context.tr('settings_important_body'),
              ),
              const SizedBox(height: 24),

              Center(
                child: Text(
                  context.tr('settings_footer'),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _FirebaseSettingsCard extends StatelessWidget {
  const _FirebaseSettingsCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FirebaseCubit, FirebaseState>(
      builder: (context, state) {
        final configured = state.status == FirebaseStatus.ready;
        return SectionCard(
          title: context.tr('firebase_title'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.tr('firebase_description'),
                  style: AppTextStyles.body),
              if (!configured) ...[
                const SizedBox(height: 12),
                Text(context.tr('firebase_setup_required'),
                    style: AppTextStyles.caption),
              ],
              if (state.error != null) ...[
                const SizedBox(height: 10),
                Text(
                  state.error!,
                  style: AppTextStyles.body.copyWith(color: AppColors.red),
                ),
              ],
              if (state.notificationPermissionDenied) ...[
                const SizedBox(height: 10),
                Text(
                  context.tr('firebase_permission_denied'),
                  style: AppTextStyles.body.copyWith(color: AppColors.red),
                ),
                OutlinedButton(
                  onPressed: () =>
                      context.read<LocationCubit>().openAppSettings(),
                  child: Text(context.tr('location_open_settings')),
                ),
              ],
              if (state.token != null) ...[
                const SizedBox(height: 12),
                Text(context.tr('firebase_device_token'),
                    style: AppTextStyles.subheading),
                const SizedBox(height: 4),
                SelectableText(state.token!, style: AppTextStyles.caption),
                TextButton.icon(
                  onPressed: () => Clipboard.setData(
                    ClipboardData(text: state.token!),
                  ),
                  icon: const Icon(Icons.copy_rounded),
                  label: Text(context.tr('firebase_copy_token')),
                ),
              ],
              if (state.lastNotification != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${context.tr('firebase_last_received')}: '
                  '${state.lastNotification}',
                  style: AppTextStyles.caption,
                ),
              ],
              if (state.lastOpenedNotification != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${context.tr('firebase_last_opened')}: '
                  '${state.lastOpenedNotification}',
                  style: AppTextStyles.caption,
                ),
              ],
              if (state.lastSyncAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${context.tr('firebase_last_sync')}: '
                  '${state.lastSyncAt!.toLocal().toString().substring(0, 16)}',
                  style: AppTextStyles.caption,
                ),
              ],
              const SizedBox(height: 12),
              if (!configured)
                OutlinedButton.icon(
                  onPressed: state.status == FirebaseStatus.initializing
                      ? null
                      : () => context.read<FirebaseCubit>().initialize(),
                  icon: const Icon(Icons.cloud_sync_rounded),
                  label: Text(context.tr('firebase_connect')),
                )
              else ...[
                OutlinedButton.icon(
                  onPressed: () =>
                      context.read<FirebaseCubit>().enableNotifications(),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(context.tr('firebase_enable_notifications')),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: state.isSyncing
                      ? null
                      : () => _confirmAndSync(context),
                  icon: state.isSyncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(context.tr('firebase_sync_button')),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmAndSync(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('firebase_sync_confirm_title')),
        content: Text(context.tr('firebase_sync_warning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('firebase_sync_button')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context
          .read<FirebaseCubit>()
          .syncLocalData(context.read<AppCubit>().state);
    }
  }
}

class _SupabaseSettingsCard extends StatelessWidget {
  const _SupabaseSettingsCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupabaseCubit, SupabaseState>(
      builder: (context, state) {
        final ready = state.status == SupabaseStatus.ready;
        return SectionCard(
          title: context.tr('supabase_title'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.tr('supabase_description'),
                  style: AppTextStyles.body),
              const SizedBox(height: 12),
              if (state.error != null)
                Text(
                  state.error!,
                  style: AppTextStyles.body.copyWith(color: AppColors.red),
                ),
              if (ready) ...[
                Text(
                  '${context.tr('supabase_user_id')}: ${state.userId ?? '-'}',
                  style: AppTextStyles.caption,
                ),
                if (state.lastConnectedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${context.tr('supabase_connected')}: '
                    '${state.lastConnectedAt!.toLocal().toString().substring(0, 16)}',
                    style: AppTextStyles.caption,
                  ),
                ],
                if (state.lastSyncAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${context.tr('supabase_last_sync')}: '
                    '${state.lastSyncAt!.toLocal().toString().substring(0, 16)}',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${context.tr('supabase_remote_counts')}: '
                    '${state.profileCount} profiles, '
                    '${state.medicineCount} medicines, '
                    '${state.doseLogCount} dose logs, '
                    '${state.checkInCount} check-ins',
                    style: AppTextStyles.caption,
                  ),
                ],
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: state.status == SupabaseStatus.initializing
                    ? null
                    : () => context.read<SupabaseCubit>().testConnection(),
                icon: const Icon(Icons.cable_rounded),
                label: Text(context.tr('supabase_test_connection')),
              ),
              if (ready) ...[
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: state.isSyncing
                      ? null
                      : () => _confirmAndSync(context),
                  icon: state.isSyncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(context.tr('supabase_sync_button')),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmAndSync(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('supabase_sync_confirm_title')),
        content: Text(context.tr('supabase_sync_warning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('supabase_sync_button')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context
          .read<SupabaseCubit>()
          .syncLocalData(context.read<AppCubit>().state);
    }
  }
}

class _LocationSettingsCard extends StatelessWidget {
  const _LocationSettingsCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationCubit, LocationState>(
      builder: (context, state) {
        final message = switch (state.status) {
          LocationStatus.idle => context.tr('location_description'),
          LocationStatus.loading => context.tr('location_loading'),
          LocationStatus.loaded => context.tr('location_found'),
          LocationStatus.denied => context.tr('location_denied'),
          LocationStatus.deniedForever => context.tr('location_denied_forever'),
          LocationStatus.serviceDisabled => context.tr('location_service_off'),
          LocationStatus.failed => context.tr('location_failed'),
        };
        final needsAppSettings = state.status == LocationStatus.deniedForever;
        final needsLocationSettings =
            state.status == LocationStatus.serviceDisabled;

        return SectionCard(
          title: context.tr('location_title'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(message, style: AppTextStyles.body),
              if (state.position != null) ...[
                const SizedBox(height: 12),
                Text(
                  '${context.tr('location_latitude')}: '
                  '${state.position!.latitude.toStringAsFixed(5)}',
                  style: AppTextStyles.subheading,
                ),
                Text(
                  '${context.tr('location_longitude')}: '
                  '${state.position!.longitude.toStringAsFixed(5)}',
                  style: AppTextStyles.subheading,
                ),
                Text(
                  '${context.tr('location_accuracy')}: '
                  '${state.position!.accuracy.toStringAsFixed(0)} m',
                  style: AppTextStyles.caption,
                ),
              ],
              const SizedBox(height: 12),
              if (needsAppSettings)
                OutlinedButton.icon(
                  onPressed: () => context
                      .read<LocationCubit>()
                      .openAppSettings(),
                  icon: const Icon(Icons.settings_outlined),
                  label: Text(context.tr('location_open_settings')),
                )
              else if (needsLocationSettings)
                OutlinedButton.icon(
                  onPressed: () => context
                      .read<LocationCubit>()
                      .openLocationSettings(),
                  icon: const Icon(Icons.location_searching_rounded),
                  label: Text(context.tr('location_open_settings')),
                )
              else
                FilledButton.icon(
                  onPressed: state.status == LocationStatus.loading
                      ? null
                      : () => context
                          .read<LocationCubit>()
                          .requestCurrentLocation(),
                  icon: state.status == LocationStatus.loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: Text(context.tr('location_get_button')),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.line,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check_rounded,
                  color: AppColors.primaryDark, size: 20),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.subheading.copyWith(
                  color: isSelected ? AppColors.primaryDark : AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextSizeTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TextSizeTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.line,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.subheading.copyWith(
                  color: isSelected ? AppColors.primaryDark : AppColors.ink,
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected ? AppColors.primary : AppColors.muted,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final Color backgroundColor;
  final String title;
  final String body;

  const _NoticeCard({
    required this.icon,
    required this.iconColor,
    required this.textColor,
    required this.backgroundColor,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.subheading.copyWith(color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: AppTextStyles.body.copyWith(color: textColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
