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
import 'doctor_register_screen.dart';

class DoctorLoginScreen extends StatefulWidget {
  const DoctorLoginScreen({super.key});

  @override
  State<DoctorLoginScreen> createState() => _DoctorLoginScreenState();
}

class _DoctorLoginScreenState extends State<DoctorLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorKey;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().loginDoctor(
      _emailController.text,
      _passwordController.text,
    );
  }

  // Signed in: open the doctor home. Failed: show the error under the form.
  // Only when this screen is on top (the register screen listens too).
  void _onAuthChanged(BuildContext context, AuthState auth) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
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
      listenWhen: (prev, curr) => prev.attempt != curr.attempt,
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
              DemoBanner(extraText: context.tr('doc_demo_verification')),
              const SizedBox(height: 18),

              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.tr('doc_email_label'),
                      style: AppTextStyles.subheading,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      style: AppTextStyles.inputText,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: InputDecoration(
                        hintText: context.tr('doc_email_label'),
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('doc_password_label'),
                      style: AppTextStyles.subheading,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordController,
                      style: AppTextStyles.inputText,
                      obscureText: true,
                      onSubmitted: (_) => _signIn(),
                      decoration: InputDecoration(
                        hintText: context.tr('doc_password_label'),
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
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

              // Disabled while the request is running.
              BlocSelector<AuthCubit, AuthState, bool>(
                selector: (auth) => auth.busy,
                builder: (context, busy) => PrimaryButton(
                  label: context.tr('doc_signin_btn'),
                  icon: Icons.login_rounded,
                  onPressed: busy ? null : _signIn,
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
                      context.tr('doc_first_time_title'),
                      style: AppTextStyles.subheading.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('doc_first_time_body'),
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DoctorRegisterScreen(),
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(Icons.verified_user_outlined),
                      label: Text(
                        context.tr('doc_create_account'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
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
