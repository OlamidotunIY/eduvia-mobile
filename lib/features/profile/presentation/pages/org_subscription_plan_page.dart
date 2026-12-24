import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/pages/checkout_payment_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/router/paths/billing_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Standalone Organization Subscription Plan & AI Quota settings page.
class OrgSubscriptionPlanPage extends StatefulWidget {
  const OrgSubscriptionPlanPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgSubscriptionPlanPage> createState() =>
      _OrgSubscriptionPlanPageState();
}

class _OrgSubscriptionPlanPageState extends State<OrgSubscriptionPlanPage> {
  final _billingRemote = sl<BillingRemoteDataSource>();
  String _billingCycle = 'monthly';
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;

  OrgBillingAccountSummary? _account;
  List<PlatformPlanTierSummary> _tiers = const [];
  Map<String, dynamic> _aiQuota = const {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userState = context.read<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    if (orgId != null && orgId.isNotEmpty && orgId != _loadedOrgId) {
      _loadedOrgId = orgId;
      _load(orgId);
    }
  }

  Future<void> _load(String orgId) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _billingRemote.getOrgBillingAccount(orgId),
        _billingRemote.getOrgPlatformPlanCatalog(orgId),
        _billingRemote.getOrgAiQuota(orgId),
      ]);
      if (!mounted) return;
      setState(() {
        _account = results[0] as OrgBillingAccountSummary;
        _tiers = results[1] as List<PlatformPlanTierSummary>;
        _aiQuota = results[2] as Map<String, dynamic>;
        _loading = false;
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  Future<void> _subscribePlatformPlan(
    String orgId,
    PlatformPlanTierSummary tier,
  ) async {
    final priceUsd = _billingCycle == 'yearly'
        ? (tier.yearlyPriceUsd ?? 0)
        : (tier.monthlyPriceUsd ?? 0);
    if (priceUsd <= 0) {
      showSnackBar(
        context,
        'Select a paid tier to upgrade your organization subscription.',
      );
      return;
    }

    final result = await context.push<bool>(
      BillingPaths.checkout,
      extra: CheckoutPaymentArgs(
        orgId: orgId,
        title: 'Subscribe to ${tier.name}',
        subtitle:
            'Organization SaaS subscription • ${_billingCycle == 'yearly' ? 'Annual' : 'Monthly'} billing',
        lines: [
          CheckoutSummaryLine(
            title:
                '${tier.name} (${_billingCycle == 'yearly' ? 'Yearly' : 'Monthly'})',
            subtitle: tier.tagline ?? 'Eduvia academy plan',
            amountMinor: priceUsd * 100,
            currency: 'USD',
          ),
        ],
        totalAmountMinor: priceUsd * 100,
        currency: 'USD',
        confirmButtonLabel: 'Confirm subscription',
        onPayWithMethod: (paymentMethodId) async {
          final resp = await _billingRemote.createOrgPlatformSubscriptionIntent(
            orgId: orgId,
            tier: tier.planTier,
            billingCycle: _billingCycle,
            paymentMethodId: paymentMethodId,
          );
          final requiresAction = resp['requiresAction'] == true;
          final clientSecret = resp['clientSecret']?.toString() ?? '';
          return CheckoutExecutionResult(
            requiresActionSecrets:
                requiresAction && clientSecret.isNotEmpty
                    ? [clientSecret]
                    : const [],
            onAfter3ds: () =>
                _billingRemote.confirmOrgPlatformSubscription(orgId),
            successMessage: '${tier.name} plan activated.',
          );
        },
      ),
    );
    if (!mounted) return;
    if (result == true) {
      await _load(orgId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgId = user?.activeOrganizationId;
    final canManage =
        context.watchCanManage(AppFeature.orgBillingSubscription);
    final isReadOnly =
        context.watchIsReadOnly(AppFeature.orgBillingSubscription);

    return ProfileSubPageScaffold(
      title: 'Subscription & AI quota',
      subtitle: 'SaaS plan tier, billing cycle & monthly AI tokens',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: Icons.workspace_premium_outlined,
              title: 'No organization selected',
              description:
                  'Select an active organization to view subscription plans and AI quota.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load subscription plan',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : _buildBody(context, orgId, canManage, isReadOnly),
    );
  }

  Widget _buildBody(
    BuildContext context,
    String orgId,
    bool canManage,
    bool isReadOnly,
  ) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final account = _account;
    final usedTokens =
        (_aiQuota['tokensUsed'] as num?)?.toInt() ??
        (_aiQuota['usedTokens'] as num?)?.toInt() ??
        0;
    final limitTokens =
        (_aiQuota['tokenLimit'] as num?)?.toInt() ??
        (_aiQuota['limitTokens'] as num?)?.toInt() ??
        10000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isReadOnly) ...[
          const ReadOnlyPermissionBanner(
            featureLabel: 'Subscription & AI quota',
          ),
          const SizedBox(height: 16),
        ],
        if (account != null)
          EduviaCard(
            highlighted: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Current tier: ${account.planTier.toUpperCase()}',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    EduviaBadge(
                      label: account.billingModel.toUpperCase(),
                      variant: EduviaBadgeVariant.primarySoft,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Monthly AI tokens: $usedTokens / $limitTokens',
                  style: textTheme.bodyMedium,
                ),
                if (account.currentPeriodEnd != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Period ends ${account.currentPeriodEnd!.toLocal().toIso8601String().split('T').first}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            ChoiceChip(
              label: const Text('Monthly'),
              selected: _billingCycle == 'monthly',
              onSelected: (_) => setState(() => _billingCycle = 'monthly'),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Yearly'),
              selected: _billingCycle == 'yearly',
              onSelected: (_) => setState(() => _billingCycle = 'yearly'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (final tier in _tiers) ...[
          EduviaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(tier.name, style: textTheme.titleMedium),
                    ),
                    if (account?.planTier == tier.planTier)
                      const EduviaBadge(
                        label: 'Current',
                        variant: EduviaBadgeVariant.primarySoft,
                        compact: true,
                      )
                    else if (tier.popular)
                      const EduviaBadge(
                        label: 'Popular',
                        variant: EduviaBadgeVariant.primary,
                        compact: true,
                      ),
                  ],
                ),
                if (tier.tagline != null && tier.tagline!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(tier.tagline!, style: textTheme.bodySmall),
                ],
                const SizedBox(height: 8),
                Text(
                  _billingCycle == 'yearly'
                      ? (tier.yearlyPriceUsd ?? 0) > 0
                            ? '\$${tier.yearlyPriceUsd}/year'
                            : 'Free'
                      : (tier.monthlyPriceUsd ?? 0) > 0
                          ? '\$${tier.monthlyPriceUsd}/month'
                          : 'Free',
                  style: textTheme.titleSmall?.copyWith(
                    color: pallet.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (tier.features.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final f in tier.features.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text('• $f', style: textTheme.bodySmall),
                    ),
                ],
                if (account?.planTier != tier.planTier &&
                    ((_billingCycle == 'yearly'
                            ? tier.yearlyPriceUsd
                            : tier.monthlyPriceUsd) ??
                        0) >
                        0) ...[
                  const SizedBox(height: 12),
                  EduviaButton(
                    label: 'Choose ${tier.name}',
                    size: EduviaButtonSize.sm,
                    variant: EduviaButtonVariant.outline,
                    onPressed: canManage
                        ? () => _subscribePlatformPlan(orgId, tier)
                        : null,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
