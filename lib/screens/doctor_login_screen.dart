// screens\doctor_login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth/auth_cubit.dart';
import '../cubits/auth/auth_state.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_banner.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';
import 'doctor_home_screen.dart';

class DoctorLoginScreen extends StatefulWidget {
  const DoctorLoginScreen({super.key});

  @override
  State<DoctorLoginScreen> createState() => _DoctorLoginScreenState();
}

class _DoctorLoginScreenState extends State<DoctorLoginScreen> {
  final _licenseController = TextEditingController(text: 'DZ-DOC-1001');
  final _codeController = TextEditingController(text: '123456');
  String? _errorKey;

  @override
  void dispose() {
    _licenseController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _signIn() {
    context
        .read<AuthCubit>()
        .loginDoctor(_licenseController.text, _codeController.text);
  }

  // Signed in: open the doctor home. Failed: show the error under the form.
  void _onAuthChanged(BuildContext context, AuthState auth) {
    if (auth.isDoctor) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DoctorHomeScreen()),
        (_) => false,
      );
    } else {
      setState(() => _errorKey = auth.errorKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: _onAuthChanged,
      child: _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('doc_login_title'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DemoBanner(extraText: context.tr('doc_demo_creds')),
              const SizedBox(height: 18),

              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.tr('doc_license_label'),
                        style: AppTextStyles.subheading),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _licenseController,
                      style: AppTextStyles.inputText,
                      decoration: InputDecoration(
                        hintText: context.tr('doc_license_label'),
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(context.tr('doc_code_label'),
                        style: AppTextStyles.subheading),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _codeController,
                      style: AppTextStyles.inputText,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: context.tr('doc_code_label'),
                        prefixIcon: const Icon(Icons.pin_outlined),
                      ),
                    ),
                    if (_errorKey != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        context.tr(_errorKey!),
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              PrimaryButton(
                label: context.tr('doc_verify_btn'),
                icon: Icons.verified_user_outlined,
                onPressed: _signIn,
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('doc_reg_title'),
                      style: AppTextStyles.subheading
                          .copyWith(color: AppColors.primaryDark),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('doc_reg_body'),
                      style: AppTextStyles.body
                          .copyWith(color: AppColors.primaryDark),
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
}
