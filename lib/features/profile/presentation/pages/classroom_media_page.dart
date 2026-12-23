import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_preference_controls.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Classroom Learning Board & Audio/Video default configuration page.
///
/// Renders Learning Board and Audio & Video as stacked sections backed by
/// `GET/PATCH /users/me/settings`.
class ClassroomMediaPage extends StatefulWidget {
  const ClassroomMediaPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ClassroomMediaPage> createState() => _ClassroomMediaPageState();
}

class _ClassroomMediaPageState extends State<ClassroomMediaPage> {
  static const _surfaceOptions = [
    SettingsCatalogOption(value: 'whiteboard', label: 'Blank Whiteboard'),
    SettingsCatalogOption(value: 'lined', label: 'Lined Notebook'),
    SettingsCatalogOption(value: 'grid', label: 'Graph / Coordinate Grid'),
  ];

  @override
  void initState() {
    super.initState();
    context.read<UserSettingsCubit>().load();
  }

  Future<void> _updateBoard(
    UserSettings settings,
    LearningBoardSettings nextBoard,
  ) async {
    final ok = await context.read<UserSettingsCubit>().patchSettings(
      {'learningBoard': nextBoard.toJson()},
      optimistic: settings.copyWith(learningBoard: nextBoard),
    );
    if (!ok && mounted) {
      showSnackBar(context, 'Failed to update learning board preferences.');
    }
  }

  Future<void> _updateAudioVideo(
    UserSettings settings,
    AudioVideoSettings nextAv,
  ) async {
    final ok = await context.read<UserSettingsCubit>().patchSettings(
      {'audioVideo': nextAv.toJson()},
      optimistic: settings.copyWith(audioVideo: nextAv),
    );
    if (!ok && mounted) {
      showSnackBar(context, 'Failed to update audio & video preferences.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'Learning board & A/V',
      subtitle: 'Canvas surface defaults & camera/mic preferences',
      embedded: widget.embedded,
      child: BlocBuilder<UserSettingsCubit, UserSettingsState>(
        builder: (context, state) {
          return switch (state) {
            UserSettingsInitial() || UserSettingsLoading() => const Loader(
                message: 'Loading classroom preferences…',
              ),
            UserSettingsFailure(:final message) => EduviaErrorState(
                message: message,
                onRetry: () =>
                    context.read<UserSettingsCubit>().load(force: true),
              ),
            UserSettingsLoaded(:final settings, :final saving) =>
              _buildSections(settings, saving),
          };
        },
      ),
    );
  }

  Widget _buildSections(UserSettings settings, bool saving) {
    final density = context.visualDensity;
    final lb = settings.learningBoard;
    final av = settings.audioVideo;
    final catalog = settings.catalog;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EduviaSectionHeader(
          title: 'Learning board',
          subtitle: 'Default canvas behavior when entering a live classroom',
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
                    label: 'Default canvas surface',
                    value: lb.defaultSurface,
                    enabled: !saving,
                    options: _surfaceOptions,
                    onChanged: (value) {
                      if (value == null) return;
                      _updateBoard(
                        settings,
                        lb.copyWith(defaultSurface: value),
                      );
                    },
                  ),
                  if (catalog.smoothingLevels.isNotEmpty) ...[
                    SizedBox(height: density.itemGap + 4),
                    ProfileLabeledDropdown(
                      label: 'Pen stroke smoothing',
                      value: lb.smoothingLevel,
                      enabled: !saving,
                      options: catalog.smoothingLevels,
                      onChanged: (value) {
                        if (value == null) return;
                        _updateBoard(
                          settings,
                          lb.copyWith(smoothingLevel: value),
                        );
                      },
                    ),
                  ],
                  if (catalog.autoSaveIntervals.isNotEmpty) ...[
                    SizedBox(height: density.itemGap + 4),
                    ProfileLabeledDropdown(
                      label: 'Board auto-save interval',
                      value: lb.autoSaveInterval,
                      enabled: !saving,
                      options: catalog.autoSaveIntervals,
                      onChanged: (value) {
                        if (value == null) return;
                        _updateBoard(
                          settings,
                          lb.copyWith(autoSaveInterval: value),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            if (catalog.smoothingLevels.isEmpty)
              ProfileActionRow(
                icon: Icons.gesture_rounded,
                title: 'Stroke smoothing',
                subtitle: lb.smoothingLevel,
              ),
            ProfileSwitchRow(
              icon: Icons.grid_on_rounded,
              title: 'Show background grid',
              subtitle: 'Overlay subtle snap-to-grid guidelines on the canvas',
              value: lb.showGrid,
              onChanged: (v) =>
                  _updateBoard(settings, lb.copyWith(showGrid: v)),
            ),
            ProfileSwitchRow(
              icon: Icons.auto_fix_high_outlined,
              title: 'Smart ink & shape snapping',
              subtitle: 'Automatically straighten geometric shapes and lines',
              value: lb.smartInk,
              onChanged: (v) =>
                  _updateBoard(settings, lb.copyWith(smartInk: v)),
            ),
            ProfileSwitchRow(
              icon: Icons.memory_rounded,
              title: 'Hardware acceleration',
              subtitle: 'Use GPU rendering for smoother zooming and panning',
              value: lb.hardwareAcceleration,
              onChanged: (v) => _updateBoard(
                settings,
                lb.copyWith(hardwareAcceleration: v),
              ),
            ),
          ],
        ),
        SizedBox(height: density.sectionGap),
        const EduviaSectionHeader(
          title: 'Audio & video',
          subtitle: 'Live classroom microphone and acoustic defaults',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            ProfileSwitchRow(
              icon: Icons.headset_mic_outlined,
              title: 'Auto-join classroom audio',
              subtitle: 'Connect your microphone when entering live lessons',
              value: av.autoJoinAudio,
              onChanged: (v) => _updateAudioVideo(
                settings,
                av.copyWith(autoJoinAudio: v),
              ),
            ),
            ProfileSwitchRow(
              icon: Icons.graphic_eq_rounded,
              title: 'Background noise suppression',
              subtitle: 'Filter keyboard taps and ambient room noise',
              value: av.noiseSuppression,
              onChanged: (v) => _updateAudioVideo(
                settings,
                av.copyWith(noiseSuppression: v),
              ),
            ),
            ProfileSwitchRow(
              icon: Icons.surround_sound_outlined,
              title: 'Acoustic echo cancellation',
              subtitle: 'Prevent speaker audio from feeding back into mic',
              value: av.echoCancellation,
              onChanged: (v) => _updateAudioVideo(
                settings,
                av.copyWith(echoCancellation: v),
              ),
            ),
            ProfileSwitchRow(
              icon: Icons.mic_none_rounded,
              title: 'Automatic microphone gain',
              subtitle: 'Normalize speaking volume automatically',
              value: av.autoGain,
              onChanged: (v) => _updateAudioVideo(
                settings,
                av.copyWith(autoGain: v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
