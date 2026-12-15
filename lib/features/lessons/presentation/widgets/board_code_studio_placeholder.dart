import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Web-parity Code Studio placeholder workspace, ready to plug into the
/// upcoming shared Web + Mobile Code Studio execution engine.
class BoardCodeStudioPlaceholder extends StatelessWidget {
  const BoardCodeStudioPlaceholder({
    super.key,
    required this.workspaceLabel,
    this.onSwitchToBoard,
  });

  final String workspaceLabel;
  final VoidCallback? onSwitchToBoard;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      color: const Color(0xFF0D1117),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top bar mimicking web's CodeStudioWorkspace header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF161B22),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.code_rounded,
                      size: 15,
                      color: pallet.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Code Studio · $workspaceLabel',
                      style: textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (onSwitchToBoard != null)
                TextButton.icon(
                  onPressed: onSwitchToBoard,
                  icon: const Icon(Icons.draw_rounded, size: 15),
                  label: const Text('Back to Board'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white70,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: pallet.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.terminal_rounded,
                        size: 28,
                        color: pallet.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Collaborative Code Studio',
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Shared live coding workspace powered by Eduvia’s unified execution engine. Multi-file editing, live terminal, and instant runner will connect here.',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white60,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
