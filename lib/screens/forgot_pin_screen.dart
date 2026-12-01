import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import 'package:gym/auth/auth_provider.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';
import 'package:gym/widgets/gym_ui.dart';

class ForgotPinScreen extends StatefulWidget {
  const ForgotPinScreen({super.key});

  @override
  State<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends State<ForgotPinScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  final _resetKey = GlobalKey<FormBuilderState>();
  String? _securityQuestion;
  bool _isLoading = true;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _loadSecurityQuestion();
  }

  Future<void> _loadSecurityQuestion() async {
    final provider = Provider.of<AuthProvider>(context, listen: false);
    final question = await provider.getSecurityQuestion();
    if (!mounted) return;
    setState(() {
      _securityQuestion = question;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset PIN')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _isVerified ? _buildResetForm() : _buildVerifyForm(),
                ),
              ),
            ),
    );
  }

  Widget _buildVerifyForm() {
    if (_securityQuestion == null) {
      return const GymEmptyState(
        gymIcon: GymIconName.lock,
        title: 'No recovery question set',
        message: 'A security question was not configured during setup.',
      );
    }

    return GymCard(
      padding: const EdgeInsets.all(20),
      child: FormBuilder(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Security question',
              style: AppTheme.bodyStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.slate,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _securityQuestion!,
              style: AppTheme.displayStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            FormBuilderTextField(
              name: 'answer',
              decoration: const InputDecoration(
                labelText: 'Your answer',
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
              validator: (val) =>
                  val == null || val.trim().isEmpty ? 'Enter your answer' : null,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState?.saveAndValidate() ?? false) {
                  final answer = _formKey.currentState!.value['answer'];
                  final isValid =
                      await Provider.of<AuthProvider>(context, listen: false)
                          .recoverAccount(answer);

                  if (!mounted) return;
                  if (isValid) {
                    setState(() => _isVerified = true);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Incorrect answer. Try again.'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Verify answer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResetForm() {
    return GymCard(
      padding: const EdgeInsets.all(20),
      child: FormBuilder(
        key: _resetKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: GymIcon(
                    GymIconName.lock,
                    color: AppColors.positive,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Identity verified',
                        style: AppTheme.displayStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Choose a new 4-digit PIN for the desk.',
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
            const SizedBox(height: 20),
            FormBuilderTextField(
              name: 'new_pin',
              decoration: const InputDecoration(
                labelText: 'New 4-digit PIN',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(13),
                  child: GymIcon(
                    GymIconName.lock,
                    size: 18,
                    color: AppColors.slate,
                  ),
                ),
                prefixIconConstraints:
                    BoxConstraints(minWidth: 44, minHeight: 44),
              ),
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              validator: (val) {
                if (val == null || val.length != 4) {
                  return 'Enter 4 digits';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (_resetKey.currentState?.saveAndValidate() ?? false) {
                  final newPin = _resetKey.currentState!.value['new_pin'];
                  await Provider.of<AuthProvider>(context, listen: false)
                      .setPin(newPin);

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('PIN updated.')),
                    );
                    Navigator.pop(context);
                  }
                }
              },
              child: const Text('Save new PIN'),
            ),
          ],
        ),
      ),
    );
  }
}
