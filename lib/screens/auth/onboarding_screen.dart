import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym/auth/auth_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';
import 'package:gym/widgets/pin_input_field.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _answerController = TextEditingController();

  String _pin = '';
  String _confirmPin = '';
  String? _errorText;
  bool _isSaving = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    _questionController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _setPin() async {
    setState(() => _errorText = null);

    if (_pin.length != 4 || _confirmPin.length != 4) {
      setState(() => _errorText = 'Enter a 4-digit PIN and confirm it.');
      return;
    }
    if (_pin != _confirmPin) {
      setState(() => _errorText = 'PINs do not match. Re-enter to confirm.');
      return;
    }
    if (_questionController.text.trim().isEmpty ||
        _answerController.text.trim().isEmpty) {
      setState(() =>
          _errorText = 'Add a recovery question and answer to finish setup.');
      return;
    }

    setState(() => _isSaving = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.setPin(
      _pin,
      question: _questionController.text.trim(),
      answer: _answerController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Desk PIN saved.')),
      );
    } else {
      setState(() => _errorText = 'Could not save PIN. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.obsidian,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const GymIcon(
                          GymIconName.barbell,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Jay's Fitness",
                              style: AppTheme.displayStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Set up front-desk security',
                              style: AppTheme.bodyStyle(
                                fontSize: 13,
                                color: AppColors.slate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // PIN Card
                  GymCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create your 4-digit PIN',
                          style: AppTheme.displayStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Used to unlock the app at the front desk.',
                          style: AppTheme.bodyStyle(
                            fontSize: 13,
                            color: AppColors.slate,
                          ),
                        ),
                        const SizedBox(height: 18),
                        PinInputField(
                          length: 4,
                          controller: _pinController,
                          onChanged: (val) => setState(() {
                            _pin = val;
                            _errorText = null;
                          }),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Confirm PIN',
                          style: AppTheme.bodyStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.slate,
                          ),
                        ),
                        const SizedBox(height: 10),
                        PinInputField(
                          length: 4,
                          controller: _confirmPinController,
                          onChanged: (val) => setState(() {
                            _confirmPin = val;
                            _errorText = null;
                          }),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Recovery Card
                  GymCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account recovery',
                          style: AppTheme.displayStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Used to reset your PIN if you forget it.',
                          style: AppTheme.bodyStyle(
                            fontSize: 13,
                            color: AppColors.slate,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _questionController,
                          decoration: const InputDecoration(
                            labelText: 'Security question',
                            hintText: "e.g. What was your first pet's name?",
                            prefixIcon: Padding(
                              padding: EdgeInsets.all(13),
                              child: GymIcon(
                                GymIconName.help,
                                size: 18,
                                color: AppColors.slate,
                              ),
                            ),
                            prefixIconConstraints:
                                BoxConstraints(minWidth: 44, minHeight: 44),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _answerController,
                          decoration: const InputDecoration(
                            labelText: 'Answer',
                            prefixIcon: Padding(
                              padding: EdgeInsets.all(13),
                              child: GymIcon(
                                GymIconName.key,
                                size: 18,
                                color: AppColors.slate,
                              ),
                            ),
                            prefixIconConstraints:
                                BoxConstraints(minWidth: 44, minHeight: 44),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_errorText != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          const GymIcon(
                            GymIconName.info,
                            color: AppColors.danger,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorText!,
                              style: AppTheme.bodyStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _setPin,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save and continue'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
