import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_country_picker_field.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/config/app_config.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/bloc/payment_methods_cubit.dart';
import 'package:eduvia_mobile/features/billing/presentation/widgets/card_input_formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Eduvia-designed card addition page with dedicated inputs for cardholder
/// name, card number, expiry date, and CVV, tokenized through Stripe.
class AddPaymentMethodPage extends StatefulWidget {
  const AddPaymentMethodPage({super.key, this.args});

  final AddPaymentMethodArgs? args;

  @override
  State<AddPaymentMethodPage> createState() => _AddPaymentMethodPageState();
}

class _AddPaymentMethodPageState extends State<AddPaymentMethodPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();
  final _postalController = TextEditingController();
  late final PaymentMethodsCubit _cubit;

  String _countryCode = 'NG';
  String? _detectedBrand;
  bool _setDefault = true;
  bool _resolvingStripeKey = false;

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
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    _postalController.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parsedExpiry = parseCardExpiry(_expiryController.text);
    if (parsedExpiry == null) {
      showSnackBar(context, 'Enter a valid expiry date in MM/YY format.');
      return;
    }

    final SavedPaymentMethod? saved = await _cubit.saveCardDetails(
      cardNumber: _cardNumberController.text,
      expirationMonth: parsedExpiry.month,
      expirationYear: parsedExpiry.year,
      cvc: _cvcController.text,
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
    final inputDefaults =
        inputStyles?.outlined ?? Theme.of(context).inputDecorationTheme;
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
                            if (stripeMissing) ...[
                              EduviaCard(
                                borderColor: pallet.destructive.withValues(alpha: 0.5),
                                child: Text(
                                  'Stripe publishable key is not configured for this build (STRIPE_PUBLISHABLE_KEY).',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.destructive,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            if (state.errorMessage != null) ...[
                              EduviaCard(
                                borderColor: pallet.destructive.withValues(alpha: 0.5),
                                child: Text(
                                  state.errorMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.destructive,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            Text('Cardholder name', style: textTheme.labelLarge),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.creditCardName],
                              decoration: const InputDecoration(
                                hintText: 'Name printed on card',
                              ).applyDefaults(inputDefaults),
                              validator: (val) =>
                                  val == null || val.trim().length < 2
                                  ? 'Enter the cardholder name'
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            Text('Card number', style: textTheme.labelLarge),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _cardNumberController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.creditCardNumber],
                              inputFormatters: [CardNumberInputFormatter()],
                              decoration: InputDecoration(
                                hintText: '1234 5678 9012 3456',
                                prefixIcon: Icon(
                                  Icons.credit_card_outlined,
                                  color: pallet.mutedForeground,
                                  size: 20,
                                ),
                                suffix: _detectedBrand != null
                                    ? Text(
                                        _detectedBrand!,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: pallet.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      )
                                    : null,
                              ).applyDefaults(inputDefaults),
                              onChanged: (value) {
                                final brand = detectCardBrandLabel(value);
                                if (brand != _detectedBrand) {
                                  setState(() => _detectedBrand = brand);
                                }
                              },
                              validator: (val) {
                                final digits =
                                    (val ?? '').replaceAll(RegExp(r'\D'), '');
                                if (digits.isEmpty) {
                                  return 'Enter your card number';
                                }
                                if (!isValidLuhnCardNumber(digits)) {
                                  return 'Enter a valid card number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Expiry date',
                                        style: textTheme.labelLarge,
                                      ),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _expiryController,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.creditCardExpirationDate,
                                        ],
                                        inputFormatters: [
                                          CardExpiryInputFormatter(),
                                        ],
                                        decoration: const InputDecoration(
                                          hintText: 'MM/YY',
                                        ).applyDefaults(inputDefaults),
                                        validator: (val) {
                                          final text = (val ?? '').trim();
                                          if (text.isEmpty) {
                                            return 'Enter expiry';
                                          }
                                          if (parseCardExpiry(text) == null) {
                                            return 'Invalid MM/YY';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('CVV', style: textTheme.labelLarge),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _cvcController,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.creditCardSecurityCode,
                                        ],
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                          LengthLimitingTextInputFormatter(4),
                                        ],
                                        decoration: const InputDecoration(
                                          hintText: '123',
                                        ).applyDefaults(inputDefaults),
                                        validator: (val) {
                                          final digits = (val ?? '').trim();
                                          if (digits.length < 3 ||
                                              digits.length > 4) {
                                            return 'Invalid CVV';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
                                        ).applyDefaults(inputDefaults),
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
