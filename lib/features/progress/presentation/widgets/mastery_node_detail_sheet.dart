/// Purpose:
///   Draggable detail sheet opened when tapping any node in [MasteryPathGraph],
///   showing score breakdown and an optional Teacher Override control.
///
/// Responsibilities:
///   - Display topic title, curriculum code, strand/unit, status badge, mastery
///     percentage ring, assessment count, teacher/system scores, and last update.
///   - When [canOverride] is true and [orgId] is present, allow submitting a
///     0–100 override score via [onSaveOverride].
///
/// Non-responsibilities:
///   - Does not issue HTTP requests directly (delegates to [onSaveOverride]).
///
/// Collaborators:
///   - Opened by `StudentMasteryPage` via `showEduviaDraggableSheet`.
///   - Mirrors Web `TeacherOverrideDialog` plus read-only learner/parent inspection.
library;

import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_draggable_sheet.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/progress/domain/entities/student_mastery_node.dart';
import 'package:eduvia_mobile/features/progress/presentation/widgets/mastery_path_graph.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> showMasteryNodeDetailSheet({
  required BuildContext context,
  required StudentMasteryNode node,
  required bool canOverride,
  Future<void> Function(int scorePercent)? onSaveOverride,
}) {
  return showEduviaDraggableSheet<void>(
    context: context,
    initialChildSize: canOverride ? 0.68 : 0.52,
    minChildSize: 0.4,
    maxChildSize: 0.9,
    builder: (ctx, scrollController) => _MasteryNodeDetailContent(
      node: node,
      canOverride: canOverride && onSaveOverride != null,
      onSaveOverride: onSaveOverride,
      scrollController: scrollController,
    ),
  );
}

class _MasteryNodeDetailContent extends StatefulWidget {
  const _MasteryNodeDetailContent({
    required this.node,
    required this.canOverride,
    required this.scrollController,
    this.onSaveOverride,
  });

  final StudentMasteryNode node;
  final bool canOverride;
  final ScrollController scrollController;
  final Future<void> Function(int scorePercent)? onSaveOverride;

  @override
  State<_MasteryNodeDetailContent> createState() =>
      _MasteryNodeDetailContentState();
}

class _MasteryNodeDetailContentState extends State<_MasteryNodeDetailContent> {
  late final TextEditingController _scoreController;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scoreController =
        TextEditingController(text: widget.node.scorePercent.toString());
  }

  @override
  void dispose() {
    _scoreController.dispose();
    super.dispose();
  }

  Future<void> _submitOverride() async {
    final parsed = int.tryParse(_scoreController.text.trim());
    if (parsed == null || parsed < 0 || parsed > 100) {
      setState(() => _error = 'Enter a whole number between 0 and 100.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSaveOverride!(parsed);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = err.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final node = widget.node;

    final (statusLabel, statusColor) = switch (node.status) {
      MasteryNodeStatus.mastered => ('Mastered', const Color(0xFF10B981)),
      MasteryNodeStatus.inProgress => ('In Progress', pallet.primary),
      MasteryNodeStatus.notStarted => ('Not Started', pallet.mutedForeground),
    };

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: node.scorePercent / 100.0,
                    strokeWidth: 6,
                    backgroundColor: pallet.muted,
                    color: statusColor,
                    strokeCap: StrokeCap.round,
                  ),
                  Text(
                    '${node.scorePercent}%',
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    node.displayTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          statusLabel,
                          style: textTheme.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (node.curriculumCode != null)
                        Text(
                          node.curriculumCode!,
                          style: textTheme.labelSmall?.copyWith(
                            color: pallet.mutedForeground,
                            fontFamily: 'monospace',
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    node.displayUnit,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: pallet.muted.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: pallet.border),
          ),
          child: Column(
            children: [
              _DetailRow(
                label: 'Assessments recorded',
                value: '${node.assessmentCount}',
              ),
              if (node.systemCalculatedScore != null) ...[
                const SizedBox(height: 8),
                _DetailRow(
                  label: 'System score',
                  value: '${(node.systemCalculatedScore! * 100).round()}%',
                ),
              ],
              if (node.teacherAssessedScore != null) ...[
                const SizedBox(height: 8),
                _DetailRow(
                  label: 'Teacher score',
                  value: '${(node.teacherAssessedScore! * 100).round()}%',
                ),
              ],
              if (node.lastUpdatedAt != null) ...[
                const SizedBox(height: 8),
                _DetailRow(
                  label: 'Last updated',
                  value: _formatDate(node.lastUpdatedAt!),
                ),
              ],
            ],
          ),
        ),
        if (widget.canOverride) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(LucideIcons.sparkles, size: 16, color: pallet.primary),
              const SizedBox(width: 6),
              Text(
                'Teacher Mastery Override',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Enter a percentage score (0–100). Manual assessments are blended with automated scores according to platform policy.',
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _scoreController,
            keyboardType: TextInputType.number,
            enabled: !_saving,
            decoration: InputDecoration(
              labelText: 'New mastery score (%)',
              suffixText: '%',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: textTheme.bodySmall?.copyWith(color: pallet.destructive),
            ),
          ],
          const SizedBox(height: 14),
          EduviaButton(
            label: _saving ? 'Saving override...' : 'Save override',
            icon: LucideIcons.check,
            isLoading: _saving,
            onPressed: _saving ? null : _submitOverride,
          ),
        ],
      ],
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: context.pallet.mutedForeground,
          ),
        ),
        Text(
          value,
          style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
