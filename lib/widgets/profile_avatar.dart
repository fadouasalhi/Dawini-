// lib/widgets/profile_avatar.dart
// ─────────────────────────────────────────────────────────────────────────────
// ProfileAvatar – circular avatar showing the profile photo.
// Falls back to an initials badge if the asset isn't found.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../theme/app_theme.dart';

/// Displays a circular avatar for a [Profile].
///
/// [size]       – diameter in logical pixels (default 56).
/// [showBadge]  – whether to show the small green "active" badge dot.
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
          // ── Avatar circle ────────────────────────────────────────────────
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

          // ── Active badge (green dot) ───────────────────────────────────
          if (showBadge)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  color: AppColors.taken,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Tries to load the asset image; falls back to an initials widget.
  Widget _buildImage() {
    if (profile.photoAsset.isNotEmpty) {
      return Image.asset(
        profile.photoAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        // If the asset doesn't exist, show initials instead
        errorBuilder: (context, error, stackTrace) => _Initials(profile: profile, size: size),
      );
    }
    return _Initials(profile: profile, size: size);
  }
}

/// Fallback widget showing the first letter of the profile name.
class _Initials extends StatelessWidget {
  final Profile profile;
  final double size;

  const _Initials({required this.profile, required this.size});

  @override
  Widget build(BuildContext context) {
    final initial = profile.name.isNotEmpty
        ? profile.name[0].toUpperCase()
        : '?';

    return Container(
      color: AppColors.softPink,
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: size * 0.38,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
