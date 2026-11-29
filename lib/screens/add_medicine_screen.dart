// lib/screens/add_medicine_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Screen 5: Add / Edit Medicine
// Supports creating a new medicine for the active profile or editing an
// existing one when [existingMedicine] is provided.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../models/medicine.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';

/// Form screen to add a new medicine or edit an existing medicine.
class AddMedicineScreen extends StatefulWidget {
  final Medicine? existingMedicine;

  const AddMedicineScreen({super.key, this.existingMedicine});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _doseController;
  late final TextEditingController _noteController;
  late final TextEditingController _pillsLeftController;

  late int _pillsPerDose;
  late List<TimeOfDay> _times;
  late List<bool> _weekdays;
  late DateTime _expiryDate;
  bool _hasPhoto = false;
  String? _timesError;

  bool get _isEditing => widget.existingMedicine != null;

  @override
  void initState() {
    super.initState();
    final med = widget.existingMedicine;
    _nameController = TextEditingController(text: med?.name ?? '');
    _doseController = TextEditingController(text: med?.dose ?? '');
    _noteController = TextEditingController(text: med?.pharmacistNote ?? '');
    _pillsLeftController =
        TextEditingController(text: med != null ? '${med.pillsLeft}' : '30');

    _pillsPerDose = med?.pillsPerDose ?? 1;
    _times = med != null
        ? List.from(med.times)
        : [const TimeOfDay(hour: 8, minute: 0)];
    _weekdays = med != null ? List.from(med.weekdays) : List.filled(7, true);
    _expiryDate =
        med?.expiryDate ?? DateTime.now().add(const Duration(days: 180));
    _hasPhoto = med?.photoAsset != null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _noteController.dispose();
    _pillsLeftController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null) return;
    final alreadyExists =
        _times.any((t) => t.hour == picked.hour && t.minute == picked.minute);
    if (!alreadyExists) {
      setState(() {
        _times.add(picked);
        _timesError = null;
      });
    }
  }

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  void _save() {
    final formValid = _formKey.currentState!.validate();
    if (_times.isEmpty) {
      setState(() => _timesError = context.tr('add_med_times_err'));
    }
    if (!formValid || _times.isEmpty) return;

    final state = context.read<AppState>();
    final pillsLeft = int.parse(_pillsLeftController.text.trim());
    final photo = _hasPhoto ? 'assets/images/pills.jpg' : null;

    if (_isEditing) {
      final updated = widget.existingMedicine!.copyWith(
        name: _nameController.text.trim(),
        dose: _doseController.text.trim(),
        pillsPerDose: _pillsPerDose,
        times: _times,
        weekdays: _weekdays,
        pharmacistNote: _noteController.text.trim(),
        expiryDate: _expiryDate,
        pillsLeft: pillsLeft,
        photoAsset: photo ?? widget.existingMedicine!.photoAsset,
      );
      state.updateMedicine(updated);
    } else {
      final created = Medicine(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        profileId: state.activeProfile.id,
        name: _nameController.text.trim(),
        dose: _doseController.text.trim(),
        pillsPerDose: _pillsPerDose,
        times: _times,
        weekdays: _weekdays,
        pharmacistNote: _noteController.text.trim(),
        expiryDate: _expiryDate,
        pillsLeft: pillsLeft,
        photoAsset: photo ?? 'assets/images/pills.jpg',
      );
      state.addMedicine(created);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('med_saved'))),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<AppState>().locale.languageCode;
    final dateText = DateFormat.yMMMd(locale).format(_expiryDate);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          context.tr(_isEditing ? 'edit_med_title' : 'add_med_title'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Blue info banner ──────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(22),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withAlpha(70)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('add_med_banner'),
                          style: AppTextStyles.body
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Photo placeholder ─────────────────────────────────────
                _PhotoPickerPlaceholder(
                  hasPhoto: _hasPhoto,
                  onTap: () => setState(() => _hasPhoto = !_hasPhoto),
                ),
                const SizedBox(height: 18),

                // ── Name & Dose ───────────────────────────────────────────
                Text(context.tr('med_name'), style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(hintText: context.tr('med_name')),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? context.tr('add_med_name_err')
                      : null,
                ),
                const SizedBox(height: 16),

                Text(context.tr('med_dose'), style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _doseController,
                  decoration: InputDecoration(hintText: context.tr('med_dose')),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? context.tr('add_med_dose_err')
                      : null,
                ),
                const SizedBox(height: 16),

                // ── Pills per dose stepper ────────────────────────────────
                _PillsStepperRow(
                  label: context.tr('med_pills_per_dose'),
                  value: _pillsPerDose,
                  onDecrement: _pillsPerDose > 1
                      ? () => setState(() => _pillsPerDose--)
                      : null,
                  onIncrement: _pillsPerDose < 10
                      ? () => setState(() => _pillsPerDose++)
                      : null,
                ),
                const SizedBox(height: 16),

                // ── Times of day ──────────────────────────────────────────
                Text(context.tr('med_times'), style: AppTextStyles.subheading),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (int i = 0; i < _times.length; i++)
                      InputChip(
                        label: Text(_formatTime(_times[i])),
                        onDeleted: () => setState(() => _times.removeAt(i)),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.primary),
                      ),
                    ActionChip(
                      label: Text(context.tr('med_add_time')),
                      onPressed: _pickTime,
                      backgroundColor: AppColors.tealStart.withAlpha(22),
                      side: const BorderSide(color: AppColors.tealStart),
                    ),
                  ],
                ),
                if (_timesError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _timesError!,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.missed),
                  ),
                ],
                const SizedBox(height: 16),

                // ── 7 weekday circles ─────────────────────────────────────
                Text(context.tr('med_weekdays'),
                    style: AppTextStyles.subheading),
                const SizedBox(height: 8),
                _WeekdayPicker(
                  weekdays: _weekdays,
                  onToggle: (idx) =>
                      setState(() => _weekdays[idx] = !_weekdays[idx]),
                ),
                const SizedBox(height: 16),

                // ── Pharmacist note ───────────────────────────────────────
                Text(context.tr('med_note'), style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: InputDecoration(hintText: context.tr('med_note')),
                ),
                const SizedBox(height: 16),

                // ── Expiry date ───────────────────────────────────────────
                Text(context.tr('med_expiry'), style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickExpiryDate,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(dateText, style: AppTextStyles.body)),
                        const Icon(Icons.edit_calendar_rounded,
                            color: AppColors.textSecondary, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Pills left ────────────────────────────────────────────
                Text(context.tr('med_pills_left'),
                    style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _pillsLeftController,
                  keyboardType: TextInputType.number,
                  decoration:
                      InputDecoration(hintText: context.tr('med_pills_left')),
                  validator: (v) {
                    final parsed = int.tryParse((v ?? '').trim());
                    if (parsed == null || parsed < 0) {
                      return context.tr('add_med_pills_err');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                // ── Save button ───────────────────────────────────────────
                PrimaryButton(
                  label: context.tr('save'),
                  icon: Icons.check_rounded,
                  onPressed: _save,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _PhotoPickerPlaceholder extends StatelessWidget {
  final bool hasPhoto;
  final VoidCallback onTap;

  const _PhotoPickerPlaceholder({
    required this.hasPhoto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hasPhoto ? AppColors.taken : AppColors.primary.withAlpha(90),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: hasPhoto
                  ? Image.asset(
                      'assets/images/pills.jpg',
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _iconBox(),
                    )
                  : _iconBox(),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(hasPhoto
                        ? 'add_med_photo_added'
                        : 'add_med_photo_title'),
                    style: AppTextStyles.subheading,
                  ),
                  Text(
                    context.tr('add_med_photo_sub'),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconBox() => Container(
        width: 56,
        height: 56,
        color: AppColors.softPink,
        child: const Icon(Icons.add_a_photo_outlined, color: AppColors.primary),
      );
}

class _PillsStepperRow extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  const _PillsStepperRow({
    required this.label,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.subheading)),
          IconButton(
            onPressed: onDecrement,
            icon: const Icon(Icons.remove_circle_outline_rounded),
            color: AppColors.primary,
          ),
          Text('$value', style: AppTextStyles.heading),
          IconButton(
            onPressed: onIncrement,
            icon: const Icon(Icons.add_circle_outline_rounded),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _WeekdayPicker extends StatelessWidget {
  final List<bool> weekdays;
  final ValueChanged<int> onToggle;

  const _WeekdayPicker({required this.weekdays, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    const keys = [
      'day_mon',
      'day_tue',
      'day_wed',
      'day_thu',
      'day_fri',
      'day_sat',
      'day_sun',
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(7, (i) {
        final active = weekdays[i];
        return InkWell(
          onTap: () => onToggle(i),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.tealStart : Colors.white,
              border: Border.all(
                color: active ? AppColors.tealStart : AppColors.divider,
              ),
            ),
            child: Text(
              context.tr(keys[i]),
              style: AppTextStyles.caption.copyWith(
                color: active ? Colors.white : AppColors.textDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }),
    );
  }
}
