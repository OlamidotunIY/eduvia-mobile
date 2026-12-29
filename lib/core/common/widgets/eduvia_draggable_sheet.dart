/// Purpose: Shared draggable, scrollable modal bottom sheet matching Web rounded surface styling.
/// Responsibilities: Wraps showModalBottomSheet with DraggableScrollableSheet, drag handle, safe-area inset, and keyboard-aware bottom padding.
/// Non-responsibilities: Does not own form validation or submission logic.
/// Collaborators: BoardModals, RegisterChildSheet, ScheduleLessonSheet, NewChatSheet.
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

Future<T?> showEduviaDraggableSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext context, ScrollController controller)
      builder,
  double initialChildSize = 0.72,
  double minChildSize = 0.4,
  double maxChildSize = 0.95,
  bool expand = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.pallet.card,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
      side: BorderSide(color: context.pallet.border),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: DraggableScrollableSheet(
        expand: expand,
        initialChildSize: initialChildSize,
        minChildSize: minChildSize,
        maxChildSize: maxChildSize,
        builder: (sheetCtx, scrollController) =>
            builder(sheetCtx, scrollController),
      ),
    ),
  );
}
