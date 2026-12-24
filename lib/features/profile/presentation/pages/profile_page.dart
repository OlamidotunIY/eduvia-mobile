import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/mobile_profile_hub.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/tablet_profile_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Account & Profile entry screen switching cleanly between [MobileProfileHub]
/// (pushing dedicated section routes) and [TabletProfileShell] (Master-Detail).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.bloc});

  final ProfileBloc? bloc;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const double _splitBreakpoint = 700;

  late final ProfileBloc _profileBloc;
  late final bool _ownsBloc;
  ProfileSectionId _selectedSection = ProfileSectionId.generalProfile;

  @override
  void initState() {
    super.initState();
    final provided = widget.bloc;
    _ownsBloc = provided == null;
    _profileBloc = provided ?? sl<ProfileBloc>();
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      _profileBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    if (user == null) {
      return Column(
        children: const [
          EduviaHeader(
            title: 'Account',
            subtitle: 'Profile, settings & workspace controls',
          ),
          Expanded(
            child: Center(
              child: EduviaEmptyState(
                icon: Icons.person_outline_rounded,
                title: 'Signed out',
                description:
                    'Sign in to manage your Eduvia account and preferences.',
              ),
            ),
          ),
        ],
      );
    }

    return BlocProvider.value(
      value: _profileBloc,
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdated) {
            context.read<AuthBloc>().add(AuthUserUpdated(state.user));
            showSnackBar(context, state.message);
          } else if (state is ProfileError) {
            showSnackBar(context, state.message);
          }
        },
        builder: (context, state) {
          final switchingOrgId =
              state is ProfileUpdating ? state.switchingOrgId : null;
          final activeMode = _watchMode(context, user);
          final rbac = context.watchRbac();
          final groups = buildProfileNavGroups(
            user,
            activeMode: activeMode,
            rbac: rbac,
          );

          final visibleIds = <ProfileSectionId>{
            for (final g in groups)
              for (final item in g.items) item.id,
          };
          final effectiveSection = visibleIds.contains(_selectedSection)
              ? _selectedSection
              : ProfileSectionId.generalProfile;

          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= _splitBreakpoint) {
                return TabletProfileShell(
                  user: user,
                  activeMode: activeMode,
                  groups: groups,
                  selectedSection: effectiveSection,
                  switchingOrgId: switchingOrgId,
                  onSelectSection: (id) =>
                      setState(() => _selectedSection = id),
                );
              }
              return MobileProfileHub(
                user: user,
                activeMode: activeMode,
                groups: groups,
                switchingOrgId: switchingOrgId,
              );
            },
          );
        },
      ),
    );
  }

  AppWorkspaceMode _watchMode(BuildContext context, User user) {
    try {
      return context.watch<AppWorkspaceModeCubit>().effectiveModeFor(user);
    } on Object {
      if (user.isParent) return AppWorkspaceMode.marketplace;
      return AppWorkspaceModeCubit.hasActiveOrganization(user) ||
              user.isStudent ||
              user.isAdmin
          ? AppWorkspaceMode.dashboard
          : AppWorkspaceMode.marketplace;
    }
  }
}
