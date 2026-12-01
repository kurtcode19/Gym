import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym/theme/app_theme.dart';

class PinInputField extends StatefulWidget {
  final int length;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final bool obscureText;
  final bool autoFocus;
  final Color activeColor;
  final Color inactiveColor;

  const PinInputField({
    super.key,
    this.length = 4,
    required this.onChanged,
    this.controller,
    this.obscureText = true,
    this.autoFocus = false,
    this.activeColor = AppColors.accent,
    this.inactiveColor = AppColors.border,
  });

  @override
  State<PinInputField> createState() => _PinInputFieldState();
}

class _PinInputFieldState extends State<PinInputField> {
  late List<FocusNode> _focusNodes;
  late List<TextEditingController> _textControllers;
  late List<bool> _hasFocus;
  bool _isSyncingExternal = false;

  @override
  void initState() {
    super.initState();
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
    _textControllers =
        List.generate(widget.length, (_) => TextEditingController());
    _hasFocus = List.generate(widget.length, (_) => false);

    for (int i = 0; i < widget.length; i++) {
      _focusNodes[i].addListener(() {
        if (!mounted) return;
        setState(() {
          _hasFocus[i] = _focusNodes[i].hasFocus;
        });
      });
    }

    if (widget.controller != null) {
      _syncFromExternalController();
      widget.controller!.addListener(_onExternalControllerChanged);
    }
  }

  void _onExternalControllerChanged() {
    if (_isSyncingExternal || widget.controller == null) return;
    final externalText = widget.controller!.text;
    final currentText = _textControllers.map((c) => c.text).join();
    if (externalText != currentText) {
      _syncFromExternalController();
      if (externalText.isEmpty && mounted) {
        _focusNodes[0].requestFocus();
      }
      if (mounted) setState(() {});
    }
  }

  void _syncFromExternalController() {
    final text = widget.controller?.text ?? '';
    for (int i = 0; i < widget.length; i++) {
      _textControllers[i].text = i < text.length ? text[i] : '';
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onExternalControllerChanged);
    for (final node in _focusNodes) {
      node.dispose();
    }
    for (final controller in _textControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onKeyboardInput(String value, int index) {
    if (value.isEmpty) {
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
        _textControllers[index - 1].clear();
      }
    } else {
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
    setState(() {});
    _emitPin();
  }

  void _emitPin() {
    final currentPin = _textControllers.map((c) => c.text).join();
    if (widget.controller != null) {
      _isSyncingExternal = true;
      widget.controller!.text = currentPin;
      _isSyncingExternal = false;
    }
    widget.onChanged(currentPin);
  }

  Color _getBorderColor(int index) {
    if (_hasFocus[index]) return widget.activeColor;
    if (_textControllers[index].text.isNotEmpty) return AppColors.obsidian;
    return widget.inactiveColor;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.length, (index) {
        final isFilled = _textControllers[index].text.isNotEmpty;
        final isFocused = _hasFocus[index];

        return Padding(
          padding: EdgeInsets.only(right: index == widget.length - 1 ? 0 : 12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 58,
            height: 62,
            decoration: BoxDecoration(
              color: isFocused
                  ? AppColors.accentSoft.withValues(alpha: 0.45)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: _getBorderColor(index),
                width: isFocused ? 2 : (isFilled ? 1.5 : 1),
              ),
            ),
            child: Center(
              child: TextField(
                controller: _textControllers[index],
                focusNode: _focusNodes[index],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(1),
                ],
                obscureText: widget.obscureText,
                obscuringCharacter: '●',
                style: AppTheme.displayStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.obsidian,
                  tabular: true,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) => _onKeyboardInput(value, index),
                autofocus: widget.autoFocus && index == 0,
                cursorColor: widget.activeColor,
                cursorWidth: 1.5,
              ),
            ),
          ),
        );
      }),
    );
  }
}
