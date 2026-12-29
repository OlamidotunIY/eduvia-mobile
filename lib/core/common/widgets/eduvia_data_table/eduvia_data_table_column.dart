/// Purpose: Column descriptor for EduviaDataTable.
/// Responsibilities: Declares column id, label, optional fixed/min flex weight, alignment, and cell builder.
/// Non-responsibilities: Performs no layout, pagination, or sorting state management.
/// Collaborators: EduviaDataTable, EduviaDataTableToolbar.
import 'package:flutter/widgets.dart';

class EduviaDataTableColumn<T> {
  const EduviaDataTableColumn({
    required this.id,
    required this.label,
    required this.cellBuilder,
    this.minWidth = 120,
    this.flex = 1,
    this.alignment = Alignment.centerLeft,
    this.canHide = true,
  });

  final String id;
  final String label;
  final Widget Function(BuildContext context, T item) cellBuilder;
  final double minWidth;
  final int flex;
  final Alignment alignment;
  final bool canHide;
}
