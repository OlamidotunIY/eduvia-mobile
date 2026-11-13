import 'dart:async';

import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/foundation.dart';

/// Re-evaluates router redirects whenever authentication changes.
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(AuthBloc authBloc) {
    _subscription = authBloc.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
