// screens\payment_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/doctors/doctors_cubit.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../l10n/strings.dart';
import '../models/consultation.dart';
import '../models/doctor.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_banner.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';
import 'consultation_chat_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Doctor doctor;

  const PaymentScreen({super.key, required this.doctor});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _holderController = TextEditingController(text: 'Nadia Test');
  final _cardController =
      TextEditingController(text: '0000 0000 0000 4242');
  final _expiryController = TextEditingController(text: '12/29');
  final _cvvController = TextEditingController(text: '000');

  bool _consentChecked = false;
  bool _isProcessing = false;
  Consultation? _createdConsultation;

  @override
  void dispose() {
    _holderController.dispose();
    _cardController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (!_consentChecked || _isProcessing) return;
    setState(() => _isProcessing = true);

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final patient = context.read<ProfilesCubit>().state.activeProfile;
    final consultation = await context
        .read<DoctorsCubit>()
        .startConsultation(widget.doctor.id, patient);
    if (!mounted) return;
    // Not saved (offline): the error SnackBar is shown, the user can retry.
    setState(() {
      _isProcessing = false;
      _createdConsultation = consultation;
    });
  }

  @override
  Widget build(BuildContext context) {
    final priceText = '${widget.doctor.consultationPrice.toInt()}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.tr('tele_pay_title'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoBanner(),
              const SizedBox(height: 16),

              SectionCard(
                title: widget.doctor.name,
                trailing: Text(
                  context.trArgs('tele_price_dzd', {'price': priceText}),
                  style: AppTextStyles.heading.copyWith(color: AppColors.green),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.doctor.specialty,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    Text(
                      context.trArgs('detail_for_profile', {
                        'name': context
                            .watch<ProfilesCubit>()
                            .state
                            .activeProfile
                            .name,
                      }),
                      style: AppTextStyles.subheading,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_createdConsultation != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.greenSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.green, size: 52),
                      const SizedBox(height: 10),
                      Text(
                        context.tr('tele_pay_success'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.heading
                            .copyWith(color: AppColors.textOnGreen),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: context.tr('tele_open_chat'),
                  icon: Icons.chat_rounded,
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConsultationChatScreen(
                          consultationId: _createdConsultation!.id,
                          asDoctor: false,
                        ),
                      ),
                    );
                  },
                ),
              ] else ...[
                SectionCard(
                  title: context.tr('tele_pay_subtitle'),
                  child: Column(
                    children: [
                      TextField(
                        controller: _holderController,
                        style: AppTextStyles.inputText,
                        decoration: InputDecoration(
                          labelText: context.tr('tele_card_holder'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _cardController,
                        style: AppTextStyles.inputText,
                        decoration: InputDecoration(
                          labelText: context.tr('tele_card_number'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _expiryController,
                              style: AppTextStyles.inputText,
                              decoration: InputDecoration(
                                labelText: context.tr('tele_card_expiry'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _cvvController,
                              style: AppTextStyles.inputText,
                              decoration: InputDecoration(
                                labelText: context.tr('tele_card_cvv'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                InkWell(
                  onTap: () =>
                      setState(() => _consentChecked = !_consentChecked),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.pinkSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _consentChecked,
                          activeColor: AppColors.primary,
                          onChanged: (v) =>
                              setState(() => _consentChecked = v ?? false),
                        ),
                        Expanded(
                          child: Text(
                            context.tr('tele_consent_share'),
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.textOnPinkDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                if (_isProcessing)
                  const Center(child: CircularProgressIndicator())
                else
                  PrimaryButton(
                    label:
                        context.trArgs('tele_pay_btn', {'price': priceText}),
                    icon: Icons.lock_outline_rounded,
                    onPressed: _consentChecked ? _pay : null,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
