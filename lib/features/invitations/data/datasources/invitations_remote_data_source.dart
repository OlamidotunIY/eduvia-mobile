import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/invitations/domain/entities/invitation_entities.dart';

class InvitationsRemoteDataSource {
  const InvitationsRemoteDataSource(this._client);

  final ApiClient _client;

  Future<OrganizationInvitePreview> getOrganizationInvitePreview(
    String token,
  ) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/organizations/invitations/${Uri.encodeComponent(token)}',
      );
      return OrganizationInvitePreview.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<String> acceptOrganizationInvite(String token) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/organizations/invitations/${Uri.encodeComponent(token)}/accept',
      );
      return response.data?['orgId']?.toString() ?? '';
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> declineOrganizationInvite(String token) async {
    try {
      await _client.dio.post<void>(
        '/organizations/invitations/${Uri.encodeComponent(token)}/decline',
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<ParentInvitePreview> getParentInvitePreview(String token) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/public/parent-invitations/${Uri.encodeComponent(token)}',
      );
      return ParentInvitePreview.fromJson(response.data ?? const {});
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> declineParentInvite(String token) async {
    try {
      await _client.dio.post<void>(
        '/parent-invitations/${Uri.encodeComponent(token)}/decline',
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<BatchCheckoutResponse> createParentInviteBatchCheckout({
    required String token,
    required List<ChildPlanSelection> selections,
    String? paymentMethodId,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/parent-invitations/${Uri.encodeComponent(token)}/batch-checkout',
        data: {
          if (paymentMethodId != null && paymentMethodId.isNotEmpty)
            'paymentMethodId': paymentMethodId,
          'items': selections
              .map(
                (s) => {
                  'studentId': s.child.id,
                  'planId': s.plan.isInviteOffer ? 'invite_offer' : s.plan.id,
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

  Future<void> completeParentInviteBatch({
    required String token,
    required List<ChildPlanSelection> selections,
    required List<BatchCheckoutLineResult> checkoutItems,
  }) async {
    final subByStudent = {
      for (final item in checkoutItems) item.studentId: item.subscriptionId,
    };
    try {
      await _client.dio.post<void>(
        '/parent-invitations/${Uri.encodeComponent(token)}/complete-batch',
        data: {
          'items': selections
              .map(
                (s) => {
                  'studentId': s.child.id,
                  if ((subByStudent[s.child.id] ?? '').isNotEmpty)
                    'subscriptionId': subByStudent[s.child.id],
                  'planId': s.plan.id,
                },
              )
              .toList(growable: false),
        },
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
