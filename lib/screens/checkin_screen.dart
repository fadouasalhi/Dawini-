// lib/screens/checkin_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 10: Daily Check-in
// Allows recording today's mood (1–5), symptoms, optional blood glucose,
// and notes for the active profile.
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

  int _selectedMood = 4; // Default: Good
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

    // Reset form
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
                // ── Header ─────────────────────────────────────────────────
                Text(
                  context.trArgs('checkin_today_label', {'date': dateStr}),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.tealStart,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('checkin_title'),
                  style: AppTextStyles.displayTitle,
                ),
                const SizedBox(height: 18),

                // ── Mood selector ──────────────────────────────────────────
                SectionCard(
                  title: context.tr('checkin_how_feeling'),
                  child: _MoodRow(
                    selectedMood: _selectedMood,
                    onSelect: (m) => setState(() => _selectedMood = m),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Symptoms chips ─────────────────────────────────────────
                SectionCard(
                  title: context.tr('checkin_symptoms'),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in symptomKeys)
                        FilterChip(
                          label: Text(item.$2),
                          selected: _selectedSymptoms.contains(item.$1),
                          selectedColor: AppColors.softPink,
                          checkmarkColor: AppColors.missed,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedSymptoms.add(item.$1);
                              } else {
                                _selectedSymptoms.remove(item.$1);
                              }
                            });
                          },
                        ),
                      for (final custom in _customSymptoms)
                        FilterChip(
                          label: Text(custom),
                          selected: _selectedSymptoms.contains(custom),
                          selectedColor: AppColors.softPink,
                          checkmarkColor: AppColors.missed,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedSymptoms.add(custom);
                              } else {
                                _selectedSymptoms.remove(custom);
                              }
                            });
                          },
                        ),
                      ActionChip(
                        label: Text(context.tr('checkin_sym_other')),
                        onPressed: _addCustomSymptom,
                        backgroundColor: AppColors.primary.withAlpha(20),
                        side: const BorderSide(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Optional blood glucose measurement ─────────────────────
                SectionCard(
                  title: context.tr('checkin_measurement'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _glucoseController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: context.tr('checkin_glucose'),
                          suffixText: context.tr('history_glucose_unit'),
                          helperText: context.tr('checkin_glucose_helper'),
                          helperMaxLines: 2,
                        ),
                        validator: (v) {
                          final raw = (v ?? '').trim();
                          if (raw.isEmpty) return null; // optional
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

                // ── Notes ──────────────────────────────────────────────────
                SectionCard(
                  title: context.tr('checkin_notes'),
                  child: TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: context.tr('checkin_notes_hint'),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Save button ────────────────────────────────────────────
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

// ── Helper widget ─────────────────────────────────────────────────────────────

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

    return Row(
      children: moods.map((m) {
        final isSelected = m.$1 == selectedMood;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              onTap: () => onSelect(m.$1),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.softPink : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppColors.missed : AppColors.divider,
                    width: isSelected ? 2 : 1,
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
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected
                            ? AppColors.missed
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
