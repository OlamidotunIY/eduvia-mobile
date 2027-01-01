/// Purpose: Remote data source for standalone Mobile Organization Admin pages (Members, Roles, Applications, Parents & Invites, and Wallet & Payouts).
/// Responsibilities: Wraps Dio calls to /organizations/:orgId/* and /orgs/:orgId/* endpoints with normalized ServerException error mapping.
/// Non-responsibilities: Does not hold UI state or perform RBAC gating.
/// Collaborators: ApiClient, OrgTeamMembersPage, OrgRolesPermissionsPage, OrgApplicationsPage, OrgParentsInvitesPage, OrgWalletPayoutsPage.
import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';

class OrgAdminRemoteDataSource {
  const OrgAdminRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<Map<String, dynamic>>> _getList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      final data = response.data ?? const [];
      return data
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(growable: false);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<Map<String, dynamic>> _getMap(String path) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(path);
      return response.data ?? const {};
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  // Members & Invitations
  Future<List<Map<String, dynamic>>> listMembers(String orgId) =>
      _getList('/organizations/$orgId/members');

  Future<void> inviteMember({
    required String orgId,
    required String inviteeEmail,
    required String role,
  }) async {
    try {
      await _client.dio.post<dynamic>(
        '/organizations/$orgId/invitations',
        data: {
          'inviteeEmail': inviteeEmail.trim().toLowerCase(),
          'role': role,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  // Roles & Permissions
  Future<List<Map<String, dynamic>>> listRoles(String orgId) =>
      _getList('/organizations/$orgId/roles');

  Future<List<Map<String, dynamic>>> listPermissions(String orgId) =>
      _getList('/organizations/$orgId/permissions');

  // Teacher Applications
  Future<List<Map<String, dynamic>>> listApplications(
    String orgId, {
    String? status,
  }) =>
      _getList(
        '/organizations/$orgId/applications',
        queryParameters:
            status != null && status.isNotEmpty ? {'status': status} : null,
      );

  Future<void> approveApplication({
    required String orgId,
    required String applicationId,
    String? role,
  }) async {
    try {
      await _client.dio.post<dynamic>(
        '/organizations/$orgId/applications/$applicationId/approve',
        data: {if (role != null && role.isNotEmpty) 'role': role},
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> rejectApplication({
    required String orgId,
    required String applicationId,
    String? reason,
  }) async {
    try {
      await _client.dio.post<dynamic>(
        '/organizations/$orgId/applications/$applicationId/reject',
        data: {
          if (reason != null && reason.trim().isNotEmpty)
            'reason': reason.trim(),
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  // Parents & Parent Invitations
  Future<List<Map<String, dynamic>>> listParents(String orgId) =>
      _getList('/orgs/$orgId/parents');

  Future<List<Map<String, dynamic>>> listParentInvitations(String orgId) =>
      _getList('/orgs/$orgId/parent-invitations');

  Future<void> resendParentInvitation({
    required String orgId,
    required String invitationId,
  }) async {
    try {
      await _client.dio.post<dynamic>(
        '/orgs/$orgId/parent-invitations/$invitationId/resend',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> revokeParentInvitation({
    required String orgId,
    required String invitationId,
  }) async {
    try {
      await _client.dio.post<dynamic>(
        '/orgs/$orgId/parent-invitations/$invitationId/revoke',
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  // Organization Wallet & Payouts
  Future<Map<String, dynamic>> getWalletSummary(String orgId) =>
      _getMap('/orgs/$orgId/billing/wallet');

  Future<void> requestPayout({
    required String orgId,
    required int amountMinor,
    required String currency,
  }) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/orgs/$orgId/billing/payout-requests',
        data: {
          'amountMinor': amountMinor,
          'currency': currency.toUpperCase(),
        },
      );
      if (response.statusCode != null && response.statusCode! >= 400) {
        throw const ServerException('Unable to submit payout request.');
      }
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
