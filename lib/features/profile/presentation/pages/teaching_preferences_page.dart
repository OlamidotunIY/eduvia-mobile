import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/inline_editable_row.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_preference_controls.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Teacher lesson duration, buffer time, automation, and payout defaults page
/// backed by `GET/PATCH /users/me/settings`.
class TeachingPreferencesPage extends StatefulWidget {
  const TeachingPreferencesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<TeachingPreferencesPage> createState() =>
      _TeachingPreferencesPageState();
}

class _TeachingPreferencesPageState extends State<TeachingPreferencesPage> {
  @override
  void initState() {
    super.initState();
    context.read<UserSettingsCubit>().load();
  }

  Future<void> _updateTeaching(
    UserSettings settings,
    TeachingSettings nextTeaching, {
    String? successMessage,
  }) async {
    final ok = await context.read<UserSettingsCubit>().patchSettings(
      {'teaching': nextTeaching.toJson()},
      optimistic: settings.copyWith(teaching: nextTeaching),
    );
    if (!mounted) return;
    if (ok && successMessage != null) {
      showSnackBar(context, successMessage);
    } else if (!ok) {
      showSnackBar(context, 'Failed to save teaching preferences.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'Teaching preferences',
      subtitle: 'Lesson duration, buffer time & automation',
      embedded: widget.embedded,
      child: BlocBuilder<UserSettingsCubit, UserSettingsState>(
        builder: (context, state) {
          return switch (state) {
            UserSettingsInitial() || UserSettingsLoading() => const Loader(
                message: 'Loading teaching preferences…',
              ),
            UserSettingsFailure(:final message) => EduviaErrorState(
                message: message,
                onRetry: () =>
                    context.read<UserSettingsCubit>().load(force: true),
              ),
            UserSettingsLoaded(:final settings, :final saving) =>
              _buildContent(settings, saving),
          };
        },
      ),
    );
  }

  Widget _buildContent(UserSettings settings, bool saving) {
    final density = context.visualDensity;
    final t = settings.teaching;
    final catalog = settings.catalog;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EduviaSectionHeader(
          title: 'Scheduling defaults',
          subtitle: 'Default duration and transition buffer between sessions',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            if (catalog.lessonDurations.isNotEmpty ||
                catalog.bufferTimes.isNotEmpty)
              Padding(
                padding: density.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (catalog.lessonDurations.isNotEmpty)
                      ProfileLabeledDropdown(
                        label: 'Default lesson duration',
                        value: t.defaultDurationMins.toString(),
                        enabled: !saving,
                        options: catalog.lessonDurations,
                        onChanged: (value) {
                          final parsed = int.tryParse(value ?? '');
                          if (parsed == null) return;
                          _updateTeaching(
                            settings,
                            t.copyWith(defaultDurationMins: parsed),
                          );
                        },
                      ),
                    if (catalog.lessonDurations.isNotEmpty &&
                        catalog.bufferTimes.isNotEmpty)
                      SizedBox(height: density.itemGap + 4),
                    if (catalog.bufferTimes.isNotEmpty)
                      ProfileLabeledDropdown(
                        label: 'Buffer between lessons',
                        value: t.bufferMins.toString(),
                        enabled: !saving,
                        options: catalog.bufferTimes,
                        onChanged: (value) {
                          final parsed = int.tryParse(value ?? '');
                          if (parsed == null) return;
                          _updateTeaching(
                            settings,
                            t.copyWith(bufferMins: parsed),
                          );
                        },
                      ),
                  ],
                ),
              ),
            if (catalog.lessonDurations.isEmpty)
              ProfileActionRow(
                icon: Icons.timer_outlined,
                title: 'Default lesson duration',
                subtitle: '${t.defaultDurationMins} minutes',
              ),
            if (catalog.bufferTimes.isEmpty)
              ProfileActionRow(
                icon: Icons.hourglass_empty_rounded,
                title: 'Turnaround buffer',
                subtitle: '${t.bufferMins} minutes',
              ),
          ],
        ),
        SizedBox(height: density.sectionGap),
        const EduviaSectionHeader(
          title: 'Classroom & booking automation',
          subtitle: 'AI assistance, session capture & student self-booking',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            ProfileSwitchRow(
              icon: Icons.auto_awesome_outlined,
              title: 'AI lesson note drafting',
              subtitle: 'Generate structured lesson summaries after sessions',
              value: t.aiNoteDrafting,
              onChanged: (v) =>
                  _updateTeaching(settings, t.copyWith(aiNoteDrafting: v)),
            ),
            ProfileSwitchRow(
              icon: Icons.fiber_smart_record_outlined,
              title: 'Auto-record live lessons',
              subtitle: 'Record classroom sessions automatically for review',
              value: t.autoRecord,
              onChanged: (v) =>
                  _updateTeaching(settings, t.copyWith(autoRecord: v)),
            ),
            ProfileSwitchRow(
              icon: Icons.bolt_rounded,
              title: 'Instant student booking',
              subtitle:
                  'Approve open time slots without manual confirmation',
              value: t.instantBooking,
              onChanged: (v) =>
                  _updateTeaching(settings, t.copyWith(instantBooking: v)),
            ),
          ],
        ),
        SizedBox(height: density.sectionGap),
        const EduviaSectionHeader(
          title: 'Payouts',
          subtitle: 'Settlement frequency & destination account',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            if (catalog.payoutSchedules.isNotEmpty)
              Padding(
                padding: density.cardPadding,
                child: ProfileLabeledDropdown(
                  label: 'Payout cadence',
                  value: t.payoutSchedule,
                  enabled: !saving,
                  options: catalog.payoutSchedules,
                  onChanged: (value) {
                    if (value == null) return;
                    _updateTeaching(
                      settings,
                      t.copyWith(payoutSchedule: value),
                    );
                  },
                ),
              )
            else
              ProfileActionRow(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Payout cadence',
                subtitle: t.payoutSchedule,
              ),
            InlineEditableRow(
              icon: Icons.account_balance_outlined,
              label: 'Payout destination reference',
              value: t.bankAccount ?? '',
              placeholder: 'Not added yet',
              hintText: 'Bank / IBAN / payout destination',
              saving: saving,
              onSave: (next) => _updateTeaching(
                settings,
                next.trim().isEmpty
                    ? t.copyWith(clearBankAccount: true)
                    : t.copyWith(bankAccount: next.trim()),
                successMessage: 'Payout destination saved.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
