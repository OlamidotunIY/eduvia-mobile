import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';

part 'app_user_state.dart';

class AppUserCubit extends Cubit<AppUserState> {
  AppUserCubit() : super(AppUserInitial());

  void setUser(User user) => emit(AppUserAuthenticated(user));

  void clear() => emit(AppUserInitial());
}
