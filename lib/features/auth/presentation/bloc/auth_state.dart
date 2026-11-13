part of 'auth_bloc.dart';

@immutable
sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class Unauthenticated extends AuthState {
  const Unauthenticated({this.message});
  final String? message;
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);
  final User user;
}

final class DeviceVerificationPending extends AuthState {
  const DeviceVerificationPending({required this.email, required this.message});
  final String email;
  final String message;
}
