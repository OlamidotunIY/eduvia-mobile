import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Placeholder shown in tablet master-detail mode before a conversation is selected.
class MessagesEmptySelectionPane extends StatelessWidget {
  const MessagesEmptySelectionPane({super.key});

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.forum_outlined,
            size: 44,
            color: pallet.mutedForeground.withValues(alpha: 0.45),
          ),
          const SizedBox(height: 12),
          Text(
            'Select a conversation',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
