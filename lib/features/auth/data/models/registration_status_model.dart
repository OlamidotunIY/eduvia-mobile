import 'package:eduvia_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:eduvia_mobile/features/auth/domain/entities/registration_status.dart';

class RegistrationStatusModel extends RegistrationStatus {
  const RegistrationStatusModel({
    required super.registrationRequestId,
    required super.status,
    required super.nextAction,
    super.session,
  });

  factory RegistrationStatusModel.fromJson(Map<String, dynamic> json) {
    final requestId = json['registrationRequestId'] as String?;
    final status = json['status'] as String?;
    final rawAction = json['nextAction'] as String?;
    if (requestId == null || requestId.isEmpty) {
      throw const FormatException(
        'Missing registrationRequestId in registration status response.',
      );
    }
    if (status == null || status.isEmpty) {
      throw const FormatException(
        'Missing status in registration status response.',
      );
    }

    final nextAction = switch (rawAction) {
      'wait' => RegistrationNextAction.wait,
      'verify_email' => RegistrationNextAction.verifyEmail,
      'exchange_google_oauth' => RegistrationNextAction.exchangeGoogleOauth,
      'sign_in' => RegistrationNextAction.signIn,
      _ => throw const FormatException(
        'The API returned an invalid registration nextAction.',
      ),
    };

    final rawSession = json['session'];
    final session = rawSession is Map<String, dynamic>
        ? AuthSessionModel.fromJson(rawSession)
        : rawSession is Map
            ? AuthSessionModel.fromJson(Map<String, dynamic>.from(rawSession))
            : null;

    return RegistrationStatusModel(
      registrationRequestId: requestId,
      status: status,
      nextAction: nextAction,
      session: session,
    );
  }
}
