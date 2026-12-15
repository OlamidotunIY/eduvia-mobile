import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/command_center/domain/entities/command_center_entities.dart';
import 'package:flutter/material.dart';

/// Live progress indicator showing active AI tool calls during SSE streaming.
class CommandCenterToolStatusPill extends StatelessWidget {
  const CommandCenterToolStatusPill({
    super.key,
    this.statusLabel,
    required this.tools,
  });

  final String? statusLabel;
  final List<String> tools;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: pallet.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tools.isNotEmpty
                  ? '${statusLabel ?? 'Running'} · ${tools.join(', ')}'
                  : (statusLabel ?? 'Working…'),
              style: TextStyle(
                fontSize: 12,
                color: pallet.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Human-in-the-loop approval card for AI tool proposals in Command Center.
class CommandCenterProposalCard extends StatelessWidget {
  const CommandCenterProposalCard({
    super.key,
    required this.proposal,
    required this.onApprove,
    required this.onDeny,
  });

  final AiProposal proposal;
  final VoidCallback onApprove;
  final VoidCallback onDeny;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final title = proposal.toolName
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pallet.primary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 18, color: pallet.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${proposal.riskLevel.toUpperCase()} RISK',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          if (proposal.humanSummary.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              proposal.humanSummary,
              style: TextStyle(fontSize: 12.5, color: pallet.mutedForeground),
            ),
          ],
          if (proposal.arguments.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in proposal.arguments.entries)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: pallet.surfaceSubtle.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entry.key}: ${entry.value}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: onDeny,
                child: const Text('Deny'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onApprove,
                child: const Text('Approve'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
