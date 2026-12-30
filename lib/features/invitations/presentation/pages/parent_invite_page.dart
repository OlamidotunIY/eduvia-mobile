import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/navigation/pending_deep_link_coordinator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/pages/checkout_payment_page.dart';
import 'package:eduvia_mobile/features/billing/presentation/widgets/child_enrollment_configurator.dart';
import 'package:eduvia_mobile/features/invitations/data/datasources/invitations_remote_data_source.dart';
import 'package:eduvia_mobile/features/invitations/domain/entities/invitation_entities.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:eduvia_mobile/router/paths/billing_paths.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ParentInvitePage extends StatefulWidget {
  const ParentInvitePage({super.key, required this.token});

  final String token;

  @override
  State<ParentInvitePage> createState() => _ParentInvitePageState();
}

class _ParentInvitePageState extends State<ParentInvitePage> {
  final _invitesRemote = sl<InvitationsRemoteDataSource>();
  final _billingRemote = sl<BillingRemoteDataSource>();

  ParentInvitePreview? _preview;
  List<ParentChildProfile> _children = [];
  final Map<String, ChildPlanSelection> _selections = {};

  bool _loading = true;
  bool _submitting = false;
  bool _declined = false;
  bool _completed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<TuitionPlanOption> _planChoicesFor(ParentInvitePreview preview) {
    final offer = TuitionPlanOption(
      id: 'invite_offer',
      name: preview.isFree
          ? 'Invited Offer (Free / Waived)'
          : 'Invited Offer (${formatMinorCurrency(preview.offerPlan.priceAmount, preview.offerPlan.currency)})',
      priceAmount: preview.offerPlan.priceAmount,
      currency: preview.offerPlan.currency,
      billingInterval: preview.offerPlan.billingInterval,
      lessonsPerWeek: preview.offerPlan.lessonsPerWeek,
      lessonsPerInterval: preview.offerPlan.lessonsPerInterval,
      defaultFormat: preview.offerPlan.defaultFormat,
      allowOneOnOneUpgrade: false,
      allowExtraLessons: false,
      subjectId: preview.subjectId,
      isInviteOffer: true,
      isFree: preview.isFree,
    );

    final deduped = <TuitionPlanOption>[offer];
    for (final plan in preview.availablePlans) {
      if (plan.id != offer.id) {
        deduped.add(plan);
      }
    }
    return deduped;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _invitesRemote.getParentInvitePreview(widget.token),
        _billingRemote.listMyChildren().catchError((_) => <ParentChildProfile>[]),
      ]);
      final preview = results[0] as ParentInvitePreview;
      final children = results[1] as List<ParentChildProfile>;

      final choices = _planChoicesFor(preview);
      final defaultPlan = choices.first;
      final preselected = <String, ChildPlanSelection>{};
      if (children.length == 1) {
        preselected[children.first.id] = ChildPlanSelection(
          child: children.first,
          plan: defaultPlan,
          selectedFormat: defaultPlan.defaultFormat,
        );
      }

      if (!mounted) return;
      setState(() {
        _preview = preview;
        _children = children;
        _selections
          ..clear()
          ..addAll(preselected);
        _declined = preview.status == 'declined';
        _completed = preview.status == 'accepted';
        _loading = false;
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _error = err.toString();
        _loading = false;
      });
    }
  }

  void _toggleChild(ParentChildProfile child, bool selected) {
    final preview = _preview;
    if (preview == null) return;
    setState(() {
      if (!selected) {
        _selections.remove(child.id);
      } else {
        final defaultPlan = _planChoicesFor(preview).first;
        _selections[child.id] = ChildPlanSelection(
          child: child,
          plan: defaultPlan,
          selectedFormat: defaultPlan.defaultFormat,
        );
      }
    });
  }

  Future<void> _handleRefreshUserRole() async {
    final refreshed = await sl<ProfileRepository>().getCurrentUser();
    if (!mounted) return;
    refreshed.fold(
      (_) {},
      (user) {
        context.read<AppUserCubit>().setUser(user);
        context.read<AuthBloc>().add(AuthUserUpdated(user));
      },
    );
  }

  String get _selfRoute =>
      '/invite/parent/${Uri.encodeComponent(widget.token)}';

  Future<void> _markInviteHandled() async {
    await sl<PendingDeepLinkCoordinator>().markHandledAndClear(_selfRoute);
  }

  Future<void> _exitToHome() async {
    await _markInviteHandled();
    if (!mounted) return;
    context.go(HomePaths.home);
  }

  Future<void> _proceed() async {
    final preview = _preview;
    if (preview == null || _selections.isEmpty || _submitting) return;
    final selectionList = _selections.values.toList(growable: false);
    final totalMinor = selectionList.fold<int>(
      0,
      (sum, item) => sum + item.breakdown.totalPriceMinor,
    );
    final currency = selectionList.first.breakdown.currency;

    if (totalMinor <= 0) {
      setState(() => _submitting = true);
      try {
        final batch = await _invitesRemote.createParentInviteBatchCheckout(
          token: widget.token,
          selections: selectionList,
        );
        await _invitesRemote.completeParentInviteBatch(
          token: widget.token,
          selections: selectionList,
          checkoutItems: batch.items,
        );
        await _markInviteHandled();
        await _handleRefreshUserRole();
        if (!mounted) return;
        showSnackBar(context, 'Enrollment completed successfully.');
        context.go(HomePaths.home);
      } on Object catch (err) {
        if (!mounted) return;
        setState(() => _submitting = false);
        showSnackBar(context, err.toString());
      }
      return;
    }

    final paid = await context.push<bool>(
      BillingPaths.checkout,
      extra: CheckoutPaymentArgs(
        title: 'Complete enrollment payment',
        subtitle: '${preview.organizationLabel} · ${preview.classroomName}',
        lines: selectionList
            .map(
              (s) => CheckoutSummaryLine(
                title: '${s.child.fullName} · ${s.plan.name}',
                subtitle:
                    '${s.breakdown.totalLessonsPerWeek} lessons/week (${s.selectedFormat == 'one_on_one' ? '1-on-1' : 'Group'})',
                amountMinor: s.breakdown.totalPriceMinor,
                currency: s.breakdown.currency,
              ),
            )
            .toList(growable: false),
        totalAmountMinor: totalMinor,
        currency: currency,
        confirmButtonLabel: 'Pay & Enroll',
        onPayWithMethod: (paymentMethodId) async {
          final batch = await _invitesRemote.createParentInviteBatchCheckout(
            token: widget.token,
            selections: selectionList,
            paymentMethodId: paymentMethodId,
          );
          final pendingSecrets = batch.items
              .where((item) => item.requiresAction && item.clientSecret.isNotEmpty)
              .map((item) => item.clientSecret)
              .toList(growable: false);

          if (pendingSecrets.isEmpty) {
            await _invitesRemote.completeParentInviteBatch(
              token: widget.token,
              selections: selectionList,
              checkoutItems: batch.items,
            );
          }

          return CheckoutExecutionResult(
            requiresActionSecrets: pendingSecrets,
            onAfter3ds: () => _invitesRemote.completeParentInviteBatch(
              token: widget.token,
              selections: selectionList,
              checkoutItems: batch.items,
            ),
            successMessage:
                '${selectionList.length} child(ren) enrolled cleanly!',
          );
        },
      ),
    );

    if (paid == true && mounted) {
      await _markInviteHandled();
      await _handleRefreshUserRole();
      if (mounted) {
        showSnackBar(context, 'Enrollment completed successfully.');
        context.go(HomePaths.home);
      }
    }
  }

  Future<void> _decline() async {
    final preview = _preview;
    if (preview == null || _submitting) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline enrollment invitation?'),
        content: Text(
          'Decline the offer from ${preview.orgName} for ${preview.classroomName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Decline'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _submitting = true);
    try {
      await _invitesRemote.declineParentInvite(widget.token);
      await _markInviteHandled();
      if (!mounted) return;
      showSnackBar(context, 'Enrollment invitation declined.');
      context.go(HomePaths.home);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showSnackBar(context, err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final preview = _preview;
    final selectionList = _selections.values.toList(growable: false);
    final totalMinor = selectionList.fold<int>(
      0,
      (sum, item) => sum + item.breakdown.totalPriceMinor,
    );
    final currency = selectionList.isNotEmpty
        ? selectionList.first.breakdown.currency
        : (preview?.offerPlan.currency ?? 'USD');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            EduviaHeader(
              title: 'Parent enrollment invite',
              subtitle: preview?.orgName,
              showBackButton: true,
              onBackPressed: () => context.go(HomePaths.home),
            ),
            Expanded(
              child: _loading
                  ? const Loader(message: 'Loading enrollment offer…')
                  : _error != null && preview == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: EduviaErrorState(
                          message: _error!,
                          onRetry: _load,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      child: _buildBody(
                        context,
                        pallet,
                        textTheme,
                        preview!,
                        totalMinor,
                        currency,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppPallet pallet,
    TextTheme textTheme,
    ParentInvitePreview preview,
    int totalMinor,
    String currency,
  ) {
    if (_completed) {
      return EduviaCard(
        highlighted: true,
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(Icons.check_circle_rounded, size: 52, color: pallet.primary),
            const SizedBox(height: 12),
            Text('Enrollment Confirmed!', style: textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Your selected child(ren) are now enrolled in ${preview.classroomName} at ${preview.orgName}.',
              style: textTheme.bodyMedium?.copyWith(color: pallet.mutedForeground),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            EduviaButton(
              label: 'Go to My Children',
              onPressed: () => context.go(MorePaths.children),
            ),
          ],
        ),
      );
    }

    if (_declined || preview.status != 'pending') {
      return EduviaCard(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(
              _declined ? Icons.cancel_outlined : Icons.info_outline_rounded,
              size: 46,
              color: pallet.mutedForeground,
            ),
            const SizedBox(height: 12),
            Text(
              _declined
                  ? 'Invitation declined'
                  : 'Invitation ${preview.status}',
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              _declined
                  ? 'You turned down this enrollment offer from ${preview.orgName}.'
                  : 'This invitation is ${preview.status} and cannot be completed.',
              style: textTheme.bodyMedium?.copyWith(color: pallet.mutedForeground),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            EduviaButton(
              label: 'Return home',
              onPressed: _exitToHome,
            ),
          ],
        ),
      );
    }

    final planChoices = _planChoicesFor(preview);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EduviaCard(
          highlighted: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const EduviaBadge(
                    label: 'Direct Enrollment Offer',
                    variant: EduviaBadgeVariant.primarySoft,
                    compact: true,
                  ),
                  const Spacer(),
                  Text(
                    preview.isFree
                        ? 'Free'
                        : '${formatMinorCurrency(preview.offerPlan.priceAmount, preview.offerPlan.currency)}/${formatBillingInterval(preview.offerPlan.billingInterval)}',
                    style: textTheme.titleMedium?.copyWith(
                      color: pallet.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(preview.classroomName, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${preview.orgName} · ${preview.subjectName} · ${preview.scheduleSummary}',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
              if (preview.personalNote != null &&
                  preview.personalNote!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  '"${preview.personalNote!}"',
                  style: textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        ChildEnrollmentConfigurator(
          children: _children,
          plans: planChoices,
          selectionsByChildId: _selections,
          suggestedNameHint: preview.studentNameHint,
          onToggleChild: _toggleChild,
          onUpdateSelection: (id, updated) =>
              setState(() => _selections[id] = updated),
          onChildRegistered: (created) {
            setState(() {
              _children = [..._children, created];
              final defaultPlan = planChoices.first;
              _selections[created.id] = ChildPlanSelection(
                child: created,
                plan: defaultPlan,
                selectedFormat: defaultPlan.defaultFormat,
              );
            });
          },
        ),
        if (_selections.isNotEmpty) ...[
          const SizedBox(height: 12),
          EduviaCard(
            highlighted: true,
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total across ${_selections.length} child(ren)',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                    Text(
                      totalMinor <= 0
                          ? 'Free (\$0 due)'
                          : formatMinorCurrency(totalMinor, currency),
                      style: textTheme.headlineSmall?.copyWith(
                        color: pallet.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        EduviaButton(
          label: totalMinor <= 0
              ? 'Complete free enrollment'
              : 'Continue to payment · ${formatMinorCurrency(totalMinor, currency)}',
          loadingLabel: 'Enrolling…',
          isLoading: _submitting,
          onPressed: _selections.isEmpty ? null : _proceed,
        ),
        const SizedBox(height: 10),
        EduviaButton(
          label: 'Decline invitation',
          variant: EduviaButtonVariant.outline,
          icon: Icons.close_rounded,
          isLoading: _submitting,
          onPressed: _decline,
        ),
      ],
    );
  }
}

extension on ParentInvitePreview {
  String get organizationLabel => orgName;
}
