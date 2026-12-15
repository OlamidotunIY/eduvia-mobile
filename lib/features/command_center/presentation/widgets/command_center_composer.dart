import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/command_center/domain/entities/command_center_entities.dart';
import 'package:flutter/material.dart';

/// Prompt composer bar for Command Center with effort selector and Stop/Send toggle.
class CommandCenterComposer extends StatelessWidget {
  const CommandCenterComposer({
    super.key,
    required this.controller,
    required this.effort,
    required this.isGenerating,
    required this.onEffortChanged,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final AiEffort effort;
  final bool isGenerating;
  final ValueChanged<AiEffort> onEffortChanged;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: pallet.card,
        border: Border(top: BorderSide(color: pallet.surfaceSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            minLines: 1,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: 'Ask or instruct Eduvia AI...',
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              PopupMenuButton<AiEffort>(
                initialValue: effort,
                onSelected: onEffortChanged,
                itemBuilder: (_) => [
                  for (final e in AiEffort.values)
                    PopupMenuItem(value: e, child: Text('${e.label} effort')),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: pallet.surfaceSubtle.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        effort.label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (isGenerating)
                IconButton.filled(
                  tooltip: 'Stop & edit prompt',
                  onPressed: onStop,
                  style: IconButton.styleFrom(
                    backgroundColor: pallet.foreground,
                    foregroundColor: pallet.card,
                  ),
                  icon: const Icon(Icons.stop_rounded, size: 18),
                )
              else
                IconButton.filled(
                  tooltip: 'Send',
                  onPressed: onSend,
                  icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
