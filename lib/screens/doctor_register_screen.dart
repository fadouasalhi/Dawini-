// screens\doctor_register_screen.dart
// First time only: the doctor proves the license with its verification code
// and chooses the email and password used to sign in afterwards.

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

class DoctorRegisterScreen extends StatefulWidget {
  const DoctorRegisterScreen({super.key});

  @override
  State<DoctorRegisterScreen> createState() => _DoctorRegisterScreenState();
}

class _DoctorRegisterScreenState extends State<DoctorRegisterScreen> {
  final _licenseController = TextEditingController();
  final _codeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorKey;

  @override
  void dispose() {
    _licenseController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().registerDoctor(
      license: _licenseController.text,
      code: _codeController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _onAuthChanged(BuildContext context, AuthState auth) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (auth.isDoctor) {
      // Already approved: straight to the doctor home.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DoctorHomeScreen()),
        (_) => false,
      );
    } else if (auth.errorKey == 'doc_reg_pending') {
      // Account made but waiting for approval: back to sign in.
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('doc_reg_pending'))));
      Navigator.pop(context);
    } else {
      setState(() => _errorKey = auth.errorKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, curr) => prev.attempt != curr.attempt,
      listener: _onAuthChanged,
      child: _buildPage(context),
    );
  }

  Widget _field({
    required String labelKey,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscure = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr(labelKey), style: AppTextStyles.subheading),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: AppTextStyles.inputText,
          keyboardType: keyboardType,
          obscureText: obscure,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: context.tr(labelKey),
            prefixIcon: Icon(icon),
          ),
        ),
      ],
    );
  }

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('doc_create_account'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DemoBanner(extraText: context.tr('doc_register_demo')),
              const SizedBox(height: 18),

              SectionCard(
                title: context.tr('doc_register_step_license'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field(
                      labelKey: 'doc_license_label',
                      controller: _licenseController,
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 16),
                    _field(
                      labelKey: 'doc_code_label',
                      controller: _codeController,
                      icon: Icons.pin_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              SectionCard(
                title: context.tr('doc_register_step_account'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field(
                      labelKey: 'doc_email_label',
                      controller: _emailController,
                      icon: Icons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _field(
                      labelKey: 'doc_password_label',
                      controller: _passwordController,
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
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

              // Disabled while the request is running.
              BlocSelector<AuthCubit, AuthState, bool>(
                selector: (auth) => auth.busy,
                builder: (context, busy) => PrimaryButton(
                  label: context.tr('doc_register_btn'),
                  icon: Icons.verified_user_outlined,
                  onPressed: busy ? null : _register,
                ),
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
                      style: AppTextStyles.subheading.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('doc_reg_body'),
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.primaryDark,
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
}
