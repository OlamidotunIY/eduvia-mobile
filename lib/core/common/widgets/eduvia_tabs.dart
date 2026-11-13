import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Descriptor for a single tab in [EduviaTabBar].
class EduviaTabItem {
  const EduviaTabItem({required this.label, this.badgeCount});

  final String label;
  final int? badgeCount;
}

/// Reusable underline tab strip preserving the clean native Flutter tab aesthetic
/// with theme tokens and optional count badges.
///
/// Works seamlessly inside a [DefaultTabController] or with an explicit
/// [controller].
class EduviaTabBar extends StatelessWidget {
  const EduviaTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.margin = EdgeInsets.zero,
  });

  final List<EduviaTabItem> tabs;
  final TabController? controller;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: pallet.background,
        border: Border(bottom: BorderSide(color: pallet.border)),
      ),
      child: TabBar(
        controller: controller,
        dividerColor: AppPallet.transparent,
        indicatorColor: pallet.primary,
        indicatorWeight: 2.5,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: pallet.foreground,
        unselectedLabelColor: pallet.mutedForeground,
        labelStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: textTheme.labelLarge,
        tabs: tabs
            .map(
              (item) => Tab(
                height: 44,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        item.label,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    if (item.badgeCount != null && item.badgeCount! > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: pallet.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${item.badgeCount}',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: pallet.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

/// Option descriptor for [EduviaChipGroup].
class EduviaChipOption<T> {
  const EduviaChipOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Reusable selectable pill-chip strip for filters and mode selectors.
class EduviaChipGroup<T> extends StatelessWidget {
  const EduviaChipGroup({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    this.scrollable = true,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 6),
    this.disabled = false,
  });

  final List<EduviaChipOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final bool scrollable;
  final EdgeInsetsGeometry padding;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    Widget buildChip(EduviaChipOption<T> option) {
      final selected = option.value == selectedValue;
      return ChoiceChip(
        label: Text(
          option.label,
          style: textTheme.labelMedium?.copyWith(
            color: selected ? pallet.primary : pallet.foreground,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
        selected: selected,
        showCheckmark: false,
        backgroundColor: pallet.card,
        selectedColor: pallet.primary.withValues(alpha: 0.12),
        side: BorderSide(color: selected ? pallet.primary : pallet.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        onSelected: disabled ? null : (_) => onSelected(option.value),
      );
    }

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          children: options
              .map(
                (option) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: buildChip(option),
                ),
              )
              .toList(),
        ),
      );
    }

    return Padding(
      padding: padding,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: options.map(buildChip).toList(),
      ),
    );
  }
}
