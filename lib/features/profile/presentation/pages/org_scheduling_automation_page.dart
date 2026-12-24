import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_preference_controls.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Organization-wide Scheduling Defaults & Classroom/Booking Automation page
/// backed by `GET/PATCH /organizations/:orgId/settings`.
class OrgSchedulingAutomationPage extends StatefulWidget {
  const OrgSchedulingAutomationPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgSchedulingAutomationPage> createState() =>
      _OrgSchedulingAutomationPageState();
}

class _OrgSchedulingAutomationPageState
    extends State<OrgSchedulingAutomationPage> {
  final _remote = sl<ProfileRemoteDataSource>();
  String? _loadedOrgId;
  bool _loading = false;
  bool _saving = false;
  String? _error;

  int _defaultDurationMins = 60;
  int _lessonBufferMins = 10;
  bool _aiLessonNoteDrafting = true;
  bool _autoRecordLiveLessons = false;
  bool _instantStudentBooking = false;

  List<SettingsCatalogOption> _durations = const [
    SettingsCatalogOption(value: '30', label: '30 minutes'),
    SettingsCatalogOption(value: '45', label: '45 minutes'),
    SettingsCatalogOption(value: '60', label: '1 hour (60 mins)'),
    SettingsCatalogOption(value: '90', label: '1.5 hours (90 mins)'),
    SettingsCatalogOption(value: '120', label: '2 hours (120 mins)'),
  ];

  List<SettingsCatalogOption> _buffers = const [
    SettingsCatalogOption(value: '0', label: 'No buffer'),
    SettingsCatalogOption(value: '5', label: '5 minutes'),
    SettingsCatalogOption(value: '10', label: '10 minutes'),
    SettingsCatalogOption(value: '15', label: '15 minutes'),
    SettingsCatalogOption(value: '30', label: '30 minutes'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userState = context.read<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    if (orgId != null && orgId.isNotEmpty && orgId != _loadedOrgId) {
      _loadedOrgId = orgId;
      _load(orgId);
    }
  }

  Future<void> _load(String orgId) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _remote.getOrganizationSettings(orgId);
      if (!mounted) return;
      _applyResponse(data);
      setState(() => _loading = false);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  void _applyResponse(Map<String, dynamic> data) {
    _defaultDurationMins =
        (data['defaultLessonDurationMins'] as num?)?.toInt() ?? 60;
    _lessonBufferMins = (data['lessonBufferMins'] as num?)?.toInt() ?? 10;
    _aiLessonNoteDrafting = (data['aiLessonNoteDrafting'] ?? true) == true;
    _autoRecordLiveLessons = data['autoRecordLiveLessons'] == true;
    _instantStudentBooking = data['instantStudentBooking'] == true;

    final catalog =
        (data['catalog'] as Map?)?.cast<String, dynamic>() ?? const {};
    List<SettingsCatalogOption> parseCatalog(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map(
            (e) => SettingsCatalogOption(
              value: e['value']?.toString() ?? '',
              label: e['label']?.toString() ?? '',
            ),
          )
          .where((o) => o.value.isNotEmpty)
          .toList(growable: false);
    }

    final parsedDurations = parseCatalog(catalog['lessonDurations']);
    final parsedBuffers = parseCatalog(catalog['bufferTimes']);
    if (parsedDurations.isNotEmpty) _durations = parsedDurations;
    if (parsedBuffers.isNotEmpty) _buffers = parsedBuffers;
  }

  Future<void> _patch(String orgId, Map<String, dynamic> patch) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final updated = await _remote.updateOrganizationSettings(orgId, patch);
      if (!mounted) return;
      _applyResponse(updated);
      setState(() => _saving = false);
      showSnackBar(context, 'Organization scheduling settings updated.');
    } on Object catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnackBar(context, err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    final canManage =
        context.watchCanManage(AppFeature.orgSchedulingAutomation);
    final isReadOnly =
        context.watchIsReadOnly(AppFeature.orgSchedulingAutomation);
    final density = context.visualDensity;

    return ProfileSubPageScaffold(
      title: 'Scheduling & automation',
      subtitle: 'Default lesson duration, buffers & booking automation',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: Icons.event_note_outlined,
              title: 'No organization selected',
              description:
                  'Select an active organization to configure scheduling and automation.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Loader(message: 'Loading organization settings…'),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load scheduling settings',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isReadOnly) ...[
                          const ReadOnlyPermissionBanner(
                            featureLabel: 'Scheduling & automation',
                          ),
                          SizedBox(height: density.sectionGap),
                        ],
                        const EduviaSectionHeader(
                          title: 'Scheduling defaults',
                          subtitle:
                              'Organization-wide duration and transition buffer between lessons',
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
                                    label: 'Default lesson duration',
                                    value: _defaultDurationMins.toString(),
                                    enabled: canManage && !_saving,
                                    options: _durations,
                                    onChanged: (value) {
                                      final parsed = int.tryParse(value ?? '');
                                      if (parsed == null) return;
                                      setState(
                                        () => _defaultDurationMins = parsed,
                                      );
                                      _patch(orgId, {
                                        'defaultLessonDurationMins': parsed,
                                      });
                                    },
                                  ),
                                  SizedBox(height: density.itemGap + 4),
                                  ProfileLabeledDropdown(
                                    label: 'Buffer between lessons',
                                    value: _lessonBufferMins.toString(),
                                    enabled: canManage && !_saving,
                                    options: _buffers,
                                    onChanged: (value) {
                                      final parsed = int.tryParse(value ?? '');
                                      if (parsed == null) return;
                                      setState(
                                        () => _lessonBufferMins = parsed,
                                      );
                                      _patch(orgId, {
                                        'lessonBufferMins': parsed,
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: density.sectionGap),
                        const EduviaSectionHeader(
                          title: 'Classroom & booking automation',
                          subtitle:
                              'AI summaries, automatic recording & instant booking',
                        ),
                        SizedBox(height: density.compactMode ? 7 : 10),
                        EduviaGroupedCard(
                          borderless: true,
                          children: [
                            ProfileSwitchRow(
                              icon: Icons.auto_awesome_outlined,
                              title: 'AI lesson note drafting',
                              subtitle:
                                  'Generate structured lesson summaries after sessions',
                              value: _aiLessonNoteDrafting,
                              enabled: canManage && !_saving,
                              onChanged: (v) {
                                setState(() => _aiLessonNoteDrafting = v);
                                _patch(orgId, {'aiLessonNoteDrafting': v});
                              },
                            ),
                            ProfileSwitchRow(
                              icon: Icons.fiber_smart_record_outlined,
                              title: 'Auto-record live lessons',
                              subtitle:
                                  'Record classroom sessions automatically for review',
                              value: _autoRecordLiveLessons,
                              enabled: canManage && !_saving,
                              onChanged: (v) {
                                setState(() => _autoRecordLiveLessons = v);
                                _patch(orgId, {'autoRecordLiveLessons': v});
                              },
                            ),
                            ProfileSwitchRow(
                              icon: Icons.bolt_rounded,
                              title: 'Instant student booking',
                              subtitle:
                                  'Approve open time slots without manual confirmation',
                              value: _instantStudentBooking,
                              enabled: canManage && !_saving,
                              onChanged: (v) {
                                setState(() => _instantStudentBooking = v);
                                _patch(orgId, {'instantStudentBooking': v});
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
    );
  }
}
