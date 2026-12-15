import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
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

  static const _suggestions = [
    (
      icon: Icons.event_note_rounded,
      title: 'Today’s schedule',
      prompt: 'Show my upcoming lessons for today',
    ),
    (
      icon: Icons.add_business_rounded,
      title: 'Create classroom',
      prompt: 'Create a new 1-on-1 Mathematics classroom',
    ),
    (
      icon: Icons.school_outlined,
      title: 'Active classes',
      prompt: 'List all my active classrooms',
    ),
    (
      icon: Icons.menu_book_rounded,
      title: 'Lesson planning',
      prompt: 'Help me prepare a lesson plan for Grade 10 Algebra',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: pallet.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: pallet.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 26,
                  color: pallet.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'How can I help, $firstName?',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Manage classrooms, schedule lessons, draft plans, or inspect student progress.',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.85,
                children: [
                  for (final item in _suggestions)
                    InkWell(
                      onTap: () => onSelectPrompt(item.prompt),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: pallet.card,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: pallet.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  item.icon,
                                  size: 16,
                                  color: pallet.primary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.prompt,
                              style: textTheme.bodySmall?.copyWith(
                                color: pallet.mutedForeground,
                                fontSize: 11.5,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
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
