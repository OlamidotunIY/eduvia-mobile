import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

enum EduviaProgressStepStatus { done, active, pending }

class EduviaProgressStep {
  const EduviaProgressStep({required this.label, required this.status});

  final String label;
  final EduviaProgressStepStatus status;
}

/// Multi-step status card mirroring `eduvia-web`'s `globalLoadingStore` overlay
/// during Google registration provisioning and onboarding completion.
class EduviaStepProgressCard extends StatelessWidget {
  const EduviaStepProgressCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.steps,
  });

  final String title;
  final String subtitle;
  final List<EduviaProgressStep> steps;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: pallet.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(subtitle, style: textTheme.bodyMedium),
          const SizedBox(height: 18),
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _ProgressStepRow(step: steps[i]),
          ],
        ],
      ),
    );
  }
}

class _ProgressStepRow extends StatelessWidget {
  const _ProgressStepRow({required this.step});

  final EduviaProgressStep step;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    final Widget leading = switch (step.status) {
      EduviaProgressStepStatus.done => Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: pallet.successSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, size: 15, color: pallet.success),
      ),
      EduviaProgressStepStatus.active => RepaintBoundary(
        child: SizedBox(
          width: 24,
          height: 24,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: pallet.primary,
            ),
          ),
        ),
      ),
      EduviaProgressStepStatus.pending => Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: pallet.border, width: 1.5),
        ),
      ),
    };

    final Color textColor = switch (step.status) {
      EduviaProgressStepStatus.done ||
      EduviaProgressStepStatus.active => pallet.foreground,
      EduviaProgressStepStatus.pending => pallet.mutedForeground,
    };

    return Row(
      children: [
        leading,
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            step.label,
            style: textTheme.bodyMedium?.copyWith(
              color: textColor,
              fontWeight: step.status == EduviaProgressStepStatus.active
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
