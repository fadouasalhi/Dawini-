// lib/screens/checkin_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 10: Daily Check-in
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/check_in.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';

/// Daily health check-in tab.
class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _glucoseController = TextEditingController();
  final _notesController = TextEditingController();

  int _selectedMood = 4;
  final Set<String> _selectedSymptoms = {};
  final List<String> _customSymptoms = [];

  @override
  void dispose() {
    _glucoseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addCustomSymptom() async {
    final controller = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(context.tr('checkin_other_dialog_title')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration:
              InputDecoration(hintText: context.tr('checkin_other_hint')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, controller.text.trim()),
            child: Text(context.tr('ok')),
          ),
        ],
      ),
    );
    controller.dispose();

    if (added != null && added.isNotEmpty) {
      setState(() {
        if (!_customSymptoms.contains(added)) {
          _customSymptoms.add(added);
        }
        _selectedSymptoms.add(added);
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final state = context.read<AppState>();
    final glucoseText = _glucoseController.text.trim();
    final glucose = glucoseText.isEmpty ? null : double.parse(glucoseText);

    state.addCheckIn(
      CheckIn(
        profileId: state.activeProfile.id,
        date: DateTime.now(),
        mood: _selectedMood,
        symptoms: _selectedSymptoms.toList(),
        glucose: glucose,
        notes: _notesController.text.trim(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('checkin_saved'))),
    );

    setState(() {
      _selectedMood = 4;
      _selectedSymptoms.clear();
      _customSymptoms.clear();
      _glucoseController.clear();
      _notesController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<AppState>().locale.languageCode;
    final dateStr = DateFormat.MMMd(locale).format(DateTime.now());

    final symptomKeys = [
      ('Tired', context.tr('checkin_sym_tired')),
      ('Dizzy', context.tr('checkin_sym_dizzy')),
      ('Pain', context.tr('checkin_sym_pain')),
      ('Nausea', context.tr('checkin_sym_nausea')),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.trArgs('checkin_today_label', {'date': dateStr}),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('checkin_title'),
                  style: AppTextStyles.displayTitle,
                ),
                const SizedBox(height: 18),

                SectionCard(
                  title: context.tr('checkin_how_feeling'),
                  child: _MoodRow(
                    selectedMood: _selectedMood,
                    onSelect: (m) => setState(() => _selectedMood = m),
                  ),
                ),
                const SizedBox(height: 16),

                SectionCard(
                  title: context.tr('checkin_symptoms'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in symptomKeys)
                        _SymptomChip(
                          label: item.$2,
                          isSelected: _selectedSymptoms.contains(item.$1),
                          onTap: () {
                            setState(() {
                              if (_selectedSymptoms.contains(item.$1)) {
                                _selectedSymptoms.remove(item.$1);
                              } else {
                                _selectedSymptoms.add(item.$1);
                              }
                            });
                          },
                        ),
                      for (final custom in _customSymptoms)
                        _SymptomChip(
                          label: custom,
                          isSelected: _selectedSymptoms.contains(custom),
                          onTap: () {
                            setState(() {
                              if (_selectedSymptoms.contains(custom)) {
                                _selectedSymptoms.remove(custom);
                              } else {
                                _selectedSymptoms.add(custom);
                              }
                            });
                          },
                        ),
                      InkWell(
                        onTap: _addCustomSymptom,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 39),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.primary, width: 1.5),
                          ),
                          child: Text(
                            context.tr('checkin_sym_other'),
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Measurement card: surfaceSoft, 1px line border, radius 15
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: AppColors.line, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('checkin_measurement'),
                        style: AppTextStyles.heading,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('checkin_glucose'),
                        style: AppTextStyles.subheading,
                      ),
                      const SizedBox(height: 10),
                      // Glucose input 25px w900 with 1.5px primary border & attached unit button
                      TextFormField(
                        controller: _glucoseController,
                        style: AppTextStyles.displayTitle.copyWith(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.surface,
                          helperText: context.tr('checkin_glucose_helper'),
                          helperMaxLines: 2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: const BorderSide(
                                color: AppColors.primary, width: 1.5),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: const BorderSide(
                                color: AppColors.primary, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(11),
                            borderSide: const BorderSide(
                                color: AppColors.primary, width: 2),
                          ),
                          suffixIcon: Container(
                            margin: const EdgeInsetsDirectional.all(4),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  context.tr('history_glucose_unit'),
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.surface,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        validator: (v) {
                          final raw = (v ?? '').trim();
                          if (raw.isEmpty) return null;
                          final numVal = double.tryParse(raw);
                          if (numVal == null || numVal < 20 || numVal > 600) {
                            return context.tr('checkin_glucose_err');
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Notes field radius 11, 1.5px inputBorder
                SectionCard(
                  title: context.tr('checkin_notes'),
                  child: TextFormField(
                    controller: _notesController,
                    style: AppTextStyles.inputText,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: context.tr('checkin_notes_hint'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: const BorderSide(
                            color: AppColors.inputBorder, width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: const BorderSide(
                            color: AppColors.inputBorder, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                PrimaryButton(
                  label: context.tr('save'),
                  icon: Icons.check_rounded,
                  onPressed: _save,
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

class _SymptomChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SymptomChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 39),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.pinkSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.pink : AppColors.line,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.body.copyWith(
            color: isSelected ? AppColors.textOnPink : AppColors.ink,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _MoodRow extends StatelessWidget {
  final int selectedMood;
  final ValueChanged<int> onSelect;

  const _MoodRow({
    required this.selectedMood,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final moods = [
      (1, '😢', context.tr('checkin_mood_very_bad')),
      (2, '😕', context.tr('checkin_mood_bad')),
      (3, '😐', context.tr('checkin_mood_okay')),
      (4, '😊', context.tr('checkin_mood_good')),
      (5, '😁', context.tr('checkin_mood_great')),
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: moods.map((m) {
        final isSelected = m.$1 == selectedMood;
        return InkWell(
          onTap: () => onSelect(m.$1),
          borderRadius: BorderRadius.circular(13),
          child: Container(
            width: 61,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.pinkSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: isSelected ? AppColors.pink : AppColors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(m.$2, style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 4),
                Text(
                  m.$3,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected ? AppColors.textOnPink : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
