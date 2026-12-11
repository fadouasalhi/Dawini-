// screens\doctor_account_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth/auth_cubit.dart';
import '../cubits/doctors/doctors_cubit.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';
import 'language_screen.dart';

class DoctorAccountScreen extends StatefulWidget {
  const DoctorAccountScreen({super.key});

  @override
  State<DoctorAccountScreen> createState() => _DoctorAccountScreenState();
}

class _DoctorAccountScreenState extends State<DoctorAccountScreen> {
  late final TextEditingController _specialtyCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _langsCtrl;
  late bool _isAvailable;

  @override
  void initState() {
    super.initState();
    // Read once to fill the form, the screen edits its own copy.
    final doctorId = context.read<AuthCubit>().state.doctorId;
    final doc = context.read<DoctorsCubit>().state.doctorById(doctorId);
    _specialtyCtrl = TextEditingController(text: doc?.specialty ?? '');
    _bioCtrl = TextEditingController(text: doc?.bio ?? '');
    _priceCtrl = TextEditingController(
        text: doc != null ? '${doc.consultationPrice.toInt()}' : '2000');
    _langsCtrl =
        TextEditingController(text: doc?.languages.join(', ') ?? '');
    _isAvailable = doc?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _specialtyCtrl.dispose();
    _bioCtrl.dispose();
    _priceCtrl.dispose();
    _langsCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final price = double.tryParse(_priceCtrl.text.trim());
    final langs = _langsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final doctorId = context.read<AuthCubit>().state.doctorId;
    if (doctorId == null) return;
    context.read<DoctorsCubit>().updateDoctorProfile(
          doctorId,
          specialty: _specialtyCtrl.text.trim(),
          bio: _bioCtrl.text.trim(),
          consultationPrice: price,
          languages: langs.isEmpty ? null : langs,
          isAvailable: _isAvailable,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('save'))),
    );
    Navigator.pop(context);
  }

  void _logout() {
    context.read<AuthCubit>().logoutDoctor();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LanguageScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('doc_account_title'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.tr('doc_specialty'),
                        style: AppTextStyles.subheading),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _specialtyCtrl,
                      style: AppTextStyles.inputText,
                    ),
                    const SizedBox(height: 14),
                    Text(context.tr('tele_about'),
                        style: AppTextStyles.subheading),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _bioCtrl,
                      style: AppTextStyles.inputText,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                    Text(context.tr('doc_price'),
                        style: AppTextStyles.subheading),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _priceCtrl,
                      style: AppTextStyles.inputText,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 14),
                    Text(context.tr('doc_languages_label'),
                        style: AppTextStyles.subheading),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _langsCtrl,
                      style: AppTextStyles.inputText,
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      value: _isAvailable,
                      onChanged: (v) => setState(() => _isAvailable = v),
                      activeThumbColor: AppColors.green,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.tr('doc_availability'),
                        style: AppTextStyles.subheading,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: context.tr('save'),
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded),
                label: Text(context.tr('doc_logout')),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.red,
                  side: const BorderSide(
                      color: AppColors.deleteBorder, width: 1.5),
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
