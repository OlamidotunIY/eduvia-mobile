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
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Standalone Organization Invoices & Refunds page.
class OrgInvoicesRefundsPage extends StatefulWidget {
  const OrgInvoicesRefundsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgInvoicesRefundsPage> createState() => _OrgInvoicesRefundsPageState();
}

class _OrgInvoicesRefundsPageState extends State<OrgInvoicesRefundsPage> {
  final _billingRemote = sl<BillingRemoteDataSource>();
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;
  List<BillingInvoiceRecord> _invoices = const [];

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
      final invoices = await _billingRemote.listOrgInvoices(orgId);
      if (!mounted) return;
      setState(() {
        _invoices = invoices;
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
        context.watchIsReadOnly(AppFeature.orgBillingInvoicesRefunds);
    final textTheme = Theme.of(context).textTheme;

    return ProfileSubPageScaffold(
      title: 'Invoices & refunds',
      subtitle: 'Organization billing invoices, receipts & refund records',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: Icons.receipt_outlined,
              title: 'No organization selected',
              description:
                  'Select an active organization to inspect invoices and refunds.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load invoices',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isReadOnly) ...[
                          const ReadOnlyPermissionBanner(
                            featureLabel: 'Invoices & refunds',
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_invoices.isEmpty)
                          const EduviaEmptyState(
                            icon: Icons.receipt_outlined,
                            title: 'No organization invoices',
                            description:
                                'Platform subscription invoices and billing receipts will appear here.',
                          )
                        else
                          for (final inv in _invoices) ...[
                            EduviaCard(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          inv.invoiceNumber,
                                          style: textTheme.titleSmall,
                                        ),
                                        if (inv.dateLabel.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            inv.dateLabel.split('T').first,
                                            style: textTheme.bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        formatMinorCurrency(
                                          (inv.amountMajor * 100).round(),
                                          inv.currency,
                                        ),
                                        style: textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      EduviaBadge(
                                        label: inv.status.toUpperCase(),
                                        variant: EduviaBadgeVariant.secondary,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                      ],
                    ),
    );
  }
}
