import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/pages/checkout_payment_page.dart';
import 'package:eduvia_mobile/features/billing/presentation/widgets/child_enrollment_configurator.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:eduvia_mobile/router/paths/billing_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Multi-child, per-child plan & add-on sheet for Marketplace academy enrollment.
class AcademyEnrollSheet extends StatefulWidget {
  const AcademyEnrollSheet({super.key, required this.detail});

  final MarketplaceOrganizationDetail detail;

  @override
  State<AcademyEnrollSheet> createState() => _AcademyEnrollSheetState();
}

class _AcademyEnrollSheetState extends State<AcademyEnrollSheet> {
  final _billingRemote = sl<BillingRemoteDataSource>();
  List<ParentChildProfile> _children = [];
  final Map<String, ChildPlanSelection> _selections = {};
  bool _loading = true;

  List<TuitionPlanOption> get _planOptions => widget.detail.plans
      .map(
        (p) => TuitionPlanOption(
          id: p.id,
          name: p.name,
          description: p.description,
          priceAmount: p.priceAmount,
          currency: p.currency,
          billingInterval: p.billingInterval,
          lessonsPerWeek: p.lessonsPerWeek > 0 ? p.lessonsPerWeek : 2,
          lessonsPerInterval:
              p.lessonsPerInterval > 0 ? p.lessonsPerInterval : 8,
          defaultFormat: p.defaultFormat,
          allowOneOnOneUpgrade: p.allowOneOnOneUpgrade,
          oneOnOneUpgradeAmount: p.oneOnOneUpgradeAmount,
          allowExtraLessons: p.allowExtraLessons,
          maxExtraLessonsPerWeek: p.maxExtraLessonsPerWeek,
          subjectId:
              p.subjectId ??
              widget.detail.subjects.firstOrNull?.id,
          appliesToAllSubjects: p.appliesToAllSubjects,
          subjectIds: p.subjectIds,
        ),
      )
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await _billingRemote.listMyChildren();
      if (!mounted) return;
      final plans = _planOptions;
      final initial = <String, ChildPlanSelection>{};
      if (list.length == 1 && plans.isNotEmpty) {
        initial[list.first.id] = ChildPlanSelection(
          child: list.first,
          plan: plans.first,
          selectedFormat: plans.first.defaultFormat,
          subjectId:
              plans.first.subjectId ?? widget.detail.subjects.firstOrNull?.id,
        );
      }
      setState(() {
        _children = list;
        _selections.addAll(initial);
        _loading = false;
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnackBar(context, err.toString());
    }
  }

  Future<void> _continueToPayment() async {
    final selectionList = _selections.values.toList(growable: false);
    if (selectionList.isEmpty) return;

    final totalMinor = selectionList.fold<int>(
      0,
      (sum, item) => sum + item.breakdown.totalPriceMinor,
    );
    final currency = selectionList.first.breakdown.currency;

    Navigator.of(context).pop();

    await context.push<bool>(
      BillingPaths.checkout,
      extra: CheckoutPaymentArgs(
        title: 'Enroll at ${widget.detail.name}',
        subtitle: '${selectionList.length} child(ren) selected',
        lines: selectionList
            .map(
              (s) => CheckoutSummaryLine(
                title: '${s.child.fullName} · ${s.plan.name}',
                subtitle:
                    '${s.breakdown.totalLessonsPerWeek} lessons/week · ${s.selectedFormat == 'one_on_one' ? '1-on-1' : 'Group'}',
                amountMinor: s.breakdown.totalPriceMinor,
                currency: s.breakdown.currency,
              ),
            )
            .toList(growable: false),
        totalAmountMinor: totalMinor,
        currency: currency,
        confirmButtonLabel: 'Pay & Subscribe',
        onPayWithMethod: (paymentMethodId) async {
          final batch = await _billingRemote.createBatchTuitionCheckout(
            orgId: widget.detail.id,
            selections: selectionList,
            paymentMethodId: paymentMethodId,
          );
          final pendingSecrets = batch.items
              .where((i) => i.requiresAction && i.clientSecret.isNotEmpty)
              .map((i) => i.clientSecret)
              .toList(growable: false);
          final subIds = batch.items
              .map((i) => i.subscriptionId)
              .where((id) => id.isNotEmpty)
              .toList(growable: false);
          return CheckoutExecutionResult(
            requiresActionSecrets: pendingSecrets,
            onAfter3ds: () =>
                _billingRemote.confirmBatchTuitionCheckout(subIds),
            successMessage: 'Enrollment confirmed at ${widget.detail.name}!',
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final selectionList = _selections.values.toList(growable: false);
    final totalMinor = selectionList.fold<int>(
      0,
      (sum, item) => sum + item.breakdown.totalPriceMinor,
    );
    final currency = selectionList.isNotEmpty
        ? selectionList.first.breakdown.currency
        : 'USD';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: _loading
          ? const SizedBox(
              height: 220,
              child: Loader(message: 'Loading your children…'),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Enroll at ${widget.detail.name}', style: textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  ChildEnrollmentConfigurator(
                    children: _children,
                    plans: _planOptions,
                    selectionsByChildId: _selections,
                    onToggleChild: (child, selected) {
                      setState(() {
                        if (!selected) {
                          _selections.remove(child.id);
                        } else if (_planOptions.isNotEmpty) {
                          final first = _planOptions.first;
                          _selections[child.id] = ChildPlanSelection(
                            child: child,
                            plan: first,
                            selectedFormat: first.defaultFormat,
                            subjectId:
                                first.subjectId ??
                                widget.detail.subjects.firstOrNull?.id,
                          );
                        }
                      });
                    },
                    onUpdateSelection: (id, updated) =>
                        setState(() => _selections[id] = updated),
                    onChildRegistered: (created) {
                      setState(() {
                        _children = [..._children, created];
                        if (_planOptions.isNotEmpty) {
                          final first = _planOptions.first;
                          _selections[created.id] = ChildPlanSelection(
                            child: created,
                            plan: first,
                            selectedFormat: first.defaultFormat,
                            subjectId:
                                first.subjectId ??
                                widget.detail.subjects.firstOrNull?.id,
                          );
                        }
                      });
                    },
                  ),
                  if (_selections.isNotEmpty) ...[
                    EduviaCard(
                      highlighted: true,
                      child: Row(
                        children: [
                          Text('Total due', style: textTheme.titleSmall),
                          const Spacer(),
                          Text(
                            formatMinorCurrency(totalMinor, currency),
                            style: textTheme.titleMedium?.copyWith(
                              color: pallet.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  EduviaButton(
                    label: _selections.isEmpty
                        ? 'Select at least one child'
                        : 'Continue to payment',
                    onPressed:
                        _selections.isEmpty ? null : _continueToPayment,
                  ),
                ],
              ),
            ),
    );
  }
}
