import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/network/api_exception_mapper.dart';
import 'package:eduvia_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:eduvia_mobile/features/auth/data/models/registration_status_model.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/google_login_result.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_result.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return AuthSessionModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<AuthSessionModel> verifyOtp({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/verify-otp',
        data: {
          'email': email,
          'code': code,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return AuthSessionModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> resendOtp({required String email}) async {
    try {
      await _client.dio.post<void>(
        '/auth/resend-otp',
        data: {'email': email},
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<AuthSessionModel> refresh({
    required String sessionId,
    required String refreshToken,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {
          'sessionId': sessionId,
          'refreshToken': refreshToken,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return AuthSessionModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post<void>('/logout');
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<GoogleLoginResult> authenticateGoogleNative({
    required String idToken,
    required String intent,
    String? inviteToken,
    String? inviteKind,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/google/native',
        data: {
          'idToken': idToken,
          'intent': intent,
          if (inviteToken != null && inviteToken.isNotEmpty)
            'inviteToken': inviteToken,
          if (inviteKind != null && inviteKind.isNotEmpty)
            'inviteKind': inviteKind,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      if (data['registrationStatus'] == 'pending') {
        return GoogleRegistrationPending(
          registrationRequestId:
              data['registrationRequestId'] as String? ?? '',
          registrationContinuation:
              data['registrationContinuation'] as String? ?? '',
        );
      }
      return GoogleLoginSucceeded(AuthSessionModel.fromJson(data));
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<RegistrationResult> startEmailRegistration({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String timezone,
    String? inviteToken,
    String? inviteKind,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        '/auth/register/email',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
          'timezone': timezone,
          if (inviteToken != null && inviteToken.isNotEmpty)
            'inviteToken': inviteToken,
          if (inviteKind != null && inviteKind.isNotEmpty)
            'inviteKind': inviteKind,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return RegistrationResult(
        registrationRequestId:
            data['registrationRequestId'] as String? ?? '',
        registrationContinuation:
            data['registrationContinuation'] as String? ?? '',
      );
    } on ServerException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  Future<RegistrationStatusModel> getRegistrationStatus({
    required String registrationRequestId,
    required String registrationContinuation,
  }) async {
    try {
      final response = await _client.dio.get<Map<String, dynamic>>(
        '/auth/registrations/$registrationRequestId',
        queryParameters: {'continuation': registrationContinuation},
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response received from server.');
      }
      return RegistrationStatusModel.fromJson(data);
    } on ServerException {
      rethrow;
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }
}
