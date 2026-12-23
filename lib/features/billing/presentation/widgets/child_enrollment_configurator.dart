import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/widgets/register_child_sheet.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:flutter/material.dart';

/// Multi-child selector + per-child distinct Plan & Add-on Configurator.
class ChildEnrollmentConfigurator extends StatelessWidget {
  const ChildEnrollmentConfigurator({
    super.key,
    required this.children,
    required this.plans,
    required this.selectionsByChildId,
    required this.onToggleChild,
    required this.onUpdateSelection,
    required this.onChildRegistered,
    this.suggestedNameHint,
  });

  final List<ParentChildProfile> children;
  final List<TuitionPlanOption> plans;
  final Map<String, ChildPlanSelection> selectionsByChildId;
  final void Function(ParentChildProfile child, bool selected) onToggleChild;
  final void Function(String studentId, ChildPlanSelection updated)
      onUpdateSelection;
  final void Function(ParentChildProfile createdChild) onChildRegistered;
  final String? suggestedNameHint;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                children.isEmpty
                    ? 'Register a child profile'
                    : 'Select children & plans (${selectionsByChildId.length} selected)',
                style: textTheme.titleMedium,
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                final created = await showRegisterChildSheet(
                  context,
                  suggestedNameHint: suggestedNameHint,
                );
                if (created != null) onChildRegistered(created);
              },
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: const Text('Add child'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (children.isEmpty)
          EduviaCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Icon(
                  Icons.family_restroom_outlined,
                  size: 36,
                  color: pallet.primary,
                ),
                const SizedBox(height: 10),
                Text(
                  'No child profiles added yet',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Create a learner account for your child to select a plan and enroll.',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                EduviaButton(
                  label: 'Register child profile',
                  icon: Icons.person_add_alt_1_outlined,
                  onPressed: () async {
                    final created = await showRegisterChildSheet(
                      context,
                      suggestedNameHint: suggestedNameHint,
                    );
                    if (created != null) onChildRegistered(created);
                  },
                ),
              ],
            ),
          )
        else
          for (final child in children) ...[
            _ChildPlanConfigCard(
              child: child,
              plans: plans,
              selection: selectionsByChildId[child.id],
              onToggle: (selected) => onToggleChild(child, selected),
              onChanged: (updated) => onUpdateSelection(child.id, updated),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _ChildPlanConfigCard extends StatelessWidget {
  const _ChildPlanConfigCard({
    required this.child,
    required this.plans,
    required this.selection,
    required this.onToggle,
    required this.onChanged,
  });

  final ParentChildProfile child;
  final List<TuitionPlanOption> plans;
  final ChildPlanSelection? selection;
  final ValueChanged<bool> onToggle;
  final ValueChanged<ChildPlanSelection> onChanged;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final isSelected = selection != null;
    final sel = selection;

    return EduviaCard(
      highlighted: isSelected,
      borderColor: isSelected ? pallet.primary : pallet.border,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => onToggle(!isSelected),
            child: Row(
              children: [
                Checkbox(
                  value: isSelected,
                  onChanged: (v) => onToggle(v ?? false),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(child.fullName, style: textTheme.titleSmall),
                      if (child.gradeLevel != null &&
                          child.gradeLevel!.isNotEmpty)
                        Text(
                          child.gradeLevel!,
                          style: textTheme.bodySmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                    ],
                  ),
                ),
                if (sel != null)
                  EduviaBadge(
                    label: sel.breakdown.totalPriceMinor <= 0
                        ? 'Free'
                        : '${formatMinorCurrency(sel.breakdown.totalPriceMinor, sel.breakdown.currency)}/${formatBillingInterval(sel.plan.billingInterval)}',
                    variant: EduviaBadgeVariant.primarySoft,
                    compact: true,
                  ),
              ],
            ),
          ),
          if (sel != null && plans.isNotEmpty) ...[
            Divider(color: pallet.border),
            const SizedBox(height: 8),
            Text(
              'Plan for ${child.firstName}',
              style: textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: plans.any((p) => p.id == sel.plan.id)
                  ? sel.plan.id
                  : plans.first.id,
              isExpanded: true,
              items: plans
                  .map(
                    (plan) => DropdownMenuItem(
                      value: plan.id,
                      child: Text(
                        plan.isFree || plan.priceAmount <= 0
                            ? '${plan.name} (Free)'
                            : '${plan.name} · ${formatMinorCurrency(plan.priceAmount, plan.currency)}/${formatBillingInterval(plan.billingInterval)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (nextId) {
                final nextPlan = plans.where((p) => p.id == nextId).firstOrNull;
                if (nextPlan == null) return;
                onChanged(
                  sel.copyWith(
                    plan: nextPlan,
                    extraLessonsPerWeek: 0,
                    selectedFormat: nextPlan.defaultFormat,
                    discountCode: '',
                  ),
                );
              },
            ),
            if (sel.plan.allowExtraLessons &&
                sel.plan.maxExtraLessonsPerWeek > 0 &&
                !sel.plan.isFree) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Weekly frequency / extra hours', style: textTheme.labelLarge),
                        Text(
                          '${sel.breakdown.totalLessonsPerWeek} lessons/week (${sel.breakdown.totalLessonsPerInterval}/${formatBillingInterval(sel.plan.billingInterval)})',
                          style: textTheme.bodySmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                    onPressed: sel.extraLessonsPerWeek > 0
                        ? () => onChanged(
                            sel.copyWith(
                              extraLessonsPerWeek: sel.extraLessonsPerWeek - 1,
                            ),
                          )
                        : null,
                  ),
                  Text(
                    '+${sel.extraLessonsPerWeek}',
                    style: textTheme.titleSmall,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    onPressed:
                        sel.extraLessonsPerWeek < sel.plan.maxExtraLessonsPerWeek
                        ? () => onChanged(
                            sel.copyWith(
                              extraLessonsPerWeek: sel.extraLessonsPerWeek + 1,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ],
            if (sel.plan.defaultFormat == 'group' &&
                sel.plan.allowOneOnOneUpgrade &&
                !sel.plan.isFree) ...[
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text('Upgrade to 1-on-1 private', style: textTheme.labelLarge),
                subtitle: Text(
                  '+${formatMinorCurrency(sel.plan.oneOnOneUpgradeAmount, sel.plan.currency)} / ${formatBillingInterval(sel.plan.billingInterval)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
                value: sel.selectedFormat == 'one_on_one',
                onChanged: (upgrade) => onChanged(
                  sel.copyWith(selectedFormat: upgrade ? 'one_on_one' : 'group'),
                ),
              ),
            ],
            if (!sel.plan.isFree) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: pallet.secondary.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    _BreakdownRow(
                      label: 'Base plan',
                      value: formatMinorCurrency(
                        sel.breakdown.basePriceMinor,
                        sel.breakdown.currency,
                      ),
                    ),
                    if (sel.breakdown.extraLessonsCostMinor > 0)
                      _BreakdownRow(
                        label: '+${sel.extraLessonsPerWeek} extra/week',
                        value: formatMinorCurrency(
                          sel.breakdown.extraLessonsCostMinor,
                          sel.breakdown.currency,
                        ),
                      ),
                    if (sel.breakdown.formatUpgradeCostMinor > 0)
                      _BreakdownRow(
                        label: '1-on-1 private upgrade',
                        value: formatMinorCurrency(
                          sel.breakdown.formatUpgradeCostMinor,
                          sel.breakdown.currency,
                        ),
                      ),
                    const SizedBox(height: 4),
                    _BreakdownRow(
                      label: '${child.firstName} subtotal',
                      value: formatMinorCurrency(
                        sel.breakdown.totalPriceMinor,
                        sel.breakdown.currency,
                      ),
                      bold: true,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = bold
        ? textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)
        : textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
