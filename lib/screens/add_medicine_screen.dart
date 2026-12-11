// screens\add_medicine_screen.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/drug_search/drug_search_cubit.dart';
import '../cubits/drug_search/drug_search_state.dart';
import '../cubits/medicines/medicines_cubit.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../l10n/strings.dart';
import '../models/medicine.dart';
import '../repositories/drug_info_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/medicine_image.dart';
import '../widgets/primary_button.dart';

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
  // openFDA name suggestions, only for this screen.
  late final DrugSearchCubit _drugSearch;

  late int _pillsPerDose;
  late List<TimeOfDay> _times;
  late List<bool> _weekdays;
  late DateTime _expiryDate;
  Uint8List? _photoBytes;
  String? _photoPath; // photo already saved as a file
  String? _photoAsset;
  String? _timesError;

  bool get _isEditing => widget.existingMedicine != null;
  bool get _hasPhoto =>
      _photoBytes != null ||
      _photoPath != null ||
      (_photoAsset != null && _photoAsset!.isNotEmpty);

  @override
  void initState() {
    super.initState();
    final med = widget.existingMedicine;
    _nameController = TextEditingController(text: med?.name ?? '');
    _drugSearch = DrugSearchCubit(context.read<DrugInfoRepository>());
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
    _photoBytes = med?.photoBytes;
    _photoPath = med?.photoPath;
    _photoAsset = med?.photoAsset;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _photoBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('photo_error'))),
      );
    }
  }

  void _showPhotoSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined,
                    color: AppColors.primary),
                title: Text(context.tr('photo_take')),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _pickImage(ImageSource.camera);
                },
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: AppColors.primary),
              title: Text(context.tr('photo_gallery')),
              onTap: () {
                Navigator.pop(sheetCtx);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.red),
                title: Text(
                  context.tr('photo_remove'),
                  style: const TextStyle(color: AppColors.red),
                ),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  setState(() {
                    _photoBytes = null;
                    _photoPath = null;
                    _photoAsset = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  // Fills the name, and the dose too if the user has not written one yet.
  void _pickSuggestion(DrugSuggestion s) {
    _nameController.text = s.name;
    if (_doseController.text.trim().isEmpty && s.strength.isNotEmpty) {
      _doseController.text = s.strength;
    }
    _drugSearch.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _drugSearch.close();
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

    final medicinesCubit = context.read<MedicinesCubit>();
    final pillsLeft = int.parse(_pillsLeftController.text.trim());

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
        photoAsset: _photoAsset ?? widget.existingMedicine!.photoAsset,
        photoBytes: _photoBytes,
        clearPhotoBytes: _photoBytes == null,
        // removed in the photo sheet: the repository deletes the old file
        clearPhotoPath: _photoPath == null,
      );
      medicinesCubit.updateMedicine(updated);
    } else {
      final created = Medicine(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        profileId: context.read<ProfilesCubit>().state.activeProfile.id,
        name: _nameController.text.trim(),
        dose: _doseController.text.trim(),
        pillsPerDose: _pillsPerDose,
        times: _times,
        weekdays: _weekdays,
        pharmacistNote: _noteController.text.trim(),
        expiryDate: _expiryDate,
        pillsLeft: pillsLeft,
        photoAsset: _photoAsset ?? 'assets/images/pills.jpg',
        photoBytes: _photoBytes,
      );
      medicinesCubit.addMedicine(created);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('med_saved'))),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.langCode;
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
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: AppColors.primaryDark),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('add_med_banner'),
                          style: AppTextStyles.subheading.copyWith(
                            color: AppColors.primaryDark,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                _PhotoPickerPlaceholder(
                  photoBytes: _photoBytes,
                  photoPath: _photoPath,
                  photoAsset: _photoAsset,
                  onTap: _showPhotoSheet,
                ),
                const SizedBox(height: 18),

                Text(context.tr('med_name'), style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameController,
                  style: AppTextStyles.inputText,
                  decoration: InputDecoration(hintText: context.tr('med_name')),
                  onChanged: _drugSearch.queryChanged,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? context.tr('add_med_name_err')
                      : null,
                ),
                BlocBuilder<DrugSearchCubit, DrugSearchState>(
                  bloc: _drugSearch,
                  builder: (context, search) => _DrugSuggestions(
                    search: search,
                    onPick: _pickSuggestion,
                  ),
                ),
                const SizedBox(height: 16),

                Text(context.tr('med_dose'), style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _doseController,
                  style: AppTextStyles.inputText,
                  decoration: InputDecoration(hintText: context.tr('med_dose')),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? context.tr('add_med_dose_err')
                      : null,
                ),
                const SizedBox(height: 16),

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
                        backgroundColor: AppColors.primarySoft,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ActionChip(
                      label: Text(context.tr('med_add_time')),
                      onPressed: _pickTime,
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ],
                ),
                if (_timesError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _timesError!,
                    style:
                        AppTextStyles.caption.copyWith(color: AppColors.red),
                  ),
                ],
                const SizedBox(height: 16),

                Text(context.tr('med_weekdays'),
                    style: AppTextStyles.subheading),
                const SizedBox(height: 8),
                _WeekdayPicker(
                  weekdays: _weekdays,
                  onToggle: (idx) =>
                      setState(() => _weekdays[idx] = !_weekdays[idx]),
                ),
                const SizedBox(height: 16),

                Text(context.tr('med_note'), style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _noteController,
                  style: AppTextStyles.inputText,
                  maxLines: 2,
                  decoration: InputDecoration(hintText: context.tr('med_note')),
                ),
                const SizedBox(height: 16),

                Text(context.tr('med_expiry'), style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickExpiryDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: AppColors.inputBorder, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(dateText, style: AppTextStyles.inputText),
                        ),
                        const Icon(Icons.edit_calendar_rounded,
                            color: AppColors.muted, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Text(context.tr('med_pills_left'),
                    style: AppTextStyles.subheading),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _pillsLeftController,
                  style: AppTextStyles.inputText,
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

class _DrugSuggestions extends StatelessWidget {
  final DrugSearchState search;
  final ValueChanged<DrugSuggestion> onPick;

  const _DrugSuggestions({required this.search, required this.onPick});

  @override
  Widget build(BuildContext context) {
    switch (search.status) {
      case DrugSearchStatus.idle:
        return const SizedBox.shrink();
      case DrugSearchStatus.loading:
        return _hint(context.tr('add_med_suggest_loading'), loading: true);
      case DrugSearchStatus.failed:
        return _hint(context.tr('add_med_suggest_offline'));
      case DrugSearchStatus.done:
        if (search.suggestions.isEmpty) return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in search.suggestions)
            InkWell(
              onTap: () => onPick(s),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (s.genericName.isNotEmpty || s.strength.isNotEmpty)
                      Text(
                        [
                          if (s.genericName.isNotEmpty &&
                              s.genericName != s.name)
                            s.genericName,
                          if (s.strength.isNotEmpty) s.strength,
                        ].join(' · '),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
            child: Text(
              context.tr('add_med_suggest_source'),
              style: AppTextStyles.caption.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hint(String text, {bool loading = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          if (loading) ...[
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoPickerPlaceholder extends StatelessWidget {
  final Uint8List? photoBytes;
  final String? photoPath;
  final String? photoAsset;
  final VoidCallback onTap;

  const _PhotoPickerPlaceholder({
    required this.photoBytes,
    required this.photoPath,
    required this.photoAsset,
    required this.onTap,
  });

  bool get _hasPhoto =>
      photoBytes != null ||
      photoPath != null ||
      (photoAsset != null && photoAsset!.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: CustomPaint(
        painter: _DashedRectPainter(
          color: _hasPhoto ? AppColors.green : AppColors.photoBoxBorder,
          radius: 16,
          strokeWidth: 2,
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.pinkTint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              _hasPhoto
                  ? MedicineImage(
                      photoBytes: photoBytes,
                      photoPath: photoPath,
                      photoAsset: photoAsset,
                      width: 64,
                      height: 64,
                      radius: 32,
                    )
                  : _cameraCircle(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(_hasPhoto
                          ? 'add_med_photo_added'
                          : 'add_med_photo_title'),
                      style: AppTextStyles.subheading,
                    ),
                    Text(
                      context.tr(
                          _hasPhoto ? 'photo_change' : 'add_med_photo_sub'),
                      style: AppTextStyles.caption.copyWith(
                        color: _hasPhoto ? AppColors.primary : AppColors.muted,
                        fontWeight:
                            _hasPhoto ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cameraCircle() => Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.add_a_photo_outlined,
            color: AppColors.surface, size: 28),
      );
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const _DashedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dash = 7.0;
      const gap = 5.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color;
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
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.subheading)),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: onDecrement,
              icon: const Icon(Icons.remove_rounded),
              color: AppColors.primaryDark,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('$value', style: AppTextStyles.heading),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: onIncrement,
              icon: const Icon(Icons.add_rounded),
              color: AppColors.primaryDark,
            ),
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
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 39,
            height: 39,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.primary : AppColors.surface,
              border: Border.all(
                color: active ? AppColors.primary : AppColors.line,
              ),
            ),
            child: Text(
              context.tr(keys[i]),
              style: AppTextStyles.caption.copyWith(
                color: active ? AppColors.surface : AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }),
    );
  }
}
