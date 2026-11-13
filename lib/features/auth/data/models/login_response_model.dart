import 'package:eduvia_mobile/features/auth/data/models/auth_session_model.dart';

class LoginResponseModel {
  const LoginResponseModel({required this.status, this.session, this.message});

  final String status;
  final AuthSessionModel? session;
  final String? message;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['status'] == 'OTP_REQUIRED') {
      return LoginResponseModel(
        status: 'OTP_REQUIRED',
        message: json['message'] as String?,
      );
    }
    return LoginResponseModel(
      status: 'SUCCESS',
      session: AuthSessionModel.fromJson(json),
    );
  }
}
