import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_plan_strand_guides.dart';
import 'package:flutter/material.dart';

/// Slide-over drawer / tablet side panel content for Lesson Plan (`eduvia-web`
/// `BoardPlanDrawerContent` parity).
class BoardPlanPanel extends StatefulWidget {
  const BoardPlanPanel({
    super.key,
    required this.plan,
    required this.isTeacher,
    required this.isSubmitting,
    required this.onClose,
    required this.onSave,
    required this.onComplete,
  });

  final LessonPlan plan;
  final bool isTeacher;
  final bool isSubmitting;
  final VoidCallback onClose;
  final void Function({
    required List<String> learningObjectives,
    required List<String> topicsCovered,
    String? homeworkDescription,
    String? teachingNotes,
  }) onSave;
  final VoidCallback onComplete;

  @override
  State<BoardPlanPanel> createState() => _BoardPlanPanelState();
}

class _BoardPlanPanelState extends State<BoardPlanPanel> {
  late final TextEditingController _objectivesCtrl;
  late final TextEditingController _topicsCtrl;
  late final TextEditingController _homeworkCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _objectivesCtrl = TextEditingController(
      text: widget.plan.learningObjectives.join('\n'),
    );
    _topicsCtrl = TextEditingController(
      text: widget.plan.topicsCovered.join('\n'),
    );
    _homeworkCtrl = TextEditingController(
      text: widget.plan.homeworkDescription ?? '',
    );
    _notesCtrl = TextEditingController(
      text: widget.plan.teachingNotes ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant BoardPlanPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plan != widget.plan) {
      _objectivesCtrl.text = widget.plan.learningObjectives.join('\n');
      _topicsCtrl.text = widget.plan.topicsCovered.join('\n');
      _homeworkCtrl.text = widget.plan.homeworkDescription ?? '';
      _notesCtrl.text = widget.plan.teachingNotes ?? '';
    }
  }

  @override
  void dispose() {
    _objectivesCtrl.dispose();
    _topicsCtrl.dispose();
    _homeworkCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  List<String> _splitLines(String raw) => raw
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final plan = widget.plan;

    return Material(
      color: pallet.card,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: pallet.border)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    size: 18,
                    color: pallet.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lesson Plan',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        EduviaBadge(
                          label: plan.isCompleted ? 'Completed' : 'In progress',
                          variant: plan.isCompleted
                              ? EduviaBadgeVariant.primarySoft
                              : EduviaBadgeVariant.secondary,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    tooltip: 'Close plan panel',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _PlanFieldSection(
                    title: 'Learning Objectives',
                    hint: 'One objective per line…',
                    emptyText: 'No learning objectives recorded.',
                    isTeacher: widget.isTeacher,
                    controller: _objectivesCtrl,
                    items: plan.learningObjectives,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 14),
                  _PlanFieldSection(
                    title: 'Topics Covered',
                    hint: 'One topic per line…',
                    emptyText: 'No topics listed yet.',
                    isTeacher: widget.isTeacher,
                    controller: _topicsCtrl,
                    items: plan.topicsCovered,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  _PlanTextSection(
                    title: 'Homework',
                    hint: 'Follow-up practice or reading…',
                    emptyText: 'No homework assigned yet.',
                    isTeacher: widget.isTeacher,
                    controller: _homeworkCtrl,
                    value: plan.homeworkDescription,
                    maxLines: 3,
                  ),
                  if (widget.isTeacher) ...[
                    const SizedBox(height: 14),
                    _PlanTextSection(
                      title: 'Teacher Notes (Private)',
                      hint: 'Private pacing cues and reminders…',
                      emptyText: 'No private notes.',
                      isTeacher: true,
                      controller: _notesCtrl,
                      value: plan.teachingNotes,
                      maxLines: 4,
                    ),
                  ],
                  StrandLessonGuidesSection(strandNodeIds: plan.topicsCovered),
                ],
              ),
            ),
            if (widget.isTeacher)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                decoration: BoxDecoration(
                  color: pallet.card,
                  border: Border(top: BorderSide(color: pallet.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EduviaButton(
                      label: 'Save Plan',
                      isLoading: widget.isSubmitting,
                      onPressed: widget.isSubmitting
                          ? null
                          : () => widget.onSave(
                              learningObjectives: _splitLines(
                                _objectivesCtrl.text,
                              ),
                              topicsCovered: _splitLines(_topicsCtrl.text),
                              homeworkDescription:
                                  _homeworkCtrl.text.trim().isEmpty
                                  ? null
                                  : _homeworkCtrl.text.trim(),
                              teachingNotes: _notesCtrl.text.trim().isEmpty
                                  ? null
                                  : _notesCtrl.text.trim(),
                            ),
                    ),
                    if (!plan.isCompleted) ...[
                      const SizedBox(height: 8),
                      EduviaButton(
                        label: 'Mark Plan Complete',
                        variant: EduviaButtonVariant.outline,
                        isLoading: widget.isSubmitting,
                        onPressed:
                            widget.isSubmitting ? null : widget.onComplete,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlanFieldSection extends StatelessWidget {
  const _PlanFieldSection({
    required this.title,
    required this.hint,
    required this.emptyText,
    required this.isTeacher,
    required this.controller,
    required this.items,
    required this.maxLines,
  });

  final String title;
  final String hint;
  final String emptyText;
  final bool isTeacher;
  final TextEditingController controller;
  final List<String> items;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        if (isTeacher)
          TextField(
            controller: controller,
            maxLines: maxLines,
            minLines: 2,
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            style: theme.textTheme.bodyMedium,
          )
        else if (items.isEmpty)
          Text(
            emptyText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: pallet.mutedForeground,
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: pallet.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• ', style: theme.textTheme.bodyMedium),
                        Expanded(
                          child: Text(item, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PlanTextSection extends StatelessWidget {
  const _PlanTextSection({
    required this.title,
    required this.hint,
    required this.emptyText,
    required this.isTeacher,
    required this.controller,
    required this.value,
    required this.maxLines,
  });

  final String title;
  final String hint;
  final String emptyText;
  final bool isTeacher;
  final TextEditingController controller;
  final String? value;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        if (isTeacher)
          TextField(
            controller: controller,
            maxLines: maxLines,
            minLines: 2,
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            style: theme.textTheme.bodyMedium,
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: pallet.border),
            ),
            child: Text(
              (value?.trim().isNotEmpty ?? false) ? value! : emptyText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: (value?.trim().isNotEmpty ?? false)
                    ? pallet.foreground
                    : pallet.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}
