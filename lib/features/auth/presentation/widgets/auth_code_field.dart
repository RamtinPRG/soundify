import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/typography.dart';

/// Normalize only decimal digits with the same value. Do not coerce letters
/// or parse codes as integers (leading zeros are meaningful).
String normalizeAuthDigits(String value) =>
    value.replaceAllMapped(RegExp(r'[۰-۹٠-٩]'), (match) {
      final rune = match[0]!.codeUnitAt(0);
      final base = rune >= 0x06F0 ? 0x06F0 : 0x0660;
      return (rune - base).toString();
    });

class AuthDigitFormatter extends TextInputFormatter {
  const AuthDigitFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: normalizeAuthDigits(newValue.text));
}

String? validateAuthCode(String? value) =>
    RegExp(r'^[0-9]{6}$').hasMatch(value ?? '') ? null : 'کد باید ۶ رقم باشد';

/// One real editable field supports paste, accessibility and keyboard
/// autofill without maintaining six independent focus nodes.
class AuthCodeField extends StatelessWidget {
  const AuthCodeField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.label,
    this.onSubmit,
  });

  final TextEditingController controller;
  final bool enabled;
  final String label;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: onSubmit == null
          ? TextInputAction.next
          : TextInputAction.done,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      style: SoundifyTypography.titleLarge.copyWith(letterSpacing: 2),
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: const [AutofillHints.oneTimeCode],
      maxLength: 6,
      inputFormatters: [
        const AuthDigitFormatter(),
        FilteringTextInputFormatter.digitsOnly,
      ],
      onFieldSubmitted: onSubmit == null ? null : (_) => onSubmit!(),
      decoration: InputDecoration(
        labelText: label,
        hintText: '000000',
        helperText: 'کد ۶ رقمی',
        counterText: '',
      ),
      validator: validateAuthCode,
    );
  }
}
