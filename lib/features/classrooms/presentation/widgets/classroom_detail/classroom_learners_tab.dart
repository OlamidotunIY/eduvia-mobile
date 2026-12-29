import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _LearnerStatusFilter { all, active, removed }

/// Web-aligned Learners tab with search, status filter, and DataTable.
class ClassroomLearnersTab extends StatefulWidget {
  const ClassroomLearnersTab({super.key, required this.state});

  final ClassroomDetailLoaded state;

  @override
  State<ClassroomLearnersTab> createState() => _ClassroomLearnersTabState();
}

class _ClassroomLearnersTabState extends State<ClassroomLearnersTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _LearnerStatusFilter _statusFilter = _LearnerStatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final students = widget.state.students;
    final normalized = _query.trim().toLowerCase();

    final filtered = students.where((s) {
      final matchesStatus = switch (_statusFilter) {
        _LearnerStatusFilter.all => true,
        _LearnerStatusFilter.active => s.isActive,
        _LearnerStatusFilter.removed => !s.isActive,
      };
      if (!matchesStatus) return false;
      if (normalized.isEmpty) return true;
      final nameHit = s.displayName.toLowerCase().contains(normalized);
      final emailHit = s.email?.toLowerCase().contains(normalized) ?? false;
      return nameHit || emailHit;
    }).toList(growable: false);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header row
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Learners (${students.length})',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Manage learners enrolled in this classroom.',
                        style: textTheme.bodySmall?.copyWith(
                          color: pallet.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Search + Status filter
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v),
                        textInputAction: TextInputAction.search,
                        style: textTheme.bodySmall,
                        decoration: InputDecoration(
                          hintText: 'Search learners...',
                          prefixIcon: const Icon(LucideIcons.search, size: 15),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 34),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          filled: true,
                          fillColor: pallet.card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide(color: pallet.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide(color: pallet.border),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<_LearnerStatusFilter>(
                    initialValue: _statusFilter,
                    onSelected: (v) => setState(() => _statusFilter = v),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: _LearnerStatusFilter.all,
                        child: Text('All status'),
                      ),
                      PopupMenuItem(
                        value: _LearnerStatusFilter.active,
                        child: Text('Active'),
                      ),
                      PopupMenuItem(
                        value: _LearnerStatusFilter.removed,
                        child: Text('Removed'),
                      ),
                    ],
                    child: Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: pallet.card,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: pallet.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            switch (_statusFilter) {
                              _LearnerStatusFilter.all => 'All status',
                              _LearnerStatusFilter.active => 'Active',
                              _LearnerStatusFilter.removed => 'Removed',
                            },
                            style: textTheme.labelMedium,
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            LucideIcons.chevronDown,
                            size: 13,
                            color: pallet.mutedForeground,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (students.isEmpty)
                const EduviaEmptyState(
                  icon: LucideIcons.users,
                  title: 'No learners enrolled',
                  description:
                      'Enroll students or invite parents from your workspace to populate this classroom.',
                )
              else if (filtered.isEmpty)
                EduviaEmptyState(
                  compact: true,
                  icon: LucideIcons.searchX,
                  title: 'No matching learners',
                  description: 'Try searching another name or status.',
                  actionLabel: 'Clear search',
                  onAction: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _statusFilter = _LearnerStatusFilter.all;
                    });
                  },
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: pallet.card,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: pallet.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowHeight: 40,
                      dataRowMinHeight: 50,
                      dataRowMaxHeight: 56,
                      horizontalMargin: 14,
                      columnSpacing: 18,
                      headingRowColor: WidgetStatePropertyAll(
                        pallet.muted.withValues(alpha: 0.6),
                      ),
                      columns: const [
                        DataColumn(label: Text('Learner')),
                        DataColumn(label: Text('Email / ID')),
                        DataColumn(label: Text('Enrolled on')),
                        DataColumn(label: Text('Status')),
                      ],
                      rows: filtered.map((s) {
                        final initials = s.displayName.isNotEmpty
                            ? s.displayName
                                .trim()
                                .split(RegExp(r'\s+'))
                                .take(2)
                                .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
                                .join()
                            : 'L';
                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor:
                                        pallet.primary.withValues(alpha: 0.12),
                                    child: Text(
                                      initials,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: pallet.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    s.displayName,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              Text(
                                s.email ?? s.studentId,
                                style: textTheme.bodySmall?.copyWith(
                                  color: pallet.mutedForeground,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                DateFormat('d MMM yyyy')
                                    .format(s.enrolledAt.toLocal()),
                                style: textTheme.bodySmall,
                              ),
                            ),
                            DataCell(
                              EduviaBadge(
                                label: s.isActive ? 'Active' : 'Removed',
                                variant: s.isActive
                                    ? EduviaBadgeVariant.primarySoft
                                    : EduviaBadgeVariant.outline,
                                compact: true,
                              ),
                            ),
                          ],
                        );
                      }).toList(growable: false),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
