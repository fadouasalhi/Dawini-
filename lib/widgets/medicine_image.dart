// Reusable widget that displays a medicine photo: freshly picked bytes,
// then the saved file, then the asset fallback.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MedicineImage extends StatelessWidget {
  final Uint8List? photoBytes;
  final String? photoPath;
  final String? photoAsset;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  const MedicineImage({
    super.key,
    this.photoBytes,
    this.photoPath,
    this.photoAsset,
    this.width,
    this.height,
    this.radius = 13,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: _buildImage(),
    );
  }

  Widget _buildImage() {
    if (photoBytes != null && photoBytes!.isNotEmpty) {
      return Image.memory(
        photoBytes!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
      );
    }
    // Files are not available in the browser, the asset is used there.
    final path = photoPath;
    if (!kIsWeb && path != null && path.isNotEmpty) {
      return Image.file(
        File(path),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
      );
    }
    final asset = photoAsset;
    if (asset != null && asset.isNotEmpty) {
      return Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
      );
    }
    return _fallbackIcon();
  }

  Widget _fallbackIcon() => Container(
        width: width,
        height: height,
        color: AppColors.primarySoft,
        child: const Center(
          child: Icon(
            Icons.medication_rounded,
            color: AppColors.primaryDark,
            size: 26,
          ),
        ),
      );
}
