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

/// Standalone Organization Policies page backed by
/// `GET/PATCH /organizations/:orgId/policy`.
class OrgPoliciesPage extends StatefulWidget {
  const OrgPoliciesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgPoliciesPage> createState() => _OrgPoliciesPageState();
}

class _OrgPoliciesPageState extends State<OrgPoliciesPage> {
  final _remote = sl<ProfileRemoteDataSource>();
  String? _loadedOrgId;
  bool _loading = false;
  bool _saving = false;
  String? _error;

  int _minimumBookingNoticeHours = 24;
  int _cancellationWindowHours = 48;
  int _noShowWaitMinutes = 15;
  bool _autoRescheduleOnNoShow = true;
  bool _lessonPlanRequired = false;
  int _reportRequiredWithinHours = 24;

  static const _noticeOptions = [
    SettingsCatalogOption(value: '0', label: 'No minimum notice'),
    SettingsCatalogOption(value: '2', label: '2 hours'),
    SettingsCatalogOption(value: '6', label: '6 hours'),
    SettingsCatalogOption(value: '12', label: '12 hours'),
    SettingsCatalogOption(value: '24', label: '24 hours'),
    SettingsCatalogOption(value: '48', label: '48 hours'),
  ];

  static const _cancellationOptions = [
    SettingsCatalogOption(value: '0', label: 'Anytime'),
    SettingsCatalogOption(value: '12', label: '12 hours before'),
    SettingsCatalogOption(value: '24', label: '24 hours before'),
    SettingsCatalogOption(value: '48', label: '48 hours before'),
    SettingsCatalogOption(value: '72', label: '72 hours before'),
  ];

  static const _noShowOptions = [
    SettingsCatalogOption(value: '5', label: '5 minutes'),
    SettingsCatalogOption(value: '10', label: '10 minutes'),
    SettingsCatalogOption(value: '15', label: '15 minutes'),
    SettingsCatalogOption(value: '20', label: '20 minutes'),
    SettingsCatalogOption(value: '30', label: '30 minutes'),
  ];

  static const _reportSlaOptions = [
    SettingsCatalogOption(value: '6', label: 'Within 6 hours'),
    SettingsCatalogOption(value: '12', label: 'Within 12 hours'),
    SettingsCatalogOption(value: '24', label: 'Within 24 hours'),
    SettingsCatalogOption(value: '48', label: 'Within 48 hours'),
    SettingsCatalogOption(value: '72', label: 'Within 72 hours'),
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
      final data = await _remote.getOrganizationPolicy(orgId);
      if (!mounted) return;
      _applyPolicy(data);
      setState(() => _loading = false);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  void _applyPolicy(Map<String, dynamic> data) {
    _minimumBookingNoticeHours =
        (data['minimumBookingNoticeHours'] as num?)?.toInt() ?? 24;
    _cancellationWindowHours =
        (data['cancellationWindowHours'] as num?)?.toInt() ?? 48;
    _noShowWaitMinutes = (data['noShowWaitMinutes'] as num?)?.toInt() ?? 15;
    _autoRescheduleOnNoShow = (data['autoRescheduleOnNoShow'] ?? true) == true;
    _lessonPlanRequired = data['lessonPlanRequired'] == true;
    _reportRequiredWithinHours =
        (data['reportRequiredWithinHours'] as num?)?.toInt() ?? 24;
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

  Future<void> _patch(String orgId, Map<String, dynamic> patch) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final updated = await _remote.updateOrganizationPolicy(orgId, patch);
      if (!mounted) return;
      _applyPolicy(updated);
      setState(() => _saving = false);
      showSnackBar(context, 'Organization policy updated.');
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
    final canManage = context.watchCanManage(AppFeature.orgPolicies);
    final isReadOnly = context.watchIsReadOnly(AppFeature.orgPolicies);
    final density = context.visualDensity;

    return ProfileSubPageScaffold(
      title: 'Policies',
      subtitle: 'Booking notice, cancellation, no-show & reporting standards',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: Icons.rule_outlined,
              title: 'No organization selected',
              description:
                  'Select an active organization to view or edit policies.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Loader(message: 'Loading organization policies…'),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load organization policies',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isReadOnly) ...[
                          const ReadOnlyPermissionBanner(
                            featureLabel: 'Organization policies',
                          ),
                          SizedBox(height: density.sectionGap),
                        ],
                        const EduviaSectionHeader(
                          title: 'Booking & cancellation windows',
                          subtitle:
                              'Organization-wide timing thresholds for bookings and attendance',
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
                                    label: 'Minimum booking notice',
                                    value:
                                        _minimumBookingNoticeHours.toString(),
                                    enabled: canManage && !_saving,
                                    options: _withCurrent(
                                      _noticeOptions,
                                      _minimumBookingNoticeHours,
                                      'hours',
                                    ),
                                    onChanged: (value) {
                                      final parsed = int.tryParse(value ?? '');
                                      if (parsed == null) return;
                                      setState(
                                        () => _minimumBookingNoticeHours =
                                            parsed,
                                      );
                                      _patch(orgId, {
                                        'minimumBookingNoticeHours': parsed,
                                      });
                                    },
                                  ),
                                  SizedBox(height: density.itemGap + 4),
                                  ProfileLabeledDropdown(
                                    label: 'Cancellation window',
                                    value: _cancellationWindowHours.toString(),
                                    enabled: canManage && !_saving,
                                    options: _withCurrent(
                                      _cancellationOptions,
                                      _cancellationWindowHours,
                                      'hours before',
                                    ),
                                    onChanged: (value) {
                                      final parsed = int.tryParse(value ?? '');
                                      if (parsed == null) return;
                                      setState(
                                        () => _cancellationWindowHours = parsed,
                                      );
                                      _patch(orgId, {
                                        'cancellationWindowHours': parsed,
                                      });
                                    },
                                  ),
                                  SizedBox(height: density.itemGap + 4),
                                  ProfileLabeledDropdown(
                                    label: 'No-show wait time',
                                    value: _noShowWaitMinutes.toString(),
                                    enabled: canManage && !_saving,
                                    options: _withCurrent(
                                      _noShowOptions,
                                      _noShowWaitMinutes,
                                      'minutes',
                                    ),
                                    onChanged: (value) {
                                      final parsed = int.tryParse(value ?? '');
                                      if (parsed == null) return;
                                      setState(
                                        () => _noShowWaitMinutes = parsed,
                                      );
                                      _patch(orgId, {
                                        'noShowWaitMinutes': parsed,
                                      });
                                    },
                                  ),
                                  SizedBox(height: density.itemGap + 4),
                                  ProfileLabeledDropdown(
                                    label: 'Report required within',
                                    value:
                                        _reportRequiredWithinHours.toString(),
                                    enabled: canManage && !_saving,
                                    options: _withCurrent(
                                      _reportSlaOptions,
                                      _reportRequiredWithinHours,
                                      'hours',
                                    ),
                                    onChanged: (value) {
                                      final parsed = int.tryParse(value ?? '');
                                      if (parsed == null) return;
                                      setState(
                                        () => _reportRequiredWithinHours =
                                            parsed,
                                      );
                                      _patch(orgId, {
                                        'reportRequiredWithinHours': parsed,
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
                          title: 'Operational compliance',
                          subtitle:
                              'No-show handling and lesson preparation expectations',
                        ),
                        SizedBox(height: density.compactMode ? 7 : 10),
                        EduviaGroupedCard(
                          borderless: true,
                          children: [
                            ProfileSwitchRow(
                              icon: Icons.event_repeat_rounded,
                              title: 'Auto-reschedule on no-show',
                              subtitle:
                                  'Automatically offer replacement booking when a no-show occurs',
                              value: _autoRescheduleOnNoShow,
                              enabled: canManage && !_saving,
                              onChanged: (v) {
                                setState(() => _autoRescheduleOnNoShow = v);
                                _patch(orgId, {'autoRescheduleOnNoShow': v});
                              },
                            ),
                            ProfileSwitchRow(
                              icon: Icons.menu_book_outlined,
                              title: 'Lesson plan required',
                              subtitle:
                                  'Require educators to attach a lesson plan before sessions start',
                              value: _lessonPlanRequired,
                              enabled: canManage && !_saving,
                              onChanged: (v) {
                                setState(() => _lessonPlanRequired = v);
                                _patch(orgId, {'lessonPlanRequired': v});
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
    );
  }
}
