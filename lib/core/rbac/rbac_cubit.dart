import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/rbac_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Global feature-aware RBAC cubit automatically synced whenever [AppUserCubit]
/// changes (login, logout, `/me` refresh, or organization workspace switch).
class RbacCubit extends Cubit<RbacState> {
  RbacCubit() : super(const RbacState());

  void syncForUser(User? user) {
    emit(RbacState.fromUser(user));
  }

  bool canView(AppFeature feature) => state.canView(feature);
  bool canManage(AppFeature feature) => state.canManage(feature);
  bool isReadOnly(AppFeature feature) => state.isReadOnly(feature);
  bool hasPermission(String permission) => state.hasPermission(permission);
  bool canAccessRoute(String location) => state.canAccessRoute(location);
}
