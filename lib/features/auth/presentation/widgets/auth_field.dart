import 'package:flutter/material.dart';

/// Labelled text field for auth forms (web `Field` + `FieldLabel` + `Input`):
/// uppercase label above, leading icon, and a show/hide toggle for passwords.
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    required this.prefixIcon,
    required this.validator,
    this.keyboardType,
    this.autofillHints,
    this.isObscureText = false,
    this.textInputAction,
    this.onFieldSubmitted,
    this.enabled = true,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final IconData prefixIcon;
  final String? Function(String? value) validator;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final bool isObscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  late bool _obscureText = widget.isObscureText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label.toUpperCase(), style: textTheme.labelMedium),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          autofillHints: widget.autofillHints,
          textInputAction: widget.textInputAction,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: widget.validator,
          onFieldSubmitted: widget.onFieldSubmitted,
          obscureText: _obscureText,
          obscuringCharacter: '•',
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: Icon(widget.prefixIcon, size: 18),
            suffixIcon: widget.isObscureText
                ? IconButton(
                    tooltip: _obscureText ? 'Show password' : 'Hide password',
                    onPressed: () =>
                        setState(() => _obscureText = !_obscureText),
                    icon: Icon(
                      _obscureText
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 18,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
