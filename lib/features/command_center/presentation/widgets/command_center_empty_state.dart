import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Welcome state shown when a new Command Center conversation has no messages yet.
class CommandCenterEmptyState extends StatelessWidget {
  const CommandCenterEmptyState({
    super.key,
    required this.firstName,
    required this.onSelectPrompt,
  });

  final String firstName;
  final ValueChanged<String> onSelectPrompt;

  static const _quickPrompts = [
    'Show my upcoming lessons for today',
    'Create a new 1-on-1 Mathematics classroom',
    'List all my active classrooms',
    'Help me prepare a lesson plan for Grade 10 Algebra',
  ];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: pallet.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 26,
                  color: pallet.primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Hello, $firstName',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Ask Eduvia AI to manage classrooms, schedule lessons, or plan curriculum.',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final prompt in _quickPrompts)
                    ActionChip(
                      label: Text(
                        prompt,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () => onSelectPrompt(prompt),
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
