import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/bloc/payment_methods_cubit.dart';
import 'package:eduvia_mobile/features/billing/presentation/pages/add_payment_method_page.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_preference_controls.dart';
import 'package:eduvia_mobile/router/paths/billing_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Shared Payment Methods + General Payment Preferences section used in both
/// personal Tuition & Billing and Organization Plan & Wallet.
class PaymentMethodsSection extends StatefulWidget {
  const PaymentMethodsSection({
    super.key,
    this.orgId,
    this.showGeneralPaymentPreferences = true,
  });

  final String? orgId;
  final bool showGeneralPaymentPreferences;

  @override
  State<PaymentMethodsSection> createState() => _PaymentMethodsSectionState();
}

class _PaymentMethodsSectionState extends State<PaymentMethodsSection> {
  late final PaymentMethodsCubit _cubit;
  bool _autopayEnabled = false;
  bool _savingPrefs = false;

  @override
  void initState() {
    super.initState();
    _cubit = PaymentMethodsCubit(
      sl<BillingRemoteDataSource>(),
      orgId: widget.orgId,
    )..load();
  }

  @override
  void didUpdateWidget(covariant PaymentMethodsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.orgId != widget.orgId) {
      _cubit.load();
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openAddCard() async {
    final saved = await context.push<Object?>(
      BillingPaths.addCard,
      extra: AddPaymentMethodArgs(
        orgId: widget.orgId,
        title: widget.orgId != null
            ? 'Add organization card'
            : 'Add payment method',
      ),
    );
    if (!mounted) return;
    if (saved != null) {
      await _cubit.load();
    }
  }

  Future<void> _updateCurrency(String currency) async {
    setState(() => _savingPrefs = true);
    try {
      await context.read<UserSettingsCubit>().patchSettings({
        'paymentMethods': {
          'autopayEnabled': _autopayEnabled,
          'defaultCurrency': currency,
        },
      });
      if (mounted) {
        showSnackBar(context, 'Preferred billing currency updated to $currency.');
      }
    } on Object catch (err) {
      if (mounted) showSnackBar(context, err.toString());
    } finally {
      if (mounted) setState(() => _savingPrefs = false);
    }
  }

  Future<void> _toggleAutopay(bool enabled, String currentCurrency) async {
    setState(() {
      _autopayEnabled = enabled;
      _savingPrefs = true;
    });
    try {
      await context.read<UserSettingsCubit>().patchSettings({
        'paymentMethods': {
          'autopayEnabled': enabled,
          'defaultCurrency': currentCurrency,
        },
      });
    } on Object catch (err) {
      if (mounted) {
        setState(() => _autopayEnabled = !enabled);
        showSnackBar(context, err.toString());
      }
    } finally {
      if (mounted) setState(() => _savingPrefs = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final settingsState = context.watch<UserSettingsCubit>().state;
    final settings = settingsState is UserSettingsLoaded
        ? settingsState.settings
        : null;
    final preferredCurrency = settings?.defaultCurrency ?? 'USD';

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<PaymentMethodsCubit, PaymentMethodsState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EduviaSectionHeader(
                title: 'Saved cards',
                actionLabel: 'Add card',
                onAction: _openAddCard,
              ),
              const SizedBox(height: 10),
              if (state.loading && state.paymentMethods.isEmpty)
                const Loader(message: 'Loading saved payment methods…')
              else if (state.paymentMethods.isEmpty)
                Column(
                  children: [
                    const EduviaEmptyState(
                      icon: Icons.credit_card_outlined,
                      title: 'No saved payment methods',
                      description:
                          'Save a card once for faster enrollments, renewals, and plan upgrades.',
                    ),
                    const SizedBox(height: 16),
                    EduviaButton(
                      label: 'Add payment method',
                      icon: Icons.add_card_outlined,
                      onPressed: _openAddCard,
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    for (final method in state.paymentMethods) ...[
                      _SavedCardManagementTile(
                        method: method,
                        busy: state.mutating,
                        onSetDefault: method.isDefault
                            ? null
                            : () => _cubit.setDefault(method.id),
                        onRemove: () => _confirmRemove(method),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 6),
                    EduviaButton(
                      label: 'Add another card',
                      variant: EduviaButtonVariant.outline,
                      icon: Icons.add_rounded,
                      onPressed: _openAddCard,
                    ),
                  ],
                ),
              if (widget.showGeneralPaymentPreferences && settings != null) ...[
                const SizedBox(height: 24),
                const EduviaSectionHeader(title: 'General payment settings'),
                const SizedBox(height: 10),
                EduviaGroupedCard(
                  children: [
                    ProfileSwitchRow(
                      icon: Icons.autorenew_rounded,
                      title: 'AutoPay renewals',
                      subtitle:
                          'Charge default card automatically on billing cycle dates',
                      value: _autopayEnabled,
                      loading: _savingPrefs,
                      onChanged: (v) => _toggleAutopay(v, preferredCurrency),
                    ),
                    Divider(height: 1, color: pallet.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.currency_exchange_rounded,
                            color: pallet.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Preferred currency',
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  'Default display & billing preference',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DropdownButton<String>(
                            value: const ['USD', 'GBP', 'EUR', 'NGN', 'CAD']
                                    .contains(preferredCurrency)
                                ? preferredCurrency
                                : 'USD',
                            underline: const SizedBox.shrink(),
                            items: const [
                              DropdownMenuItem(value: 'USD', child: Text('USD')),
                              DropdownMenuItem(value: 'NGN', child: Text('NGN')),
                              DropdownMenuItem(value: 'GBP', child: Text('GBP')),
                              DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                              DropdownMenuItem(value: 'CAD', child: Text('CAD')),
                            ],
                            onChanged: _savingPrefs
                                ? null
                                : (val) {
                                    if (val != null) _updateCurrency(val);
                                  },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmRemove(SavedPaymentMethod method) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove saved card?'),
        content: Text(
          'Remove ${method.displayBrand} ending in ${method.last4} from this account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _cubit.removeCard(method.id);
    }
  }
}

class _SavedCardManagementTile extends StatelessWidget {
  const _SavedCardManagementTile({
    required this.method,
    required this.busy,
    this.onSetDefault,
    required this.onRemove,
  });

  final SavedPaymentMethod method;
  final bool busy;
  final VoidCallback? onSetDefault;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 32,
            decoration: BoxDecoration(
              color: pallet.secondary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(Icons.credit_card_rounded, color: pallet.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${method.displayBrand} •••• ${method.last4}',
                      style: textTheme.titleSmall,
                    ),
                    if (method.isDefault) ...[
                      const SizedBox(width: 8),
                      const EduviaBadge(
                        label: 'Default',
                        variant: EduviaBadgeVariant.primarySoft,
                        compact: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Expires ${method.expiryLabel}',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            enabled: !busy,
            onSelected: (value) {
              if (value == 'default') onSetDefault?.call();
              if (value == 'remove') onRemove();
            },
            itemBuilder: (_) => [
              if (!method.isDefault)
                const PopupMenuItem(
                  value: 'default',
                  child: Text('Set as default'),
                ),
              const PopupMenuItem(
                value: 'remove',
                child: Text('Remove card'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
