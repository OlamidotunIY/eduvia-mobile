/// Purpose: Redesigned Organization Wallet & Payouts page featuring a prominent hero Wallet Card above the Payouts & Settlement section.
/// Responsibilities: Loads GET /orgs/:orgId/billing/wallet, formats real balances/escrow/reserved/paid-out amounts, allows payout requests, and lists payout history.
/// Non-responsibilities: Does not display invoices or refunds (removed until implemented).
/// Collaborators: OrgAdminRemoteDataSource, EduviaCard, EduviaBadge, ProfileSubPageScaffold.
import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/org_admin_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OrgWalletPayoutsPage extends StatefulWidget {
  const OrgWalletPayoutsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgWalletPayoutsPage> createState() => _OrgWalletPayoutsPageState();
}

class _OrgWalletPayoutsPageState extends State<OrgWalletPayoutsPage> {
  final _remote = OrgAdminRemoteDataSource(sl<ApiClient>());
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _wallet;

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
      final wallet = await _remote.getWalletSummary(orgId);
      if (!mounted) return;
      setState(() {
        _wallet = wallet;
        _loading = false;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load wallet and payouts.';
        _loading = false;
      });
    }
  }

  String _formatMoney(int minor, String currency) {
    final code = currency.toUpperCase();
    try {
      return NumberFormat.simpleCurrency(name: code).format(minor / 100.0);
    } catch (_) {
      return '$code ${(minor / 100.0).toStringAsFixed(2)}';
    }
  }

  Future<void> _openWithdrawDialog(
    String orgId,
    int availableMinor,
    int minimumMinor,
    String currency,
  ) async {
    final ctrl = TextEditingController(
      text: availableMinor > 0 ? (availableMinor / 100.0).toStringAsFixed(2) : '',
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Request payout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available: ${_formatMoney(availableMinor, currency)} · Min: ${_formatMoney(minimumMinor, currency)}',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount (${currency.toUpperCase()})',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Submit request'),
          ),
        ],
      ),
    );
    final parsed = double.tryParse(ctrl.text.trim());
    ctrl.dispose();
    if (confirmed != true || !mounted) return;
    if (parsed == null) {
      showSnackBar(context, 'Enter a valid amount.');
      return;
    }
    final amountMinor = (parsed * 100).round();
    if (amountMinor < minimumMinor) {
      showSnackBar(
        context,
        'Minimum payout is ${_formatMoney(minimumMinor, currency)}.',
      );
      return;
    }
    if (amountMinor > availableMinor) {
      showSnackBar(context, 'Amount exceeds available balance.');
      return;
    }
    try {
      await _remote.requestPayout(
        orgId: orgId,
        amountMinor: amountMinor,
        currency: currency,
      );
      if (!mounted) return;
      showSnackBar(context, 'Payout request submitted.');
      _load(orgId);
    } on ServerException catch (e) {
      if (!mounted) return;
      showSnackBar(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final userState = context.watch<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    final isReadOnly =
        context.watchIsReadOnly(AppFeature.orgBillingWalletPayouts);
    final canManage =
        context.watchRbac().canManage(AppFeature.orgBillingWalletPayouts);

    return ProfileSubPageScaffold(
      title: 'Wallet & payouts',
      subtitle: 'Tuition balance, escrow holds & payout history',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: LucideIcons.wallet,
              title: 'No organization selected',
              description: 'Select an organization to view wallet and payouts.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load wallet & payouts',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : _buildContent(
                      context,
                      orgId,
                      pallet,
                      textTheme,
                      isReadOnly,
                      canManage,
                    ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    String orgId,
    AppPallet pallet,
    TextTheme textTheme,
    bool isReadOnly,
    bool canManage,
  ) {
    final wallet = _wallet ?? const <String, dynamic>{};
    final balances = (wallet['balances'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList(growable: false);
    final profile = wallet['payoutProfile'] is Map
        ? Map<String, dynamic>.from(wallet['payoutProfile'] as Map)
        : const <String, dynamic>{};
    final requests = (wallet['payoutRequests'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList(growable: false);

    final primary = balances.isNotEmpty
        ? balances.first
        : <String, dynamic>{
            'currency': (profile['currency'] ?? 'USD').toString(),
            'availableMinor': 0,
            'escrowMinor': 0,
            'reservedMinor': 0,
            'totalPaidOutMinor': 0,
          };
    final currency = (primary['currency'] ?? 'USD').toString().toUpperCase();
    final availableMinor = (primary['availableMinor'] as num?)?.round() ?? 0;
    final escrowMinor = (primary['escrowMinor'] as num?)?.round() ?? 0;
    final reservedMinor = (primary['reservedMinor'] as num?)?.round() ?? 0;
    final paidOutMinor = (primary['totalPaidOutMinor'] as num?)?.round() ?? 0;
    final minimumMinor = (wallet['minimumPayoutMinor'] as num?)?.round() ?? 2500;
    final isConfigured = profile['isConfigured'] == true;
    final methodLabel = (profile['method'] ?? '').toString().replaceAll('_', ' ');
    final accountHolder = (profile['accountHolderName'] ?? '').toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isReadOnly) ...[
          const ReadOnlyPermissionBanner(featureLabel: 'Wallet & payouts'),
          const SizedBox(height: 16),
        ],

        // Hero Wallet Balance Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                pallet.primary,
                pallet.primary.withValues(alpha: 0.78),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: pallet.primary.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.wallet,
                        size: 18,
                        color: pallet.primaryForeground,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Available balance',
                        style: textTheme.labelLarge?.copyWith(
                          color: pallet.primaryForeground
                              .withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: pallet.primaryForeground.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      currency,
                      style: textTheme.labelSmall?.copyWith(
                        color: pallet.primaryForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _formatMoney(availableMinor, currency),
                style: textTheme.displaySmall?.copyWith(
                  color: pallet.primaryForeground,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _WalletMiniMetric(
                      label: 'In escrow',
                      value: _formatMoney(escrowMinor, currency),
                      fg: pallet.primaryForeground,
                    ),
                  ),
                  Expanded(
                    child: _WalletMiniMetric(
                      label: 'Reserved',
                      value: _formatMoney(reservedMinor, currency),
                      fg: pallet.primaryForeground,
                    ),
                  ),
                  Expanded(
                    child: _WalletMiniMetric(
                      label: 'Paid out',
                      value: _formatMoney(paidOutMinor, currency),
                      fg: pallet.primaryForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: pallet.primaryForeground,
                    foregroundColor: pallet.primary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed:
                      canManage && isConfigured && availableMinor >= minimumMinor
                          ? () => _openWithdrawDialog(
                                orgId,
                                availableMinor,
                                minimumMinor,
                                currency,
                              )
                          : null,
                  icon: const Icon(LucideIcons.arrowUpRight, size: 17),
                  label: Text(
                    !isConfigured
                        ? 'Configure payout destination on Web'
                        : availableMinor < minimumMinor
                            ? 'Minimum ${_formatMoney(minimumMinor, currency)} to withdraw'
                            : 'Request payout',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Payout Destination Card
        Text(
          'Payout destination',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        EduviaCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: pallet.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  LucideIcons.landmark,
                  size: 20,
                  color: pallet.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isConfigured
                          ? (methodLabel.isNotEmpty
                              ? '${methodLabel[0].toUpperCase()}${methodLabel.substring(1)}'
                              : 'Connected account')
                          : 'No payout method configured',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isConfigured
                          ? (accountHolder.isNotEmpty
                              ? accountHolder
                              : 'Ready for withdrawals')
                          : 'Add your bank, Wise, or PayPal details on Eduvia Web.',
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              EduviaBadge(
                label: isConfigured ? 'Ready' : 'Pending',
                variant: isConfigured
                    ? EduviaBadgeVariant.primarySoft
                    : EduviaBadgeVariant.outline,
                compact: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Payouts History Section
        Text(
          'Payouts',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (requests.isEmpty)
          const EduviaCard(
            padding: EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: EduviaEmptyState(
              icon: LucideIcons.arrowDownToLine,
              title: 'No payouts yet',
              description:
                  'Your completed and pending withdrawal requests will appear here.',
            ),
          )
        else
          for (final req in requests) ...[
            EduviaCard(
              padding: const EdgeInsets.all(16),
              child: Builder(
                builder: (_) {
                  final amt = (req['amountMinor'] as num?)?.round() ?? 0;
                  final reqCurr = (req['currency'] ?? currency).toString();
                  final status =
                      (req['status'] ?? 'pending').toString().toLowerCase();
                  final created =
                      DateTime.tryParse((req['createdAt'] ?? '').toString());
                  return Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: pallet.surfaceSubtle,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(
                          LucideIcons.arrowUpRight,
                          size: 18,
                          color: pallet.foreground,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatMoney(amt, reqCurr),
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (created != null)
                              Text(
                                DateFormat('MMM d, y').format(created.toLocal()),
                                style: textTheme.bodySmall?.copyWith(
                                  color: pallet.mutedForeground,
                                ),
                              ),
                          ],
                        ),
                      ),
                      EduviaBadge(
                        label: status,
                        variant: status == 'paid'
                            ? EduviaBadgeVariant.primarySoft
                            : status == 'rejected'
                                ? EduviaBadgeVariant.outline
                                : EduviaBadgeVariant.secondary,
                        compact: true,
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _WalletMiniMetric extends StatelessWidget {
  const _WalletMiniMetric({
    required this.label,
    required this.value,
    required this.fg,
  });

  final String label;
  final String value;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: fg.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyMedium?.copyWith(
            color: fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
