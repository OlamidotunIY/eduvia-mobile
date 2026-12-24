import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Standalone Organization Wallet & Payouts page.
class OrgWalletPayoutsPage extends StatefulWidget {
  const OrgWalletPayoutsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgWalletPayoutsPage> createState() => _OrgWalletPayoutsPageState();
}

class _OrgWalletPayoutsPageState extends State<OrgWalletPayoutsPage> {
  final _billingRemote = sl<BillingRemoteDataSource>();
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;
  OrgBillingAccountSummary? _account;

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
      final account = await _billingRemote.getOrgBillingAccount(orgId);
      if (!mounted) return;
      setState(() {
        _account = account;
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

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    final isReadOnly =
        context.watchIsReadOnly(AppFeature.orgBillingWalletPayouts);
    final textTheme = Theme.of(context).textTheme;

    return ProfileSubPageScaffold(
      title: 'Wallet & payouts',
      subtitle: 'Tuition settlement account, Connect status & payouts',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: Icons.account_balance_outlined,
              title: 'No organization selected',
              description:
                  'Select an active organization to inspect wallet and payouts.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load wallet & payouts',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isReadOnly) ...[
                          const ReadOnlyPermissionBanner(
                            featureLabel: 'Wallet & payouts',
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_account == null)
                          const EduviaEmptyState(
                            icon: Icons.account_balance_outlined,
                            title: 'Wallet status unavailable',
                            description:
                                'Connect your payout account from Eduvia Web to track settlements.',
                          )
                        else
                          EduviaCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Stripe Connect Status',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    EduviaBadge(
                                      label: _account!.connectChargesEnabled
                                          ? 'Charges enabled'
                                          : 'Charges pending',
                                      variant: _account!.connectChargesEnabled
                                          ? EduviaBadgeVariant.primarySoft
                                          : EduviaBadgeVariant.outline,
                                    ),
                                    EduviaBadge(
                                      label: _account!.connectPayoutsEnabled
                                          ? 'Payouts enabled'
                                          : 'Payouts pending',
                                      variant: _account!.connectPayoutsEnabled
                                          ? EduviaBadgeVariant.primarySoft
                                          : EduviaBadgeVariant.outline,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Default payout currency: ${_account!.defaultCurrency}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
    );
  }
}
