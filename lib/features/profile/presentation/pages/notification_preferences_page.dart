import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/notifications/push_notification_service.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Notification delivery channels and event trigger preferences wired to
/// `GET/PATCH /users/me/settings` and per-device FCM registration.
class NotificationPreferencesPage extends StatefulWidget {
  const NotificationPreferencesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<NotificationPreferencesPage> createState() =>
      _NotificationPreferencesPageState();
}

class _NotificationPreferencesPageState
    extends State<NotificationPreferencesPage> {
  bool _deviceTokenRegistered = false;
  bool _registeringPush = false;

  @override
  void initState() {
    super.initState();
    final settingsCubit = context.read<UserSettingsCubit>();
    settingsCubit.load().then((_) => _checkDevicePushStatus());
  }

  Future<void> _checkDevicePushStatus() async {
    final state = context.read<UserSettingsCubit>().state;
    if (state is! UserSettingsLoaded) return;
    var registeredHere = state.settings.currentDeviceRegistered;
    if (registeredHere && sl.isRegistered<PushNotificationService>()) {
      registeredHere = await sl<PushNotificationService>()
          .hasRegisteredCurrentDevice(state.settings.userId);
    }
    if (!mounted) return;
    setState(() => _deviceTokenRegistered = registeredHere);
  }

  Future<void> _togglePush(UserSettings settings, bool enable) async {
    if (!enable) {
      if (sl.isRegistered<PushNotificationService>()) {
        await sl<PushNotificationService>().unregisterCurrentDeviceToken();
      }
      if (!mounted) return;
      setState(() => _deviceTokenRegistered = false);
      await _updateNotif(
        settings.copyWith(currentDeviceRegistered: false),
        settings.notifications.copyWith(push: false),
      );
      return;
    }

    if (!sl.isRegistered<PushNotificationService>()) {
      await _updateNotif(settings, settings.notifications.copyWith(push: true));
      return;
    }

    setState(() => _registeringPush = true);
    final outcome = await sl<PushNotificationService>()
        .ensureRegisteredForUser(
          userId: settings.userId,
          forcePrompt: true,
          forceSync: true,
        );
    if (!mounted) return;
    setState(() {
      _registeringPush = false;
      _deviceTokenRegistered = outcome.registered;
    });

    if (!outcome.registered) {
      showSnackBar(
        context,
        outcome.firebaseUnavailable
            ? 'Push notifications are not configured on this device build yet.'
            : 'Allow notifications in your device settings to receive push alerts.',
      );
      return;
    }

    await _updateNotif(
      settings.copyWith(
        hasActivePushDevice: true,
        currentDeviceRegistered: true,
      ),
      settings.notifications.copyWith(push: true),
    );
  }

  Future<void> _updateNotif(
    UserSettings settings,
    NotificationSettings nextNotif,
  ) async {
    final cubit = context.read<UserSettingsCubit>();
    final ok = await cubit.patchSettings(
      {'notifications': nextNotif.toJson()},
      optimistic: settings.copyWith(notifications: nextNotif),
    );
    if (!ok && mounted) {
      showSnackBar(context, 'Failed to update notification preferences.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'Notifications',
      subtitle: 'Delivery channels & alert triggers',
      embedded: widget.embedded,
      child: BlocBuilder<UserSettingsCubit, UserSettingsState>(
        builder: (context, state) {
          return switch (state) {
            UserSettingsInitial() || UserSettingsLoading() => const Loader(
                message: 'Loading notification preferences…',
              ),
            UserSettingsFailure(:final message) => EduviaErrorState(
                message: message,
                onRetry: () =>
                    context.read<UserSettingsCubit>().load(force: true),
              ),
            UserSettingsLoaded(:final settings) => _buildContent(settings),
          };
        },
      ),
    );
  }

  Widget _buildContent(UserSettings settings) {
    final density = context.visualDensity;
    final n = settings.notifications;
    final pushActiveOnThisDevice = n.push && _deviceTokenRegistered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EduviaSectionHeader(
          title: 'Delivery channels',
          subtitle: 'Choose how Eduvia notifies you about workspace updates',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            _SwitchPreferenceRow(
              icon: Icons.mail_outline_rounded,
              title: 'Email notifications',
              subtitle: 'Session summaries, receipts, and account notices',
              value: n.email,
              onChanged: (v) => _updateNotif(settings, n.copyWith(email: v)),
            ),
            _SwitchPreferenceRow(
              icon: Icons.notifications_active_outlined,
              title: 'Push notifications',
              subtitle: pushActiveOnThisDevice
                  ? 'Enabled and registered on this device'
                  : settings.hasActivePushDevice
                  ? 'Active on another device · tap to allow push alerts here'
                  : 'Allow push alerts on this device',
              badge: pushActiveOnThisDevice
                  ? const EduviaBadge(
                      label: 'Active here',
                      variant: EduviaBadgeVariant.primarySoft,
                      compact: true,
                    )
                  : settings.hasActivePushDevice
                  ? const EduviaBadge(
                      label: 'Not on this device',
                      variant: EduviaBadgeVariant.outline,
                      compact: true,
                    )
                  : null,
              loading: _registeringPush,
              value: pushActiveOnThisDevice,
              onChanged: (v) => _togglePush(settings, v),
            ),
            _SwitchPreferenceRow(
              icon: Icons.sms_outlined,
              title: 'SMS text reminders',
              subtitle: 'Urgent schedule updates sent to your phone number',
              value: n.sms,
              onChanged: (v) => _updateNotif(settings, n.copyWith(sms: v)),
            ),
          ],
        ),
        SizedBox(height: density.sectionGap),
        const EduviaSectionHeader(
          title: 'Activity & alert triggers',
          subtitle: 'Control which classroom and billing events generate alerts',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            _SwitchPreferenceRow(
              icon: Icons.alarm_outlined,
              title: 'Lesson reminders',
              subtitle: 'Notify 15 minutes before a scheduled session begins',
              value: n.lessonReminders,
              onChanged: (v) =>
                  _updateNotif(settings, n.copyWith(lessonReminders: v)),
            ),
            _SwitchPreferenceRow(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Direct message alerts',
              subtitle: 'New messages from tutors, families, or academy staff',
              value: n.messageAlerts,
              onChanged: (v) =>
                  _updateNotif(settings, n.copyWith(messageAlerts: v)),
            ),
            _SwitchPreferenceRow(
              icon: Icons.insights_outlined,
              title: 'Weekly progress digest',
              subtitle: 'Weekly summary of lessons and mastery milestones',
              value: n.weeklyDigest,
              onChanged: (v) =>
                  _updateNotif(settings, n.copyWith(weeklyDigest: v)),
            ),
            _SwitchPreferenceRow(
              icon: Icons.receipt_long_outlined,
              title: 'Billing & tuition notices',
              subtitle: 'Payment confirmations, renewals, and payout notices',
              value: n.billingNotices,
              onChanged: (v) =>
                  _updateNotif(settings, n.copyWith(billingNotices: v)),
            ),
            _SwitchPreferenceRow(
              icon: Icons.campaign_outlined,
              title: 'Platform releases & tips',
              subtitle: 'Product announcements and teaching highlights',
              value: n.marketingNews,
              onChanged: (v) =>
                  _updateNotif(settings, n.copyWith(marketingNews: v)),
            ),
          ],
        ),
      ],
    );
  }
}

class _SwitchPreferenceRow extends StatelessWidget {
  const _SwitchPreferenceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.badge,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? badge;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: loading ? null : () => onChanged(!value),
      child: Padding(
        padding: density.actionRowPadding,
        child: Row(
          children: [
            Container(
              width: density.rowIconSize,
              height: density.rowIconSize,
              decoration: BoxDecoration(
                color: value ? pallet.accent : pallet.muted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(
                icon,
                size: 18,
                color: value ? pallet.primary : pallet.foreground,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        title,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ?badge,
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (loading)
              RepaintBoundary(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: pallet.primary,
                  ),
                ),
              )
            else
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: pallet.primary,
              ),
          ],
        ),
      ),
    );
  }
}
