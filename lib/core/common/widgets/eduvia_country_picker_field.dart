import 'package:eduvia_mobile/core/common/data/countries.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Shared searchable Country / Region selector matching `eduvia-web`'s combobox.
class EduviaCountryPickerField extends StatelessWidget {
  const EduviaCountryPickerField({
    super.key,
    required this.selectedCode,
    required this.onChanged,
    this.label = 'Country / Region',
    this.enabled = true,
  });

  final String selectedCode;
  final ValueChanged<String> onChanged;
  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final selected = findCountryByCode(selectedCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: 8),
        InkWell(
          onTap: enabled ? () => _openCountryPicker(context) : null,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: enabled
                  ? pallet.card
                  : pallet.muted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: pallet.border),
            ),
            child: Row(
              children: [
                Text(
                  selected.flagEmoji,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selected.name,
                    style: textTheme.bodyMedium?.copyWith(
                      color: enabled
                          ? pallet.foreground
                          : pallet.mutedForeground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.unfold_more_rounded,
                  size: 18,
                  color: pallet.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openCountryPicker(BuildContext context) async {
    final picked = await showModalBottomSheet<CountryOption>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CountryPickerSheet(selectedCode: selectedCode),
    );
    if (picked != null) {
      onChanged(picked.code);
    }
  }
}

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet({required this.selectedCode});

  final String selectedCode;

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final normalized = _query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? kCountryOptions
        : kCountryOptions
            .where(
              (c) =>
                  c.name.toLowerCase().contains(normalized) ||
                  c.code.toLowerCase().contains(normalized),
            )
            .toList(growable: false);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.72,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Select country or region',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search country…',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No country found.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final country = filtered[index];
                      final isSelected =
                          country.code == widget.selectedCode.toUpperCase();
                      return ListTile(
                        leading: Text(
                          country.flagEmoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                        title: Text(
                          country.name,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check_rounded, color: pallet.primary)
                            : null,
                        onTap: () => Navigator.of(context).pop(country),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
