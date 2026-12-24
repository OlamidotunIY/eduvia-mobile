import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/inline_editable_row.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_preference_controls.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Per-teacher personal Booking Policy page under Educator & Teaching.
class TeacherBookingPolicyPage extends StatefulWidget {
  const TeacherBookingPolicyPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<TeacherBookingPolicyPage> createState() =>
      _TeacherBookingPolicyPageState();
}

class _TeacherBookingPolicyPageState extends State<TeacherBookingPolicyPage> {
  static const _maxLessonsOptions = [
    SettingsCatalogOption(value: '2', label: '2 lessons / day'),
    SettingsCatalogOption(value: '4', label: '4 lessons / day'),
    SettingsCatalogOption(value: '6', label: '6 lessons / day'),
    SettingsCatalogOption(value: '8', label: '8 lessons / day'),
    SettingsCatalogOption(value: '10', label: '10 lessons / day'),
  ];

  static const _advanceWindowOptions = [
    SettingsCatalogOption(value: '7', label: 'Up to 7 days ahead'),
    SettingsCatalogOption(value: '14', label: 'Up to 14 days ahead'),
    SettingsCatalogOption(value: '30', label: 'Up to 30 days ahead'),
    SettingsCatalogOption(value: '60', label: 'Up to 60 days ahead'),
    SettingsCatalogOption(value: '90', label: 'Up to 90 days ahead'),
  ];

  static const _personalBufferOptions = [
    SettingsCatalogOption(value: '0', label: 'Use organization buffer'),
    SettingsCatalogOption(value: '5', label: '+5 minutes prep'),
    SettingsCatalogOption(value: '10', label: '+10 minutes prep'),
    SettingsCatalogOption(value: '15', label: '+15 minutes prep'),
    SettingsCatalogOption(value: '30', label: '+30 minutes prep'),
  ];

  @override
  void initState() {
    super.initState();
    context.read<UserSettingsCubit>().load();
  }

  Future<void> _updatePolicy(
    UserSettings settings,
    TeacherBookingPolicySettings nextPolicy, {
    String? successMessage,
  }) async {
    final nextTeaching = settings.teaching.copyWith(bookingPolicy: nextPolicy);
    final ok = await context.read<UserSettingsCubit>().patchSettings(
      {'teaching': nextTeaching.toJson()},
      optimistic: settings.copyWith(teaching: nextTeaching),
    );
    if (!mounted) return;
    if (ok && successMessage != null) {
      showSnackBar(context, successMessage);
    } else if (!ok) {
      showSnackBar(context, 'Failed to save booking policy.');
    }
  }

  List<SettingsCatalogOption> _withCurrent(
    List<SettingsCatalogOption> options,
    int current,
    String suffix,
  ) {
    final key = current.toString();
    if (options.any((o) => o.value == key)) return options;
    return [
      SettingsCatalogOption(value: key, label: '$current $suffix'),
      ...options,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'Booking policy',
      subtitle: 'Personal daily caps, prep buffer & booking approval rules',
      embedded: widget.embedded,
      child: BlocBuilder<UserSettingsCubit, UserSettingsState>(
        builder: (context, state) {
          return switch (state) {
            UserSettingsInitial() || UserSettingsLoading() => const Loader(
                message: 'Loading booking policy…',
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
    final bp = settings.teaching.bookingPolicy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EduviaSectionHeader(
          title: 'Personal booking rules',
          subtitle:
              'Personal teaching boundaries applied alongside your organization policies',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            Padding(
              padding: density.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileLabeledDropdown(
                    label: 'Max lessons per day',
                    value: bp.maxLessonsPerDay.toString(),
                    enabled: !saving,
                    options: _withCurrent(
                      _maxLessonsOptions,
                      bp.maxLessonsPerDay,
                      'lessons / day',
                    ),
                    onChanged: (value) {
                      final parsed = int.tryParse(value ?? '');
                      if (parsed == null) return;
                      _updatePolicy(
                        settings,
                        bp.copyWith(maxLessonsPerDay: parsed),
                      );
                    },
                  ),
                  SizedBox(height: density.itemGap + 4),
                  ProfileLabeledDropdown(
                    label: 'Maximum advance booking window',
                    value: bp.maxAdvanceBookingDays.toString(),
                    enabled: !saving,
                    options: _withCurrent(
                      _advanceWindowOptions,
                      bp.maxAdvanceBookingDays,
                      'days ahead',
                    ),
                    onChanged: (value) {
                      final parsed = int.tryParse(value ?? '');
                      if (parsed == null) return;
                      _updatePolicy(
                        settings,
                        bp.copyWith(maxAdvanceBookingDays: parsed),
                      );
                    },
                  ),
                  SizedBox(height: density.itemGap + 4),
                  ProfileLabeledDropdown(
                    label: 'Personal prep buffer',
                    value: bp.personalBufferMins.toString(),
                    enabled: !saving,
                    options: _withCurrent(
                      _personalBufferOptions,
                      bp.personalBufferMins,
                      'minutes',
                    ),
                    onChanged: (value) {
                      final parsed = int.tryParse(value ?? '');
                      if (parsed == null) return;
                      _updatePolicy(
                        settings,
                        bp.copyWith(personalBufferMins: parsed),
                      );
                    },
                  ),
                ],
              ),
            ),
            ProfileSwitchRow(
              icon: Icons.verified_user_outlined,
              title: 'Require manual booking confirmation',
              subtitle:
                  'Review and approve learner booking requests before confirming',
              value: bp.requireManualConfirmation,
              enabled: !saving,
              onChanged: (v) => _updatePolicy(
                settings,
                bp.copyWith(requireManualConfirmation: v),
              ),
            ),
            InlineEditableRow(
              icon: Icons.notes_rounded,
              label: 'Pre-lesson booking note',
              value: bp.bookingInstructions,
              placeholder: 'Add optional preparation expectations',
              hintText: 'Note shown to students and parents when booking',
              saving: saving,
              onSave: (next) => _updatePolicy(
                settings,
                bp.copyWith(bookingInstructions: next.trim()),
                successMessage: 'Booking note saved.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
