import 'package:eduvia_mobile/core/common/entities/lesson.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Sheet allowing teachers to import sections & questions from an earlier
/// lesson in the same classroom (`eduvia-web` Import from Another Lesson).
class ImportFromLessonSheet extends StatelessWidget {
  const ImportFromLessonSheet({
    super.key,
    required this.lessons,
    required this.currentLessonId,
    required this.isLoading,
    required this.onSelectLesson,
  });

  final List<Lesson> lessons;
  final String currentLessonId;
  final bool isLoading;
  final void Function(String sourceLessonId) onSelectLesson;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final candidates = lessons
        .where((l) => l.id != currentLessonId)
        .toList(growable: false);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Import from another lesson',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: Loader()),
              )
            else if (candidates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No other lessons in this classroom yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final lesson = candidates[idx];
                    final dt = lesson.scheduledAt.toLocal();
                    final label =
                        '${dt.day}/${dt.month}/${dt.year} · ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide(color: pallet.border),
                      ),
                      leading: Icon(
                        Icons.library_books_outlined,
                        color: pallet.primary,
                      ),
                      title: Text(
                        'Lesson · $label',
                        style: theme.textTheme.labelLarge,
                      ),
                      subtitle: Text(
                        '${lesson.durationMins} mins · ${lesson.status.label}',
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.download_rounded, size: 18),
                      onTap: () {
                        Navigator.of(context).pop();
                        onSelectLesson(lesson.id);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
