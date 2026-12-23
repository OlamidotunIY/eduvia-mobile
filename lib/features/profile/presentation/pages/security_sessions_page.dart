import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/security_sessions_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Security & Active Sessions page managing Two-Factor status and revoking
/// signed-in device sessions via `/auth/sessions`.
class SecuritySessionsPage extends StatelessWidget {
  const SecuritySessionsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SecuritySessionsCubit>()..load(),
      child: _SecuritySessionsView(embedded: embedded),
    );
  }
}

class _SecuritySessionsView extends StatefulWidget {
  const _SecuritySessionsView({required this.embedded});

  final bool embedded;

  @override
  State<_SecuritySessionsView> createState() => _SecuritySessionsViewState();
}

class _SecuritySessionsViewState extends State<_SecuritySessionsView> {
  @override
  void initState() {
    super.initState();
    context.read<UserSettingsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final settingsState = context.watch<UserSettingsCubit>().state;
    final twoFactorEnabled = settingsState is UserSettingsLoaded
        ? settingsState.settings.twoFactorEnabled
        : false;

    return ProfileSubPageScaffold(
      title: 'Security & sessions',
      subtitle: 'Two-factor status & active device sessions',
      embedded: widget.embedded,
      child: BlocConsumer<SecuritySessionsCubit, SecuritySessionsState>(
        listener: (context, state) {
          if (state is SecuritySessionsLoaded && state.actionError != null) {
            showSnackBar(context, state.actionError!);
          }
        },
        builder: (context, state) {
          final loaded = state is SecuritySessionsLoaded ? state : null;
          final otherCount = loaded == null
              ? 0
              : loaded.sessions.where((s) => !s.isCurrent).length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EduviaSectionHeader(title: 'Two-factor authentication'),
              const SizedBox(height: 10),
              EduviaGroupedCard(
                borderless: true,
                children: [
                  ProfileActionRow(
                    icon: Icons.phonelink_lock_outlined,
                    title: 'Authenticator app (2FA)',
                    subtitle: twoFactorEnabled
                        ? 'Enabled on your account'
                        : 'Pending self-service TOTP enrollment API',
                    trailing: EduviaBadge(
                      label: twoFactorEnabled ? 'Enabled' : 'Off',
                      variant: twoFactorEnabled
                          ? EduviaBadgeVariant.primarySoft
                          : EduviaBadgeVariant.outline,
                      compact: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              EduviaSectionHeader(
                title: 'Active sessions',
                subtitle: 'Devices currently signed in to your Eduvia account',
                actionLabel: otherCount > 0 && !(loaded?.revokingAllOthers ?? false)
                    ? 'Revoke others'
                    : null,
                onAction: otherCount > 0
                    ? () => context
                        .read<SecuritySessionsCubit>()
                        .revokeOtherSessions()
                    : null,
              ),
              const SizedBox(height: 10),
              switch (state) {
                SecuritySessionsLoading() => const Loader(
                    message: 'Loading active sessions…',
                  ),
                SecuritySessionsFailure(:final message) => EduviaErrorState(
                    message: message,
                    onRetry: () =>
                        context.read<SecuritySessionsCubit>().load(),
                  ),
                SecuritySessionsLoaded(:final sessions) when sessions.isEmpty =>
                  const EduviaEmptyState(
                    compact: true,
                    icon: Icons.devices_rounded,
                    title: 'No active sessions',
                    description: 'Signed-in sessions will appear here.',
                  ),
                SecuritySessionsLoaded(:final sessions, :final revokingId) =>
                  EduviaGroupedCard(
                    borderless: true,
                    children: [
                      for (final session in sessions)
                        _SessionTile(
                          session: session,
                          revoking: revokingId == session.id,
                          onRevoke: session.isCurrent
                              ? null
                              : () => context
                                  .read<SecuritySessionsCubit>()
                                  .revokeSession(session.id),
                        ),
                    ],
                  ),
              },
            ],
          );
        },
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.revoking,
    required this.onRevoke,
  });

  final AuthSessionItem session;
  final bool revoking;
  final VoidCallback? onRevoke;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final agent = session.userAgent?.trim() ?? '';
    final explicitDevice = session.deviceName?.trim() ?? '';
    final isMobile = RegExp(
      r'android|iphone|ipad|mobile|flutter|dart',
      caseSensitive: false,
    ).hasMatch('$explicitDevice $agent');

    final deviceTitle = explicitDevice.isNotEmpty
        ? explicitDevice
        : session.isCurrent
        ? 'Current device'
        : _summarizeAgent(agent);
    final updatedLabel =
        DateFormat('MMM d, y · HH:mm').format(session.updatedAt.toLocal());
    final ip = session.ipAddress?.trim();
    final metaParts = [
      if (ip != null && ip.isNotEmpty) ip,
      session.isCurrent ? 'Active now' : 'Last active $updatedLabel',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: session.isCurrent ? pallet.accent : pallet.muted,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(
              isMobile ? Icons.smartphone_rounded : Icons.laptop_mac_rounded,
              size: 19,
              color: session.isCurrent ? pallet.primary : pallet.foreground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        deviceTitle,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (session.isCurrent) ...[
                      const SizedBox(width: 8),
                      const EduviaBadge(
                        label: 'This device',
                        variant: EduviaBadgeVariant.primarySoft,
                        compact: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  metaParts,
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          if (revoking)
            RepaintBoundary(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: pallet.destructive,
                ),
              ),
            )
          else if (onRevoke != null)
            TextButton(
              onPressed: onRevoke,
              style: TextButton.styleFrom(foregroundColor: pallet.destructive),
              child: const Text('Revoke'),
            ),
        ],
      ),
    );
  }

  String _summarizeAgent(String ua) {
    if (ua.isEmpty) return 'Unknown device';
    final lower = ua.toLowerCase();
    if (lower.contains('android')) return 'Android device';
    if (lower.contains('iphone') || lower.contains('ios')) return 'iPhone';
    if (lower.contains('ipad')) return 'iPad';
    if (lower.contains('mac')) return 'Mac browser';
    if (lower.contains('windows')) return 'Windows browser';
    if (lower.contains('linux')) return 'Linux browser';
    return 'Signed-in session';
  }
}
