import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/command_center/domain/entities/command_center_entities.dart';
import 'package:flutter/material.dart';

/// Floating carded prompt composer for Command Center matching `eduvia-web`'s
/// `InputGroup` design: rounded surface, effort pill, context badge, and
/// reactive Send / Stop action button.
class CommandCenterComposer extends StatefulWidget {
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
  State<CommandCenterComposer> createState() => _CommandCenterComposerState();
}

class _CommandCenterComposerState extends State<CommandCenterComposer> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.trim().isNotEmpty;
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant CommandCenterComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      _hasText = widget.controller.text.trim().isNotEmpty;
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final next = widget.controller.text.trim().isNotEmpty;
    if (next != _hasText) setState(() => _hasText = next);
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          decoration: BoxDecoration(
            color: pallet.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: pallet.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: pallet.isDark ? 0.24 : 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: widget.controller,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Ask or instruct Eduvia AI…',
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  PopupMenuButton<AiEffort>(
                    initialValue: widget.effort,
                    onSelected: widget.onEffortChanged,
                    itemBuilder: (_) => [
                      for (final e in AiEffort.values)
                        PopupMenuItem(
                          value: e,
                          child: Text('${e.label} reasoning'),
                        ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: pallet.muted,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: pallet.border.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 13,
                            color: pallet.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.effort.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: pallet.foreground,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 15,
                            color: pallet.mutedForeground,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (widget.isGenerating)
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: IconButton.filled(
                        padding: EdgeInsets.zero,
                        tooltip: 'Stop & edit prompt',
                        onPressed: widget.onStop,
                        style: IconButton.styleFrom(
                          backgroundColor: pallet.foreground,
                          foregroundColor: pallet.card,
                        ),
                        icon: const Icon(Icons.stop_rounded, size: 18),
                      ),
                    )
                  else
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: IconButton.filled(
                        padding: EdgeInsets.zero,
                        tooltip: 'Send',
                        onPressed: _hasText ? widget.onSend : null,
                        style: IconButton.styleFrom(
                          backgroundColor: _hasText
                              ? pallet.primary
                              : pallet.muted,
                          foregroundColor: _hasText
                              ? pallet.primaryForeground
                              : pallet.mutedForeground,
                        ),
                        icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
