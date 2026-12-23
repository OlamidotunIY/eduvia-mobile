import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

@immutable
class PaymentMethodsState {
  const PaymentMethodsState({
    this.loading = false,
    this.mutating = false,
    this.defaultPaymentMethodId,
    this.paymentMethods = const [],
    this.errorMessage,
  });

  final bool loading;
  final bool mutating;
  final String? defaultPaymentMethodId;
  final List<SavedPaymentMethod> paymentMethods;
  final String? errorMessage;

  SavedPaymentMethod? get defaultMethod {
    for (final method in paymentMethods) {
      if (method.isDefault || method.id == defaultPaymentMethodId) {
        return method;
      }
    }
    return paymentMethods.isNotEmpty ? paymentMethods.first : null;
  }

  PaymentMethodsState copyWith({
    bool? loading,
    bool? mutating,
    String? defaultPaymentMethodId,
    List<SavedPaymentMethod>? paymentMethods,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PaymentMethodsState(
      loading: loading ?? this.loading,
      mutating: mutating ?? this.mutating,
      defaultPaymentMethodId:
          defaultPaymentMethodId ?? this.defaultPaymentMethodId,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class PaymentMethodsCubit extends Cubit<PaymentMethodsState> {
  PaymentMethodsCubit(this._remote, {this.orgId})
    : super(const PaymentMethodsState());

  final BillingRemoteDataSource _remote;
  final String? orgId;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final snapshot = await _remote.listPaymentMethods(orgId: orgId);
      emit(
        state.copyWith(
          loading: false,
          defaultPaymentMethodId: snapshot.defaultPaymentMethodId,
          paymentMethods: snapshot.paymentMethods,
        ),
      );
    } on Object catch (err) {
      emit(state.copyWith(loading: false, errorMessage: err.toString()));
    }
  }

  Future<SavedPaymentMethod?> saveCardDetails({
    required String cardNumber,
    required int expirationMonth,
    required int expirationYear,
    required String cvc,
    required String cardholderName,
    String? postalCode,
    String? countryCode,
    bool setDefault = true,
  }) async {
    emit(state.copyWith(mutating: true, clearError: true));
    try {
      final ticket = await _remote.createSetupIntent(orgId: orgId);
      await Stripe.instance.dangerouslyUpdateCardDetails(
        CardDetails(
          number: cardNumber.replaceAll(RegExp(r'\D'), ''),
          expirationMonth: expirationMonth,
          expirationYear: expirationYear,
          cvc: cvc.trim(),
        ),
      );
      final setupIntent = await Stripe.instance.confirmSetupIntent(
        paymentIntentClientSecret: ticket.clientSecret,
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              name: cardholderName.trim(),
              address: Address(
                city: null,
                country: countryCode?.trim().toUpperCase(),
                line1: null,
                line2: null,
                postalCode: postalCode?.trim().isNotEmpty == true
                    ? postalCode!.trim()
                    : null,
                state: null,
              ),
            ),
          ),
        ),
      );

      final pmId = setupIntent.paymentMethodId;
      if (pmId.isEmpty) {
        throw StateError('Stripe did not return a saved payment method ID.');
      }

      final saved = await _remote.confirmPaymentMethod(
        paymentMethodId: pmId,
        orgId: orgId,
        setDefault: setDefault,
      );
      await load();
      emit(state.copyWith(mutating: false));
      return saved;
    } on StripeException catch (err) {
      final msg =
          err.error.localizedMessage ??
          err.error.message ??
          'Card verification failed. Check your details and try again.';
      emit(state.copyWith(mutating: false, errorMessage: msg));
      return null;
    } on StripeError catch (err) {
      emit(state.copyWith(mutating: false, errorMessage: err.message));
      return null;
    } on Object catch (err) {
      emit(state.copyWith(mutating: false, errorMessage: err.toString()));
      return null;
    } finally {
      try {
        await Stripe.instance.dangerouslyUpdateCardDetails(CardDetails());
      } on Object {
        // Ignore cleanup failure when resetting native card state.
      }
    }
  }

  Future<void> setDefault(String paymentMethodId) async {
    emit(state.copyWith(mutating: true, clearError: true));
    try {
      final snapshot = await _remote.setDefaultPaymentMethod(
        paymentMethodId: paymentMethodId,
        orgId: orgId,
      );
      emit(
        state.copyWith(
          mutating: false,
          defaultPaymentMethodId: snapshot.defaultPaymentMethodId,
          paymentMethods: snapshot.paymentMethods,
        ),
      );
    } on Object catch (err) {
      emit(state.copyWith(mutating: false, errorMessage: err.toString()));
    }
  }

  Future<void> removeCard(String paymentMethodId) async {
    emit(state.copyWith(mutating: true, clearError: true));
    try {
      final snapshot = await _remote.detachPaymentMethod(
        paymentMethodId: paymentMethodId,
        orgId: orgId,
      );
      emit(
        state.copyWith(
          mutating: false,
          defaultPaymentMethodId: snapshot.defaultPaymentMethodId,
          paymentMethods: snapshot.paymentMethods,
        ),
      );
    } on Object catch (err) {
      emit(state.copyWith(mutating: false, errorMessage: err.toString()));
    }
  }
}
