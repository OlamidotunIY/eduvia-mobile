import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_country_picker_field.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/bloc/payment_methods_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:go_router/go_router.dart';

class AddPaymentMethodArgs {
  const AddPaymentMethodArgs({
    this.orgId,
    this.title,
    this.subtitle,
  });

  final String? orgId;
  final String? title;
  final String? subtitle;
}

/// Eduvia-designed card addition page where only the sensitive card number,
/// expiry, and CVC input fields are hosted via Stripe's [CardField].
class AddPaymentMethodPage extends StatefulWidget {
  const AddPaymentMethodPage({super.key, this.args});

  final AddPaymentMethodArgs? args;

  @override
  State<AddPaymentMethodPage> createState() => _AddPaymentMethodPageState();
}

class _AddPaymentMethodPageState extends State<AddPaymentMethodPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _postalController = TextEditingController();
  late final PaymentMethodsCubit _cubit;

  String _countryCode = 'NG';
  bool _setDefault = true;
  bool _resolvingStripeKey = false;
  CardFieldInputDetails? _cardDetails;

  @override
  void initState() {
    super.initState();
    _cubit = PaymentMethodsCubit(
      sl<BillingRemoteDataSource>(),
      orgId: widget.args?.orgId,
    );
    _ensureStripePublishableKey();
  }

  Future<void> _ensureStripePublishableKey() async {
    if (AppConfig.effectiveStripePublishableKey.isNotEmpty) return;
    if (mounted) setState(() => _resolvingStripeKey = true);
    try {
      final key = await sl<BillingRemoteDataSource>().fetchStripePublishableKey();
      if (key.isNotEmpty) {
        AppConfig.setRuntimeStripePublishableKey(key);
        Stripe.publishableKey = key;
        await Stripe.instance.applySettings();
      }
    } on Object {
      // Fall back cleanly to missing-key banner if config endpoint is unavailable.
    } finally {
      if (mounted) setState(() => _resolvingStripeKey = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _postalController.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!(_cardDetails?.complete ?? false)) {
      showSnackBar(context, 'Please enter your complete card number, expiry, and CVC.');
      return;
    }

    final SavedPaymentMethod? saved = await _cubit.saveCardFromField(
      cardholderName: _nameController.text,
      postalCode: _postalController.text,
      countryCode: _countryCode,
      setDefault: _setDefault,
    );

    if (!mounted) return;
    if (saved != null) {
      showSnackBar(
        context,
        '${saved.displayBrand} ending in ${saved.last4} saved.',
      );
      context.pop(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final inputStyles = Theme.of(context).extension<AppInputStyles>();
    final stripeMissing =
        !_resolvingStripeKey &&
        AppConfig.effectiveStripePublishableKey.isEmpty;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              EduviaHeader(
                title: widget.args?.title ?? 'Add payment method',
                subtitle:
                    widget.args?.subtitle ??
                    'Save a debit or credit card securely',
                showBackButton: true,
              ),
              Expanded(
                child: BlocBuilder<PaymentMethodsCubit, PaymentMethodsState>(
                  builder: (context, state) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            EduviaCard(
                              highlighted: true,
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: pallet.primary.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.verified_user_outlined,
                                      color: pallet.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Protected by Stripe',
                                              style: textTheme.titleSmall,
                                            ),
                                            const SizedBox(width: 8),
                                            const EduviaBadge(
                                              label: 'TLS Encrypted',
                                              variant: EduviaBadgeVariant.primarySoft,
                                              compact: true,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Card digits never touch Eduvia servers and can be reused across tuition and academy plans.',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: pallet.mutedForeground,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (stripeMissing) ...[
                              const SizedBox(height: 16),
                              EduviaCard(
                                borderColor: pallet.destructive.withValues(alpha: 0.5),
                                child: Text(
                                  'Stripe publishable key is not configured for this build (STRIPE_PUBLISHABLE_KEY).',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.destructive,
                                  ),
                                ),
                              ),
                            ],
                            if (state.errorMessage != null) ...[
                              const SizedBox(height: 16),
                              EduviaCard(
                                borderColor: pallet.destructive.withValues(alpha: 0.5),
                                child: Text(
                                  state.errorMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.destructive,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Text('Cardholder name', style: textTheme.labelLarge),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                hintText: 'Name printed on card',
                              ).applyDefaults(
                                inputStyles?.outlined ??
                                    Theme.of(context).inputDecorationTheme,
                              ),
                              validator: (val) =>
                                  val == null || val.trim().length < 2
                                  ? 'Enter the cardholder name'
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            Text('Card details', style: textTheme.labelLarge),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: pallet.isDark
                                    ? pallet.input.withValues(alpha: 0.35)
                                    : pallet.card,
                                borderRadius: BorderRadius.circular(AppRadius.lg),
                                border: Border.all(
                                  color: (_cardDetails?.complete ?? false)
                                      ? pallet.primary
                                      : pallet.border,
                                ),
                              ),
                              child: _resolvingStripeKey
                                  ? const SizedBox(
                                      height: 44,
                                      child: Center(
                                        child: SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                    )
                                  : stripeMissing
                                  ? SizedBox(
                                      height: 44,
                                      child: Center(
                                        child: Text(
                                          'Stripe Card Input unavailable',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: pallet.mutedForeground,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Theme(
                                      data: Theme.of(context).copyWith(
                                        inputDecorationTheme:
                                            InputDecorationTheme(
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                          hintStyle: TextStyle(
                                            color: pallet.mutedForeground,
                                          ),
                                        ),
                                      ),
                                      child: CardField(
                                        enablePostalCode: false,
                                        style: TextStyle(
                                          color: pallet.foreground,
                                          fontSize: 15,
                                        ),
                                        onCardChanged: (card) {
                                          setState(() => _cardDetails = card);
                                        },
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: EduviaCountryPickerField(
                                    selectedCode: _countryCode,
                                    label: 'Billing country',
                                    onChanged: (code) => setState(
                                      () => _countryCode = code,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Postal code', style: textTheme.labelLarge),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _postalController,
                                        decoration: const InputDecoration(
                                          hintText: 'Optional',
                                        ).applyDefaults(
                                          inputStyles?.outlined ??
                                              Theme.of(context)
                                                  .inputDecorationTheme,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            EduviaCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              child: SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  'Set as default payment method',
                                  style: textTheme.titleSmall,
                                ),
                                subtitle: Text(
                                  'Use automatically for renewals & enrollments',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                                value: _setDefault,
                                onChanged: (val) =>
                                    setState(() => _setDefault = val),
                              ),
                            ),
                            const SizedBox(height: 24),
                            EduviaButton(
                              label: 'Save payment method',
                              loadingLabel: 'Securing card…',
                              icon: Icons.lock_outline_rounded,
                              isLoading: state.mutating,
                              onPressed:
                                  (_resolvingStripeKey || stripeMissing)
                                  ? null
                                  : _submit,
                            ),
                          ],
                        ),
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
