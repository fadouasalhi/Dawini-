// lib/screens/care_profile_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 3: Care for someone / Add care profile
// Creates a new profile for a family member, sets it active, and opens Home.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import 'nav_shell.dart';

/// Form screen to add a family member's care profile.
class CareProfileScreen extends StatefulWidget {
  const CareProfileScreen({super.key});

  @override
  State<CareProfileScreen> createState() => _CareProfileScreenState();
}

class _CareProfileScreenState extends State<CareProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  Relationship _selectedRelationship = Relationship.mother;

  // Placeholder photo choices bundled in assets/images/
  static const List<String> _samplePhotos = [
    'assets/images/mama.jpg',
    'assets/images/nadia.jpg',
  ];
  int _photoIndex = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _cyclePhoto() {
    setState(() {
      _photoIndex = (_photoIndex + 1) % _samplePhotos.length;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final state = context.read<AppState>();
    final newProfile = Profile(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      relationship: _selectedRelationship,
      photoAsset: _samplePhotos[_photoIndex],
      hasConsent: true, // Demo: consent assumed
    );

    state.addProfile(newProfile);
    state.switchProfile(newProfile);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const NavShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(context.tr('care_add_profile_title')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Two-step progress bar ─────────────────────────────────
                const _TwoStepProgressBar(currentStep: 2),
                const SizedBox(height: 20),

                // ── Heading ───────────────────────────────────────────────
                Text(
                  context.tr('care_who_help'),
                  style: AppTextStyles.displayTitle,
                ),
                const SizedBox(height: 24),

                // ── Circular photo placeholder + Change photo ─────────────
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _cyclePhoto,
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.softPink,
                            border: Border.all(
                              color: AppColors.primary,
                              width: 2.5,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              _samplePhotos[_photoIndex],
                              width: 96,
                              height: 96,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                Icons.person_rounded,
                                size: 48,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _cyclePhoto,
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: Text(context.tr('care_change_photo')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Name field ────────────────────────────────────────────
                Text(
                  context.tr('care_name_label'),
                  style: AppTextStyles.subheading,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.done,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: context.tr('care_name_hint'),
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.tr('care_name_required');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // ── Relationship chips ────────────────────────────────────
                Text(
                  context.tr('care_relationship'),
                  style: AppTextStyles.subheading,
                ),
                const SizedBox(height: 12),
                _RelationshipSelector(
                  selected: _selectedRelationship,
                  onChanged: (rel) {
                    setState(() => _selectedRelationship = rel);
                  },
                ),

                const SizedBox(height: 36),

                // ── Continue button ───────────────────────────────────────
                PrimaryButton(
                  label: context.tr('lang_continue'),
                  icon: Icons.check_rounded,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

/// Simple 2-step horizontal progress indicator.
class _TwoStepProgressBar extends StatelessWidget {
  final int currentStep;

  const _TwoStepProgressBar({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.tealStart,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: currentStep >= 2 ? AppColors.tealStart : AppColors.divider,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }
}

/// Selectable chips for Mother, Father, Child, and Other.
class _RelationshipSelector extends StatelessWidget {
  final Relationship selected;
  final ValueChanged<Relationship> onChanged;

  const _RelationshipSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final options = [
      (Relationship.mother, context.tr('rel_mother')),
      (Relationship.father, context.tr('rel_father')),
      (Relationship.child, context.tr('rel_child')),
      (Relationship.other, context.tr('rel_other')),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((item) {
        final rel = item.$1;
        final label = item.$2;
        final isSelected = selected == rel;

        return ChoiceChip(
          label: Text(
            label,
            style: AppTextStyles.subheading.copyWith(
              color: isSelected ? Colors.white : AppColors.textDark,
            ),
          ),
          selected: isSelected,
          selectedColor: AppColors.tealStart,
          backgroundColor: Colors.white,
          side: BorderSide(
            color: isSelected ? AppColors.tealStart : AppColors.divider,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          showCheckmark: false,
          onSelected: (_) => onChanged(rel),
        );
      }).toList(),
    );
  }
}
