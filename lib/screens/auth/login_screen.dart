import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:gym/auth/auth_provider.dart';
import 'package:gym/screens/forgot_pin_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/widgets/gym_icons.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  String? _errorText;
  bool _isChecking = false;

  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigitTap(String digit) {
    if (_isChecking || _pin.length >= 4) return;
    HapticFeedback.lightImpact();

    setState(() {
      _errorText = null;
      _pin += digit;
    });

    if (_pin.length == 4) {
      _verifyPin();
    }
  }

  void _onBackspace() {
    if (_isChecking || _pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _errorText = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _verifyPin() async {
    setState(() => _isChecking = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(_pin);

    if (!mounted) return;

    if (!success) {
      HapticFeedback.heavyImpact();
      _shakeController.forward(from: 0);
      setState(() {
        _errorText = 'Incorrect PIN. Try again.';
        _pin = '';
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.obsidian,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Club Emblem & Wordmark
                    Column(
                      children: [
                        const SizedBox(height: 18),
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.obsidianSoft,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.accentBright
                                  .withValues(alpha: 0.45),
                              width: 1,
                            ),
                          ),
                          child: const GymIcon(
                            GymIconName.barbell,
                            color: AppColors.accentBright,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          "Jay's Fitness",
                          style: AppTheme.displayStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Front desk access',
                          style: AppTheme.bodyStyle(
                            fontSize: 13.5,
                            color: const Color(0xFF9EA4AC),
                          ),
                        ),
                      ],
                    ),

                    // Brushed Bronze PIN Indicator Dots
                    Column(
                      children: [
                        AnimatedBuilder(
                          animation: _shakeController,
                          builder: (context, child) {
                            final offset = math.sin(
                                  _shakeController.value * math.pi * 4,
                                ) *
                                10 *
                                (1 - _shakeController.value);
                            return Transform.translate(
                              offset: Offset(offset, 0),
                              child: child,
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(4, (index) {
                              final filled = index < _pin.length;
                              final hasError = _errorText != null;

                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 11),
                                width: filled ? 16 : 14,
                                height: filled ? 16 : 14,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: hasError
                                      ? const Color(0xFFE05263)
                                      : filled
                                          ? AppColors.accentBright
                                          : Colors.transparent,
                                  border: Border.all(
                                    color: hasError
                                        ? const Color(0xFFE05263)
                                        : filled
                                            ? AppColors.accentBright
                                            : const Color(0xFF454B54),
                                    width: 1.8,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 22,
                          child: _isChecking
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.accentBright,
                                  ),
                                )
                              : _errorText != null
                                  ? Text(
                                      _errorText!,
                                      style: AppTheme.bodyStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFFF0808E),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                        ),
                      ],
                    ),

                    // Sleek Matte Graphite Keypad
                    Column(
                      children: [
                        _buildKeyRow(['1', '2', '3']),
                        const SizedBox(height: 14),
                        _buildKeyRow(['4', '5', '6']),
                        const SizedBox(height: 14),
                        _buildKeyRow(['7', '8', '9']),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildActionKey(
                              label: 'Forgot',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ForgotPinScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildDigitKey('0'),
                            _buildIconKey(
                              icon: Icons.backspace_outlined,
                              onTap: _onBackspace,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map(_buildDigitKey).toList(),
    );
  }

  Widget _buildDigitKey(String digit) {
    return Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        color: AppColors.obsidianSoft,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.borderDark, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: () => _onDigitTap(digit),
          customBorder: const CircleBorder(),
          splashColor: AppColors.accentBright.withValues(alpha: 0.14),
          child: Center(
            child: Text(
              digit,
              style: AppTheme.displayStyle(
                fontSize: 25,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                tabular: true,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconKey({required IconData icon, required VoidCallback onTap}) {
    return SizedBox(
      width: 74,
      height: 74,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: Icon(icon, size: 22, color: const Color(0xFF9EA4AC)),
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey({required String label, required VoidCallback onTap}) {
    return SizedBox(
      width: 74,
      height: 74,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: Text(
              label,
              style: AppTheme.bodyStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.accentBright,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
