// lib/screens/care_profile_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 3: Care for someone / Add care profile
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
      hasConsent: true,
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
                const _TwoStepProgressBar(currentStep: 2),
                const SizedBox(height: 20),
                Text(
                  context.tr('care_who_help'),
                  style: AppTextStyles.displayTitle,
                ),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _cyclePhoto,
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.pinkTint,
                            border: Border.all(
                              color: AppColors.primarySoft,
                              width: 6,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              _samplePhotos[_photoIndex],
                              width: 100,
                              height: 100,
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
                Text(
                  context.tr('care_name_label'),
                  style: AppTextStyles.subheading,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.done,
                  style: AppTextStyles.inputText,
                  decoration: InputDecoration(
                    hintText: context.tr('care_name_hint'),
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    constraints: const BoxConstraints(minHeight: 56),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide:
                          const BorderSide(color: AppColors.line, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide:
                          const BorderSide(color: AppColors.line, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.tr('care_name_required');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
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

class _TwoStepProgressBar extends StatelessWidget {
  final int currentStep;

  const _TwoStepProgressBar({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: currentStep >= 2 ? AppColors.primary : AppColors.line,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
      ],
    );
  }
}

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

        return InkWell(
          onTap: () => onChanged(rel),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primarySoft : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.line,
                width: 1.5,
              ),
            ),
            child: Text(
              label,
              style: AppTextStyles.subheading.copyWith(
                color: isSelected ? AppColors.primaryDark : AppColors.ink,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
