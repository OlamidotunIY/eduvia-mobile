import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Outlined text field mirroring `eduvia-web`'s academy setup inputs.
class OnboardingTextField extends StatelessWidget {
  const OnboardingTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: maxLines > 1 && keyboardType == TextInputType.text
              ? TextInputType.multiline
              : keyboardType,
          textInputAction: textInputAction,
          maxLines: maxLines,
          enabled: enabled,
          onChanged: onChanged,
          style: textTheme.bodyMedium?.copyWith(color: pallet.foreground),
          decoration: InputDecoration(
            hintText: hintText,
          ).applyDefaults(context.inputStyles.outlined),
        ),
      ],
    );
  }
}
