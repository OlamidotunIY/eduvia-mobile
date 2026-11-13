import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';

/// Role-aware Lesson Plan view & editor.
///
/// Teachers can edit objectives, topics, private teaching notes, and homework.
/// Students and parents view only non-private objectives, topics, and homework.
class BoardPlanSection extends StatefulWidget {
  const BoardPlanSection({
    super.key,
    required this.plan,
    required this.canEdit,
    required this.isSubmitting,
    required this.onSavePlan,
    required this.onCompletePlan,
  });

  final LessonPlan plan;
  final bool canEdit;
  final bool isSubmitting;
  final void Function({
    required List<String> learningObjectives,
    required List<String> topicsCovered,
    String? teachingNotes,
    String? homeworkDescription,
  })
  onSavePlan;
  final VoidCallback onCompletePlan;

  @override
  State<BoardPlanSection> createState() => _BoardPlanSectionState();
}

class _BoardPlanSectionState extends State<BoardPlanSection> {
  late final TextEditingController _objectivesCtrl;
  late final TextEditingController _topicsCtrl;
  late final TextEditingController _teacherNotesCtrl;
  late final TextEditingController _homeworkCtrl;

  @override
  void initState() {
    super.initState();
    _objectivesCtrl = TextEditingController(
      text: widget.plan.learningObjectives.join('\n'),
    );
    _topicsCtrl = TextEditingController(
      text: widget.plan.topicsCovered.join('\n'),
    );
    _teacherNotesCtrl = TextEditingController(
      text: widget.plan.teachingNotes ?? '',
    );
    _homeworkCtrl = TextEditingController(
      text: widget.plan.homeworkDescription ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant BoardPlanSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plan != widget.plan) {
      _objectivesCtrl.text = widget.plan.learningObjectives.join('\n');
      _topicsCtrl.text = widget.plan.topicsCovered.join('\n');
      _teacherNotesCtrl.text = widget.plan.teachingNotes ?? '';
      _homeworkCtrl.text = widget.plan.homeworkDescription ?? '';
    }
  }

  @override
  void dispose() {
    _objectivesCtrl.dispose();
    _topicsCtrl.dispose();
    _teacherNotesCtrl.dispose();
    _homeworkCtrl.dispose();
    super.dispose();
  }

  List<String> _splitLines(String raw) => raw
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  @override
  Widget build(BuildContext context) {
    if (!widget.canEdit) {
      return _ReadOnlyPlanView(plan: widget.plan);
    }

    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Row(
          children: [
            const Expanded(
              child: EduviaSectionHeader(title: 'Lesson plan'),
            ),
            const SizedBox(width: 8),
            EduviaBadge(
              label: widget.plan.isCompleted ? 'Completed' : 'Draft',
              variant: widget.plan.isCompleted
                  ? EduviaBadgeVariant.primarySoft
                  : EduviaBadgeVariant.outline,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Learning objectives (one per line)'.toUpperCase(),
          style: textTheme.labelMedium,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _objectivesCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'e.g. Solve linear equations with two steps',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Topics covered (one per line)'.toUpperCase(),
          style: textTheme.labelMedium,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _topicsCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'e.g. Balancing equations\nWord problems',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Private teaching notes (teacher only)'.toUpperCase(),
          style: textTheme.labelMedium,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _teacherNotesCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Notes visible only to teachers...',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Homework description'.toUpperCase(),
          style: textTheme.labelMedium,
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _homeworkCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Homework instructions for students & parents...',
          ),
        ),
        const SizedBox(height: 20),
        EduviaButton(
          label: 'Save Plan',
          loadingLabel: 'Saving plan...',
          isLoading: widget.isSubmitting,
          onPressed: () {
            widget.onSavePlan(
              learningObjectives: _splitLines(_objectivesCtrl.text),
              topicsCovered: _splitLines(_topicsCtrl.text),
              teachingNotes: _teacherNotesCtrl.text.trim().isEmpty
                  ? null
                  : _teacherNotesCtrl.text.trim(),
              homeworkDescription: _homeworkCtrl.text.trim().isEmpty
                  ? null
                  : _homeworkCtrl.text.trim(),
            );
          },
        ),
        if (!widget.plan.isCompleted) ...[
          const SizedBox(height: 10),
          EduviaButton(
            label: 'Mark Plan Complete',
            variant: EduviaButtonVariant.outline,
            isLoading: widget.isSubmitting,
            onPressed: widget.onCompletePlan,
          ),
        ],
      ],
    );
  }
}

class _ReadOnlyPlanView extends StatelessWidget {
  const _ReadOnlyPlanView({required this.plan});

  final LessonPlan plan;

  @override
  Widget build(BuildContext context) {
    final hasAny =
        plan.learningObjectives.isNotEmpty ||
        plan.topicsCovered.isNotEmpty ||
        (plan.homeworkDescription?.isNotEmpty ?? false);

    if (!hasAny) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: EduviaEmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Lesson plan not shared yet',
          description:
              'Learning objectives, covered topics, and homework will appear here once added by the teacher.',
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        if (plan.learningObjectives.isNotEmpty) ...[
          _BulletCard(
            title: 'Learning objectives',
            icon: Icons.flag_outlined,
            items: plan.learningObjectives,
          ),
          const SizedBox(height: 12),
        ],
        if (plan.topicsCovered.isNotEmpty) ...[
          _BulletCard(
            title: 'Topics covered',
            icon: Icons.topic_outlined,
            items: plan.topicsCovered,
          ),
          const SizedBox(height: 12),
        ],
        if (plan.homeworkDescription != null &&
            plan.homeworkDescription!.isNotEmpty)
          EduviaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Homework',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  plan.homeworkDescription!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BulletCard extends StatelessWidget {
  const _BulletCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: pallet.primary),
              const SizedBox(width: 8),
              Text(title, style: textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: textTheme.bodyMedium),
                  Expanded(child: Text(item, style: textTheme.bodyMedium)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
