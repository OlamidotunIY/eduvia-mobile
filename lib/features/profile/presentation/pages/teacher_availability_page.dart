import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class _DayAvailability {
  const _DayAvailability({
    required this.dayOfWeek,
    required this.label,
    required this.enabled,
    required this.startTime,
    required this.endTime,
  });

  final int dayOfWeek;
  final String label;
  final bool enabled;
  final String startTime;
  final String endTime;

  _DayAvailability copyWith({
    bool? enabled,
    String? startTime,
    String? endTime,
  }) {
    return _DayAvailability(
      dayOfWeek: dayOfWeek,
      label: label,
      enabled: enabled ?? this.enabled,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

/// Per-teacher recurring weekly availability page under Educator & Teaching.
class TeacherAvailabilityPage extends StatefulWidget {
  const TeacherAvailabilityPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<TeacherAvailabilityPage> createState() =>
      _TeacherAvailabilityPageState();
}

class _TeacherAvailabilityPageState extends State<TeacherAvailabilityPage> {
  final _remote = sl<ProfileRemoteDataSource>();
  String? _loadedKey;
  bool _loading = false;
  bool _saving = false;
  String? _error;

  List<_DayAvailability> _days = const [
    _DayAvailability(dayOfWeek: 1, label: 'Monday', enabled: true, startTime: '09:00', endTime: '17:00'),
    _DayAvailability(dayOfWeek: 2, label: 'Tuesday', enabled: true, startTime: '09:00', endTime: '17:00'),
    _DayAvailability(dayOfWeek: 3, label: 'Wednesday', enabled: true, startTime: '09:00', endTime: '17:00'),
    _DayAvailability(dayOfWeek: 4, label: 'Thursday', enabled: true, startTime: '09:00', endTime: '17:00'),
    _DayAvailability(dayOfWeek: 5, label: 'Friday', enabled: true, startTime: '09:00', endTime: '17:00'),
    _DayAvailability(dayOfWeek: 6, label: 'Saturday', enabled: false, startTime: '09:00', endTime: '13:00'),
    _DayAvailability(dayOfWeek: 0, label: 'Sunday', enabled: false, startTime: '09:00', endTime: '13:00'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userState = context.read<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgId = user?.activeOrganizationId;
    if (user != null && orgId != null && orgId.isNotEmpty) {
      final key = '$orgId:${user.id}';
      if (key != _loadedKey) {
        _loadedKey = key;
        _load(orgId: orgId, teacherId: user.id);
      }
    }
  }

  Future<void> _load({required String orgId, required String teacherId}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _remote.getTeacherAvailability(
        orgId: orgId,
        teacherId: teacherId,
      );
      if (!mounted) return;
      final slots = (data['slots'] as List?)?.whereType<Map>().toList() ?? [];
      if (slots.isNotEmpty) {
        final byDay = <int, Map>{};
        for (final slot in slots) {
          final dow = (slot['dayOfWeek'] as num?)?.toInt();
          if (dow != null && !byDay.containsKey(dow)) {
            byDay[dow] = slot;
          }
        }
        _days = _days
            .map((d) {
              final match = byDay[d.dayOfWeek];
              return d.copyWith(
                enabled: match != null,
                startTime: match?['startTime']?.toString() ?? d.startTime,
                endTime: match?['endTime']?.toString() ?? d.endTime,
              );
            })
            .toList(growable: false);
      }
      setState(() => _loading = false);
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  Future<void> _pickTime(int index, {required bool isStart}) async {
    final day = _days[index];
    final currentStr = isStart ? day.startTime : day.endTime;
    final parts = currentStr.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      _days = [
        for (var i = 0; i < _days.length; i++)
          if (i == index)
            isStart
                ? _days[i].copyWith(startTime: formatted)
                : _days[i].copyWith(endTime: formatted)
          else
            _days[i],
      ];
    });
  }

  Future<void> _save({
    required String orgId,
    required String teacherId,
    required String timezone,
  }) async {
    setState(() => _saving = true);
    try {
      final slots = _days
          .where((d) => d.enabled)
          .map(
            (d) => {
              'dayOfWeek': d.dayOfWeek,
              'startTime': d.startTime,
              'endTime': d.endTime,
            },
          )
          .toList(growable: false);
      await _remote.setTeacherAvailability(
        orgId: orgId,
        teacherId: teacherId,
        timezone: timezone,
        slots: slots,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      showSnackBar(context, 'Teaching availability saved.');
    } on Object catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnackBar(context, err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final orgId = user?.activeOrganizationId;
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return ProfileSubPageScaffold(
      title: 'My availability',
      subtitle: 'Recurring weekly hours when learners can book you',
      embedded: widget.embedded,
      child: user == null || orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: Icons.calendar_today_outlined,
              title: 'No active organization',
              description:
                  'Join or select an organization to configure your teaching schedule.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Loader(message: 'Loading your availability…'),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load availability',
                      message: _error!,
                      onRetry: () => _load(orgId: orgId, teacherId: user.id),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        EduviaSectionHeader(
                          title: 'Weekly teaching schedule',
                          subtitle: 'Timezone: ${user.timezone ?? 'UTC'}',
                        ),
                        SizedBox(height: density.compactMode ? 7 : 10),
                        EduviaGroupedCard(
                          borderless: true,
                          children: [
                            for (var i = 0; i < _days.length; i++)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Switch(
                                      value: _days[i].enabled,
                                      onChanged: _saving
                                          ? null
                                          : (v) => setState(() {
                                              _days = [
                                                for (var j = 0; j < _days.length; j++)
                                                  if (j == i)
                                                    _days[j].copyWith(enabled: v)
                                                  else
                                                    _days[j],
                                              ];
                                            }),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _days[i].label,
                                        style: textTheme.titleSmall,
                                      ),
                                    ),
                                    if (_days[i].enabled) ...[
                                      TextButton(
                                        onPressed: _saving
                                            ? null
                                            : () => _pickTime(i, isStart: true),
                                        child: Text(_days[i].startTime),
                                      ),
                                      Text(
                                        '–',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: pallet.mutedForeground,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: _saving
                                            ? null
                                            : () => _pickTime(i, isStart: false),
                                        child: Text(_days[i].endTime),
                                      ),
                                    ] else
                                      Text(
                                        'Unavailable',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: pallet.mutedForeground,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: density.sectionGap),
                        EduviaButton(
                          label: _saving ? 'Saving…' : 'Save availability',
                          isLoading: _saving,
                          onPressed: _saving
                              ? null
                              : () => _save(
                                  orgId: orgId,
                                  teacherId: user.id,
                                  timezone: user.timezone ?? 'UTC',
                                ),
                        ),
                      ],
                    ),
    );
  }
}
