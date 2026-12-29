import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/bloc/payment_methods_cubit.dart';
import 'package:eduvia_mobile/features/billing/presentation/pages/add_payment_method_page.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:eduvia_mobile/router/paths/billing_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:go_router/go_router.dart';

class CheckoutSummaryLine {
  const CheckoutSummaryLine({
    required this.title,
    required this.subtitle,
    required this.amountMinor,
    required this.currency,
  });

  final String title;
  final String subtitle;
  final int amountMinor;
  final String currency;
}

class CheckoutExecutionResult {
  const CheckoutExecutionResult({
    this.requiresActionSecrets = const [],
    this.onAfter3ds,
    this.successMessage,
  });

  final List<String> requiresActionSecrets;
  final Future<void> Function()? onAfter3ds;
  final String? successMessage;
}

class CheckoutPaymentArgs {
  const CheckoutPaymentArgs({
    this.orgId,
    required this.title,
    required this.subtitle,
    required this.lines,
    required this.totalAmountMinor,
    required this.currency,
    required this.confirmButtonLabel,
    required this.onPayWithMethod,
  });

  /// Null for personal (Parent/Tutor) scope; set to active orgId for org SaaS purchases.
  final String? orgId;
  final String title;
  final String subtitle;
  final List<CheckoutSummaryLine> lines;
  final int totalAmountMinor;
  final String currency;
  final String confirmButtonLabel;
  final Future<CheckoutExecutionResult> Function(String paymentMethodId)
      onPayWithMethod;
}

/// Payment Method verification & checkout gate screen.
/// Prompts users with a prominent Add Payment Method action when no cards exist.
class CheckoutPaymentPage extends StatefulWidget {
  const CheckoutPaymentPage({super.key, required this.args});

  final CheckoutPaymentArgs args;

  @override
  State<CheckoutPaymentPage> createState() => _CheckoutPaymentPageState();
}

class _CheckoutPaymentPageState extends State<CheckoutPaymentPage> {
  late final PaymentMethodsCubit _cubit;
  String? _selectedMethodId;
  bool _submitting = false;
  String? _paymentError;

  @override
  void initState() {
    super.initState();
    _cubit = PaymentMethodsCubit(
      sl<BillingRemoteDataSource>(),
      orgId: widget.args.orgId,
    )..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _openAddCard() async {
    final result = await context.push<Object?>(
      BillingPaths.addCard,
      extra: AddPaymentMethodArgs(orgId: widget.args.orgId),
    );
    await _cubit.load();
    if (!mounted) return;
    if (result is SavedPaymentMethod && result.id.isNotEmpty) {
      setState(() => _selectedMethodId = result.id);
    }
  }

  Future<void> _ensureStripePublishableKey() async {
    if (AppConfig.effectiveStripePublishableKey.isNotEmpty) {
      if (Stripe.publishableKey.isEmpty) {
        Stripe.publishableKey = AppConfig.effectiveStripePublishableKey;
        await Stripe.instance.applySettings();
      }
      return;
    }
    try {
      final key = await sl<BillingRemoteDataSource>().fetchStripePublishableKey();
      if (key.isNotEmpty) {
        AppConfig.setRuntimeStripePublishableKey(key);
        Stripe.publishableKey = key;
        await Stripe.instance.applySettings();
      }
    } on Object {
      // Fall back cleanly; StripeException below will surface if still unconfigured.
    }
  }

  Future<void> _handleConfirmPayment() async {
    final methodId = _selectedMethodId ?? _cubit.state.defaultMethod?.id;
    if (methodId == null || methodId.isEmpty || _submitting) return;

    setState(() {
      _submitting = true;
      _paymentError = null;
    });

    try {
      final result = await widget.args.onPayWithMethod(methodId);
      if (result.requiresActionSecrets.any((s) => s.trim().isNotEmpty)) {
        await _ensureStripePublishableKey();
      }
      for (final secret in result.requiresActionSecrets) {
        if (secret.trim().isNotEmpty) {
          await Stripe.instance.handleNextAction(secret);
        }
      }
      if (result.requiresActionSecrets.isNotEmpty && result.onAfter3ds != null) {
        await result.onAfter3ds!();
      }

      if (!mounted) return;
      showSnackBar(
        context,
        result.successMessage ?? 'Payment completed successfully.',
      );
      context.pop(true);
    } on StripeException catch (err) {
      if (!mounted) return;
      setState(() {
        _paymentError =
            err.error.localizedMessage ??
            err.error.message ??
            'Card authentication was cancelled or declined.';
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() => _paymentError = err.toString());
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final totalFormatted = formatMinorCurrency(
      widget.args.totalAmountMinor,
      widget.args.currency,
    );

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              EduviaHeader(
                title: widget.args.title,
                subtitle: widget.args.subtitle,
                showBackButton: true,
              ),
              Expanded(
                child: BlocConsumer<PaymentMethodsCubit, PaymentMethodsState>(
                  listener: (context, state) {
                    if (_selectedMethodId == null && state.defaultMethod != null) {
                      setState(
                        () => _selectedMethodId = state.defaultMethod!.id,
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state.loading && state.paymentMethods.isEmpty) {
                      return const Loader(message: 'Checking payment methods…');
                    }

                    final activeId =
                        _selectedMethodId ?? state.defaultMethod?.id;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          EduviaCard(
                            highlighted: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order summary',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                for (final line in widget.args.lines) ...[
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              line.title,
                                              style: textTheme.titleSmall,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              line.subtitle,
                                              style: textTheme.bodySmall?.copyWith(
                                                color: pallet.mutedForeground,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        formatMinorCurrency(
                                          line.amountMinor,
                                          line.currency,
                                        ),
                                        style: textTheme.titleSmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                ],
                                Divider(color: pallet.border),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Text(
                                      'Total due now',
                                      style: textTheme.titleMedium,
                                    ),
                                    const Spacer(),
                                    Text(
                                      totalFormatted,
                                      style: textTheme.titleLarge?.copyWith(
                                        color: pallet.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Text(
                                'Payment method',
                                style: textTheme.titleMedium,
                              ),
                              const Spacer(),
                              if (state.paymentMethods.isNotEmpty)
                                TextButton.icon(
                                  onPressed: _openAddCard,
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text('Add card'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (_paymentError != null || state.errorMessage != null) ...[
                            EduviaCard(
                              borderColor: pallet.destructive.withValues(alpha: 0.5),
                              child: Text(
                                _paymentError ?? state.errorMessage!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: pallet.destructive,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (state.paymentMethods.isEmpty)
                            EduviaCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: pallet.primary.withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.credit_card_outlined,
                                      color: pallet.primary,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'No saved payment method yet',
                                    style: textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Add a debit or credit card to complete your payment safely.',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: pallet.mutedForeground,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 18),
                                  EduviaButton(
                                    label: 'Add payment method',
                                    icon: Icons.add_card_outlined,
                                    onPressed: _openAddCard,
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            for (final method in state.paymentMethods) ...[
                              _SavedCardTile(
                                method: method,
                                selected: method.id == activeId,
                                onTap: () => setState(
                                  () => _selectedMethodId = method.id,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            const SizedBox(height: 14),
                            EduviaButton(
                              label:
                                  '${widget.args.confirmButtonLabel} · $totalFormatted',
                              loadingLabel: 'Processing payment…',
                              icon: Icons.lock_outline_rounded,
                              isLoading: _submitting,
                              onPressed: activeId == null
                                  ? null
                                  : _handleConfirmPayment,
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedCardTile extends StatelessWidget {
  const _SavedCardTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final SavedPaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaCard(
      onTap: onTap,
      highlighted: selected,
      borderColor: selected ? pallet.primary : pallet.border,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 30,
            decoration: BoxDecoration(
              color: pallet.secondary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.credit_card_rounded,
              size: 18,
              color: pallet.primary,
            ),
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
                  'Expires ${method.expiryLabel}${method.cardholderName != null ? ' · ${method.cardholderName}' : ''}',
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected ? pallet.primary : pallet.mutedForeground,
          ),
        ],
      ),
    );
  }
}
