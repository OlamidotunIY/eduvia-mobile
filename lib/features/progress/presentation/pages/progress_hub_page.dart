/// Purpose:
///   Role-aware Progress & Mastery hub replacing the placeholder screen in the
///   Mobile navigation shell.
///
/// Responsibilities:
///   - Students: render their own [StudentMasteryPage] directly.
///   - Parents: list linked children and open each child's mastery path graph.
///   - Teachers / Admins: list org learners from `GET /orgs/:orgId/progress/students`
///     with search and tier filtering, opening each learner's mastery graph.
///
/// Non-responsibilities:
///   - Does not manage child registration (owned by `ParentChildrenPage`).
///
/// Collaborators:
///   - `ProgressRemoteDataSource`, `BillingRemoteDataSource`, `StudentMasteryPage`, `ProgressPaths`.
library;

import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/progress/data/datasources/progress_remote_data_source.dart';
import 'package:eduvia_mobile/features/progress/domain/entities/student_mastery_node.dart';
import 'package:eduvia_mobile/features/progress/presentation/pages/student_mastery_page.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ProgressHubPage extends StatefulWidget {
  const ProgressHubPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ProgressHubPage> createState() => _ProgressHubPageState();
}

class _ProgressHubPageState extends State<ProgressHubPage> {
  final _progressRemote = sl<ProgressRemoteDataSource>();
  final _billingRemote = sl<BillingRemoteDataSource>();
  final _searchCtrl = TextEditingController();

  List<ParentChildProfile> _children = const [];
  List<OrgStudentProgressItem> _orgStudents = const [];
  String _selectedTier = 'all';
  bool _loading = true;
  String? _error;
  String? _lastModeKey;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadForUser({
    required bool isParent,
    required String? orgId,
  }) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (isParent) {
        final children = await _billingRemote.listMyChildren();
        if (!mounted) return;
        setState(() {
          _children = children;
          _loading = false;
        });
      } else if (orgId != null && orgId.isNotEmpty) {
        final students = await _progressRemote.getOrgStudentsProgress(
          orgId: orgId,
          search: _searchCtrl.text,
          masteryTier: _selectedTier,
        );
        if (!mounted) return;
        setState(() {
          _orgStudents = students;
          _loading = false;
        });
      } else {
        setState(() {
          _orgStudents = const [];
          _loading = false;
        });
      }
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    if (user == null) {
      return const Scaffold(body: Center(child: Loader()));
    }

    if (user.isStudent) {
      final masteryView = StudentMasteryPage(
        studentId: user.id,
        orgId: user.activeOrganizationId,
        studentName: user.firstName,
        embedded: true,
      );
      if (widget.embedded) return masteryView;
      return Scaffold(
        appBar: AppBar(title: const Text('My Mastery')),
        body: masteryView,
      );
    }

    final isParent = user.isParent;
    final orgId = user.activeOrganizationId;
    final modeKey = '${user.id}|$isParent|${orgId ?? ''}';
    if (_lastModeKey != modeKey) {
      _lastModeKey = modeKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadForUser(isParent: isParent, orgId: orgId);
      });
    }

    final content = RefreshIndicator(
      onRefresh: () => _loadForUser(isParent: isParent, orgId: orgId),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (!isParent) ...[
            TextField(
              controller: _searchCtrl,
              onSubmitted: (_) =>
                  _loadForUser(isParent: false, orgId: orgId),
              decoration: InputDecoration(
                hintText: 'Search learners by name or email...',
                prefixIcon: const Icon(LucideIcons.search, size: 18),
                isDense: true,
                filled: true,
                fillColor: context.pallet.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide(color: context.pallet.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide(color: context.pallet.border),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final tier in const [
                    'all',
                    'Mastered',
                    'Proficient',
                    'In Progress',
                    'Needs Support',
                  ]) ...[
                    ChoiceChip(
                      label: Text(tier == 'all' ? 'All Tiers' : tier),
                      selected: _selectedTier == tier,
                      onSelected: (_) {
                        setState(() => _selectedTier = tier);
                        _loadForUser(isParent: false, orgId: orgId);
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Loader(),
            )
          else if (_error != null)
            EduviaErrorState(
              title: 'Could not load progress',
              message: _error!,
              onRetry: () => _loadForUser(isParent: isParent, orgId: orgId),
            )
          else if (isParent) ...[
            if (_children.isEmpty)
              const EduviaEmptyState(
                icon: LucideIcons.sparkles,
                title: 'No linked learners yet',
                description:
                    'Register or link a child account to inspect their curriculum mastery path.',
              )
            else
              for (final child in _children) ...[
                _LearnerRowCard(
                  name: child.fullName,
                  subtitle: child.gradeLevel ?? child.email ?? 'Student',
                  badgeLabel: 'View path',
                  onTap: () => context.push(
                    ProgressPaths.studentDetail(
                      child.id,
                      orgId: orgId,
                      name: child.fullName,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
          ] else ...[
            if (orgId == null || orgId.isEmpty)
              const EduviaEmptyState(
                icon: LucideIcons.building2,
                title: 'Select an active academy',
                description:
                    'Choose an organization workspace to view learner mastery progress.',
              )
            else if (_orgStudents.isEmpty)
              const EduviaEmptyState(
                icon: LucideIcons.users,
                title: 'No learner progress records yet',
                description:
                    'Enrolled learners will appear here as assessments and lessons are recorded.',
              )
            else
              for (final student in _orgStudents) ...[
                _LearnerRowCard(
                  name: student.fullName,
                  subtitle:
                      '${student.masteredTopicsCount} mastered · ${student.totalLessonsAttended} lessons',
                  badgeLabel: student.masteryPercent != null
                      ? '${student.masteryPercent}%'
                      : student.masteryTier,
                  onTap: () => context.push(
                    ProgressPaths.studentDetail(
                      student.studentId,
                      orgId: orgId,
                      name: student.fullName,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ],
      ),
    );

    if (widget.embedded) return content;

    return Scaffold(
      appBar: AppBar(
        title: Text(isParent ? 'Reports & Progress' : 'Student Progress'),
      ),
      body: content,
    );
  }
}

class _LearnerRowCard extends StatelessWidget {
  const _LearnerRowCard({
    required this.name,
    required this.subtitle,
    required this.badgeLabel,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final String badgeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      onTap: onTap,
      child: EduviaCard(
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: pallet.primary.withValues(alpha: 0.14),
              child: Icon(
                LucideIcons.sparkles,
                size: 18,
                color: pallet.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: textTheme.titleSmall),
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
            EduviaBadge(
              label: badgeLabel,
              variant: EduviaBadgeVariant.primarySoft,
              compact: true,
            ),
            const SizedBox(width: 4),
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: pallet.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}
