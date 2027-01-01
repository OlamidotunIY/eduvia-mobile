import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Help, support & workspace runtime diagnostics page.
class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final density = context.visualDensity;
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final settingsState = context.watch<UserSettingsCubit>().state;
    final settings =
        settingsState is UserSettingsLoaded ? settingsState.settings : null;

    AppWorkspaceModeCubit? modeCubit;
    try {
      modeCubit = context.watch<AppWorkspaceModeCubit>();
    } on Object {
      modeCubit = null;
    }

    final activeMode =
        modeCubit?.effectiveModeFor(user) ?? AppWorkspaceMode.marketplace;
    final modeLabel =
        activeMode == AppWorkspaceMode.dashboard ? 'Dashboard' : 'Marketplace';

    final platformLabel = kIsWeb
        ? 'Web'
        : defaultTargetPlatform.name[0].toUpperCase() +
            defaultTargetPlatform.name.substring(1);

    return ProfileSubPageScaffold(
      title: 'Help & support',
      subtitle: 'Account health, runtime diagnostics & troubleshooting',
      embedded: embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (user != null) ...[
            const EduviaSectionHeader(
              title: 'Account & workspace health',
              subtitle: 'Live status used by support to diagnose issues',
            ),
            SizedBox(height: density.compactMode ? 7 : 10),
            EduviaGroupedCard(
              borderless: true,
              children: [
                ProfileActionRow(
                  icon: Icons.mark_email_read_outlined,
                  title: 'Email verification',
                  subtitle: user.email,
                  trailing: EduviaBadge(
                    label: user.emailVerified ? 'Verified' : 'Unverified',
                    variant: user.emailVerified
                        ? EduviaBadgeVariant.primarySoft
                        : EduviaBadgeVariant.outline,
                    compact: true,
                  ),
                ),
                ProfileActionRow(
                  icon: Icons.person_pin_outlined,
                  title: 'Workspace role',
                  subtitle: profileRoleLabel(user.role),
                ),
                ProfileActionRow(
                  icon: Icons.layers_outlined,
                  title: 'Active surface mode',
                  subtitle: modeLabel,
                ),
                ProfileActionRow(
                  icon: Icons.apartment_rounded,
                  title: 'Organizations joined',
                  subtitle: user.activeOrganizationName != null
                      ? '${user.organizations.length} joined · Active: ${user.activeOrganizationName}'
                      : '${user.organizations.length} joined',
                ),
              ],
            ),
            SizedBox(height: density.sectionGap),
          ],
          const EduviaSectionHeader(
            title: 'Device & delivery diagnostics',
            subtitle: 'Current platform & push notification readiness',
          ),
          SizedBox(height: density.compactMode ? 7 : 10),
          EduviaGroupedCard(
            borderless: true,
            children: [
              ProfileActionRow(
                icon: Icons.devices_outlined,
                title: 'Device platform',
                subtitle: '$platformLabel · Eduvia Mobile',
              ),
              if (settings != null) ...[
                ProfileActionRow(
                  icon: Icons.notifications_active_outlined,
                  title: 'Push notification devices',
                  subtitle: settings.currentDeviceRegistered
                      ? 'This device is registered (${settings.activePushDeviceCount} total)'
                      : settings.activePushDeviceCount > 0
                      ? 'Not enabled on this device · ${settings.activePushDeviceCount} other token(s)'
                      : 'No active push token registered on this device',
                  trailing: EduviaBadge(
                    label: settings.currentDeviceRegistered
                        ? 'Active here'
                        : settings.hasActivePushDevice
                        ? 'Other device'
                        : 'Inactive',
                    variant: settings.currentDeviceRegistered
                        ? EduviaBadgeVariant.primarySoft
                        : EduviaBadgeVariant.secondary,
                    compact: true,
                  ),
                ),
                ProfileActionRow(
                  icon: Icons.schedule_rounded,
                  title: 'Synced time zone',
                  subtitle: settings.timezone,
                ),
              ],
            ],
          ),
          SizedBox(height: density.sectionGap),
          const EduviaSectionHeader(
            title: 'Support actions',
            subtitle: 'Copy technical diagnostics before contacting your academy or support team',
          ),
          SizedBox(height: density.compactMode ? 7 : 10),
          EduviaGroupedCard(
            borderless: true,
            children: [
              ProfileActionRow(
                icon: Icons.copy_all_outlined,
                title: 'Copy workspace diagnostics',
                subtitle:
                    'Copies user ID, role, mode, platform & push token count',
                onTap: () async {
                  final summary = [
                    'Platform: $platformLabel',
                    if (user != null) ...[
                      'User ID: ${user.id}',
                      'Role: ${profileRoleLabel(user.role)}',
                      'Email Verified: ${user.emailVerified}',
                      'Mode: $modeLabel',
                      'Orgs: ${user.organizations.length}',
                    ],
                    if (settings != null) ...[
                      'Timezone: ${settings.timezone}',
                      'Push Devices: ${settings.activePushDeviceCount}',
                      '2FA Enabled: ${settings.twoFactorEnabled}',
                    ],
                  ].join('\n');
                  await Clipboard.setData(ClipboardData(text: summary));
                  if (context.mounted) {
                    showSnackBar(
                      context,
                      'Workspace diagnostics copied to clipboard.',
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
