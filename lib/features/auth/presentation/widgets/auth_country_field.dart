import 'package:eduvia_mobile/core/common/widgets/eduvia_country_picker_field.dart';
import 'package:flutter/material.dart';

/// Searchable Country / Region selector matching `eduvia-web`'s signup combobox.
class AuthCountryField extends StatelessWidget {
  const AuthCountryField({
    super.key,
    required this.selectedCode,
    required this.onChanged,
    this.enabled = true,
  });

  final String selectedCode;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return EduviaCountryPickerField(
      selectedCode: selectedCode,
      onChanged: onChanged,
      enabled: enabled,
    );
  }
}
