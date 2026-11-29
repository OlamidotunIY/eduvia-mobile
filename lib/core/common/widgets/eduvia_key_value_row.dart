import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Label-value pair entry for [EduviaKeyValueCard].
class EduviaKeyValueItem {
  const EduviaKeyValueItem({required this.label, required this.value});

  final String label;
  final String value;
}

/// Reusable two-column metadata row for lesson, classroom, and profile details.
class EduviaKeyValueRow extends StatelessWidget {
  const EduviaKeyValueRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(color: pallet.mutedForeground),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}

/// Reusable [EduviaCard] presenting key-value metadata rows with dividers.
class EduviaKeyValueCard extends StatelessWidget {
  const EduviaKeyValueCard({
    super.key,
    required this.items,
    this.borderless = false,
  });

  final List<EduviaKeyValueItem> items;
  final bool borderless;

  @override
  Widget build(BuildContext context) {
    return EduviaCard(
      borderless: borderless,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            EduviaKeyValueRow(label: items[i].label, value: items[i].value),
          ],
        ],
      ),
    );
  }
}
