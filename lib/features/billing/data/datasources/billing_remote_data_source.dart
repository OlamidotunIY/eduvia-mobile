import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';

class BillingRemoteDataSource {
  const BillingRemoteDataSource(this._client);

  final ApiClient _client;

  String _pmBasePath(String? orgId) => orgId == null || orgId.isEmpty
      ? '/billing/payment-methods'
      : '/orgs/$orgId/billing/payment-methods';

  Future<String> fetchStripePublishableKey() async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/billing/payment-methods/config',
      );
      return response.data?['publishableKey']?.toString().trim() ?? '';
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<PaymentMethodsSnapshot> listPaymentMethods({String? orgId}) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        _pmBasePath(orgId),
      );
      return PaymentMethodsSnapshot.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<SetupIntentTicket> createSetupIntent({String? orgId}) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '${_pmBasePath(orgId)}/setup-intent',
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response creating payment setup intent.');
      }
      return SetupIntentTicket.fromJson(data);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<SavedPaymentMethod> confirmPaymentMethod({
    required String paymentMethodId,
    String? orgId,
    bool setDefault = true,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '${_pmBasePath(orgId)}/${Uri.encodeComponent(paymentMethodId)}/confirm',
        data: {'setDefault': setDefault},
      );
      return SavedPaymentMethod.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<PaymentMethodsSnapshot> setDefaultPaymentMethod({
    required String paymentMethodId,
    String? orgId,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '${_pmBasePath(orgId)}/${Uri.encodeComponent(paymentMethodId)}/default',
      );
      return PaymentMethodsSnapshot.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<PaymentMethodsSnapshot> detachPaymentMethod({
    required String paymentMethodId,
    String? orgId,
  }) async {
    try {
      final response = await _client.dio.delete<Map<String, dynamic>>(
        '${_pmBasePath(orgId)}/${Uri.encodeComponent(paymentMethodId)}',
      );
      return PaymentMethodsSnapshot.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<ParentChildProfile>> listMyChildren() async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/users/parents/students',
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map>()
          .map((item) => ParentChildProfile.fromJson(item.cast<String, dynamic>()))
          .where((c) => c.id.isNotEmpty)
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<ParentChildProfile> registerChild({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String dateOfBirth,
    String? gradeLevel,
    String? countryCode,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/users/parents/students',
        data: {
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'dateOfBirth': dateOfBirth,
          if (gradeLevel != null && gradeLevel.trim().isNotEmpty)
            'gradeLevel': gradeLevel.trim(),
          if (countryCode != null && countryCode.trim().isNotEmpty)
            'countryCode': countryCode.trim().toUpperCase(),
        },
      );
      return ParentChildProfile.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<ParentSubscriptionRecord>> listParentSubscriptions() async {
    try {
      final response = await _client.dio.get<List<dynamic>>('/subscriptions');
      final list = response.data ?? const [];
      return list
          .whereType<Map>()
          .map(
            (item) =>
                ParentSubscriptionRecord.fromJson(item.cast<String, dynamic>()),
          )
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> cancelParentSubscription(String id, {String? reason}) async {
    try {
      await _client.dio.post<void>(
        '/subscriptions/$id/cancel',
        data: {if (reason != null) 'reason': reason},
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> pauseParentSubscription(String id) async {
    try {
      await _client.dio.post<void>('/subscriptions/$id/pause');
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> resumeParentSubscription(String id) async {
    try {
      await _client.dio.post<void>('/subscriptions/$id/resume');
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<BillingInvoiceRecord>> listParentInvoices() async {
    try {
      final response = await _client.dio.get<List<dynamic>>('/billing/history');
      final list = response.data ?? const [];
      return list
          .whereType<Map>()
          .map((e) => BillingInvoiceRecord.fromJson(e.cast<String, dynamic>()))
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<BatchCheckoutResponse> createBatchTuitionCheckout({
    required String orgId,
    required List<ChildPlanSelection> selections,
    required String paymentMethodId,
    String? classroomId,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/subscriptions/batch-checkout',
        data: {
          'paymentMethodId': paymentMethodId,
          'items': selections
              .map(
                (s) => {
                  'orgId': orgId,
                  'planId': s.plan.id,
                  'studentId': s.child.id,
                  'subjectId':
                      s.subjectId ??
                      s.plan.subjectId ??
                      (s.plan.subjectIds.isNotEmpty
                          ? s.plan.subjectIds.first
                          : ''),
                  if (classroomId != null) 'classroomId': classroomId,
                  'extraLessonsPerWeek': s.extraLessonsPerWeek,
                  'selectedFormat': s.selectedFormat,
                  if (s.discountCode.trim().isNotEmpty)
                    'discountCode': s.discountCode.trim(),
                },
              )
              .toList(growable: false),
        },
      );
      return BatchCheckoutResponse.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> confirmBatchTuitionCheckout(List<String> subscriptionIds) async {
    try {
      await _client.dio.post<void>(
        '/subscriptions/batch-confirm',
        data: {'subscriptionIds': subscriptionIds},
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<OrgBillingAccountSummary> getOrgBillingAccount(String orgId) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/orgs/$orgId/billing',
      );
      return OrgBillingAccountSummary.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<PlatformPlanTierSummary>> getOrgPlatformPlanCatalog(
    String orgId,
  ) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/orgs/$orgId/billing/plans',
      );
      final raw = response.data?['tiers'];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map(
            (e) => PlatformPlanTierSummary.fromJson(e.cast<String, dynamic>()),
          )
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> getOrgAiQuota(String orgId) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/orgs/$orgId/billing/ai-quota',
      );
      return response.data ?? const {};
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<TuitionPlanOption>> listOrgTuitionPlans(String orgId) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/orgs/$orgId/subscription-plans',
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map>()
          .map((e) => TuitionPlanOption.fromJson(e.cast<String, dynamic>()))
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<List<BillingInvoiceRecord>> listOrgInvoices(String orgId) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        '/orgs/$orgId/billing/invoices',
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map>()
          .map((e) => BillingInvoiceRecord.fromJson(e.cast<String, dynamic>()))
          .toList(growable: false);
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> createOrgPlatformSubscriptionIntent({
    required String orgId,
    required String tier,
    required String billingCycle,
    required String paymentMethodId,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/orgs/$orgId/billing/platform-subscription/checkout-intent',
        data: {
          'tier': tier,
          'billingCycle': billingCycle,
          'paymentMethodId': paymentMethodId,
        },
      );
      return response.data ?? const {};
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> confirmOrgPlatformSubscription(String orgId) async {
    try {
      await _client.dio.post<void>(
        '/orgs/$orgId/billing/platform-subscription/confirm',
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
