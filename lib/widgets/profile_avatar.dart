// lib/widgets/profile_avatar.dart
// ─────────────────────────────────────────────────────────────────────────────
// ProfileAvatar – circular avatar showing the profile photo.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../theme/app_theme.dart';

/// Displays a circular avatar for a [Profile].
class ProfileAvatar extends StatelessWidget {
  final Profile profile;
  final double size;
  final bool showBadge;
  final VoidCallback? onTap;

  const ProfileAvatar({
    super.key,
    required this.profile,
    this.size = 56,
    this.showBadge = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withAlpha(80),
                width: 2,
              ),
            ),
            child: ClipOval(child: _buildImage()),
          ),
          if (showBadge)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (profile.photoAsset.isNotEmpty) {
      return Image.asset(
        profile.photoAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _Initials(profile: profile, size: size),
      );
    }
    return _Initials(profile: profile, size: size);
  }
}

class _Initials extends StatelessWidget {
  final Profile profile;
  final double size;

  const _Initials({required this.profile, required this.size});

  @override
  Widget build(BuildContext context) {
    final initial =
        profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?';

    return Container(
      color: AppColors.pinkSoft,
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: size * 0.38,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
