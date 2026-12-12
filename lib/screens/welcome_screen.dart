// screens\welcome_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import 'care_profile_screen.dart';
import 'doctor_login_screen.dart';
import 'nav_shell.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        shape: const Border(),
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.onboardingGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr('welcome_step'),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.pink,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('welcome_how_use'),
                  style: AppTextStyles.displayTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('welcome_choose_option'),
                  style: AppTextStyles.body.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 28),
                _RoleChoiceCard(
                  icon: Icons.medication_liquid_rounded,
                  iconBg: AppColors.primarySoft,
                  iconColor: AppColors.primaryDark,
                  title: context.tr('welcome_take_meds'),
                  subtitle: context.tr('welcome_take_meds_sub'),
                  cardBg: AppColors.selectedUseCard,
                  onTap: () {
                    context.read<ProfilesCubit>().switchToMe();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const NavShell()),
                      (_) => false,
                    );
                  },
                ),
                const SizedBox(height: 16),
                _RoleChoiceCard(
                  icon: Icons.favorite_rounded,
                  iconBg: AppColors.pinkSoft,
                  iconColor: AppColors.pink,
                  title: context.tr('welcome_care_someone'),
                  subtitle: context.tr('welcome_care_someone_sub'),
                  cardBg: AppColors.surface,
                  onTap: () {
                    // Someone is already there: choose them in Profiles.
                    if (context.read<ProfilesCubit>().switchToCaring()) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NavShell(
                            initialTab: NavShell.profilesTab,
                          ),
                        ),
                        (_) => false,
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CareProfileScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _RoleChoiceCard(
                  icon: Icons.medical_services_rounded,
                  iconBg: AppColors.greenSoft,
                  iconColor: AppColors.green,
                  title: context.tr('welcome_i_am_doctor'),
                  subtitle: context.tr('welcome_doctor_sub'),
                  cardBg: AppColors.surface,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DoctorLoginScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.greenSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        color: AppColors.green,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.tr('welcome_privacy_note'),
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleChoiceCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color cardBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleChoiceCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.cardBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 132),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: iconColor, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: AppTextStyles.heading),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.body.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
