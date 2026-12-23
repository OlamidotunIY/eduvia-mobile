import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/widgets/payment_methods_section.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Parent & personal billing page: Tuition subscriptions, Stripe saved payment
/// methods + general payment settings, and live invoices/refund history.
class TuitionBillingPage extends StatefulWidget {
  const TuitionBillingPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<TuitionBillingPage> createState() => _TuitionBillingPageState();
}

class _TuitionBillingPageState extends State<TuitionBillingPage> {
  final _billingRemote = sl<BillingRemoteDataSource>();
  String _selectedTab = 'subscriptions';
  bool _tabInitialized = false;
  bool _loading = true;
  String? _error;
  List<ParentSubscriptionRecord> _subscriptions = const [];
  List<BillingInvoiceRecord> _invoices = const [];
  String? _busySubId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_tabInitialized) {
      _tabInitialized = true;
      final userState = context.read<AppUserCubit>().state;
      final user = userState is AppUserAuthenticated ? userState.user : null;
      if (user != null && !user.isParent) {
        _selectedTab = 'payment_methods';
      }
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final userState = context.read<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final isParent = user == null || user.isParent;

    try {
      final results = await Future.wait([
        if (isParent)
          _billingRemote.listParentSubscriptions()
        else
          Future.value(const <ParentSubscriptionRecord>[]),
        _billingRemote.listParentInvoices(),
      ]);
      if (!mounted) return;
      setState(() {
        _subscriptions = results[0] as List<ParentSubscriptionRecord>;
        _invoices = results[1] as List<BillingInvoiceRecord>;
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

  Future<void> _runSubscriptionAction(
    String subId,
    Future<void> Function() action,
    String successMessage,
  ) async {
    setState(() => _busySubId = subId);
    try {
      await action();
      if (!mounted) return;
      showSnackBar(context, successMessage);
      await _loadData();
    } on Object catch (err) {
      if (mounted) showSnackBar(context, err.toString());
    } finally {
      if (mounted) setState(() => _busySubId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final descriptor = describeProfileSection(
      ProfileSectionId.parentBilling,
      user: user,
    );
    final tabs = descriptor.subTabs;
    final activeTab = tabs.any((t) => t.id == _selectedTab)
        ? _selectedTab
        : tabs.first.id;

    return ProfileSubPageScaffold(
      title: descriptor.title,
      subtitle: descriptor.subtitle,
      embedded: widget.embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileSubTabBar(
            tabs: tabs,
            selectedId: activeTab,
            onSelected: (id) => setState(() => _selectedTab = id),
          ),
          const SizedBox(height: 24),
          if (activeTab == 'payment_methods')
            const PaymentMethodsSection()
          else if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Loader(),
            )
          else if (_error != null)
            EduviaErrorState(
              title: 'Could not load billing details',
              message: _error!,
              onRetry: _loadData,
            )
          else if (activeTab == 'subscriptions')
            _buildSubscriptions(context)
          else
            _buildInvoices(context),
        ],
      ),
    );
  }

  Widget _buildSubscriptions(BuildContext context) {
    if (_subscriptions.isEmpty) {
      return const EduviaEmptyState(
        icon: Icons.autorenew_rounded,
        title: 'No active tuition subscriptions',
        description:
            'Enroll children through an academy invitation or the Marketplace to see active subscriptions here.',
      );
    }

    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final sub in _subscriptions) ...[
          EduviaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${sub.selectedFormat == 'one_on_one' ? '1-on-1' : 'Group'} • ${sub.totalLessonsPerWeek} lessons/wk',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    EduviaBadge(
                      label: sub.cancelAtPeriodEnd
                          ? 'Canceling'
                          : sub.status.toUpperCase(),
                      variant: sub.status == 'active'
                          ? EduviaBadgeVariant.primarySoft
                          : EduviaBadgeVariant.outline,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  formatMinorCurrency(sub.effectivePriceAmount, sub.currency),
                  style: textTheme.titleMedium?.copyWith(
                    color: pallet.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (sub.currentPeriodEnd != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Current period ends ${sub.currentPeriodEnd!.toLocal().toIso8601String().split('T').first}',
                    style: textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    if (sub.status == 'active')
                      EduviaButton(
                        label: 'Pause',
                        size: EduviaButtonSize.sm,
                        variant: EduviaButtonVariant.outline,
                        fullWidth: false,
                        isLoading: _busySubId == sub.id,
                        onPressed: _busySubId != null
                            ? null
                            : () => _runSubscriptionAction(
                                sub.id,
                                () => _billingRemote.pauseParentSubscription(
                                  sub.id,
                                ),
                                'Subscription paused.',
                              ),
                      ),
                    if (sub.status == 'paused')
                      EduviaButton(
                        label: 'Resume',
                        size: EduviaButtonSize.sm,
                        variant: EduviaButtonVariant.outline,
                        fullWidth: false,
                        isLoading: _busySubId == sub.id,
                        onPressed: _busySubId != null
                            ? null
                            : () => _runSubscriptionAction(
                                sub.id,
                                () => _billingRemote.resumeParentSubscription(
                                  sub.id,
                                ),
                                'Subscription resumed.',
                              ),
                      ),
                    if (!sub.cancelAtPeriodEnd && sub.status != 'canceled')
                      EduviaButton(
                        label: 'Cancel',
                        size: EduviaButtonSize.sm,
                        variant: EduviaButtonVariant.ghost,
                        fullWidth: false,
                        onPressed: _busySubId != null
                            ? null
                            : () => _runSubscriptionAction(
                                sub.id,
                                () => _billingRemote.cancelParentSubscription(
                                  sub.id,
                                ),
                                'Subscription scheduled to cancel at period end.',
                              ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildInvoices(BuildContext context) {
    if (_invoices.isEmpty) {
      return const EduviaEmptyState(
        icon: Icons.description_outlined,
        title: 'No invoices yet',
        description:
            'Paid tuition receipts and billing history will appear here once transactions complete.',
      );
    }

    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final inv in _invoices) ...[
          EduviaCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(inv.invoiceNumber, style: textTheme.titleSmall),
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
                      variant: inv.status.toLowerCase() == 'paid'
                          ? EduviaBadgeVariant.primarySoft
                          : EduviaBadgeVariant.secondary,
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
    );
  }
}
