/// Purpose: Web-parity Learners tab inside ClassroomDetailPage backed by EduviaDataTable.
/// Responsibilities: Displays enrolled learners with pagination, search, status filter, and Invite Parent / Enroll Learners action buttons.
/// Non-responsibilities: Does not call backend APIs directly; invokes parent callbacks for invite/enroll sheets.
/// Collaborators: EduviaDataTable, EduviaBadge, ClassroomDetailPage.
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/index.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_page_header_row.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/domain/entities/classroom_student.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _LearnerStatusFilter { all, active, removed }

class ClassroomLearnersTab extends StatefulWidget {
  const ClassroomLearnersTab({
    super.key,
    required this.state,
    this.onInviteParent,
    this.onEnrollLearners,
  });

  final ClassroomDetailLoaded state;
  final VoidCallback? onInviteParent;
  final VoidCallback? onEnrollLearners;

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

  String _statusLabel(_LearnerStatusFilter f) => switch (f) {
        _LearnerStatusFilter.all => 'All statuses',
        _LearnerStatusFilter.active => 'Active',
        _LearnerStatusFilter.removed => 'Removed',
      };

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
      return s.displayName.toLowerCase().contains(normalized) ||
          (s.email?.toLowerCase().contains(normalized) ?? false);
    }).toList(growable: false);

    final filterMenu = PopupMenuButton<_LearnerStatusFilter>(
      tooltip: 'Filter status',
      initialValue: _statusFilter,
      onSelected: (next) => setState(() => _statusFilter = next),
      itemBuilder: (_) => _LearnerStatusFilter.values
          .map(
            (f) => CheckedPopupMenuItem<_LearnerStatusFilter>(
              value: f,
              checked: _statusFilter == f,
              child: Text(_statusLabel(f)),
            ),
          )
          .toList(),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: pallet.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.listFilter, size: 14, color: pallet.mutedForeground),
            const SizedBox(width: 6),
            Text(_statusLabel(_statusFilter), style: textTheme.labelMedium),
          ],
        ),
      ),
    );

    final columns = <EduviaDataTableColumn<ClassroomStudent>>[
      EduviaDataTableColumn<ClassroomStudent>(
        id: 'learner',
        label: 'Learner',
        minWidth: 190,
        flex: 3,
        canHide: false,
        cellBuilder: (_, s) => Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: pallet.primary.withValues(alpha: 0.14),
              child: Text(
                s.displayName.isNotEmpty ? s.displayName[0].toUpperCase() : 'L',
                style: textTheme.labelSmall?.copyWith(
                  color: pallet.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                s.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
      EduviaDataTableColumn<ClassroomStudent>(
        id: 'email',
        label: 'Email',
        minWidth: 180,
        flex: 2,
        cellBuilder: (_, s) => Text(
          s.email ?? '—',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
        ),
      ),
      EduviaDataTableColumn<ClassroomStudent>(
        id: 'enrolled',
        label: 'Enrolled',
        minWidth: 115,
        flex: 1,
        cellBuilder: (_, s) => Text(
          DateFormat('MMM d, y').format(s.enrolledAt.toLocal()),
          style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
        ),
      ),
      EduviaDataTableColumn<ClassroomStudent>(
        id: 'status',
        label: 'Status',
        minWidth: 95,
        flex: 1,
        cellBuilder: (_, s) => EduviaBadge(
          label: s.isActive ? 'Active' : 'Removed',
          variant: s.isActive
              ? EduviaBadgeVariant.primarySoft
              : EduviaBadgeVariant.secondary,
          compact: true,
        ),
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EduviaPageHeaderRow(
            leading: Column(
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
            trailing: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onInviteParent,
                  icon: const Icon(LucideIcons.mailPlus, size: 15),
                  label: const Text('Invite parent'),
                ),
                FilledButton.icon(
                  onPressed: widget.onEnrollLearners,
                  icon: const Icon(LucideIcons.userPlus, size: 15),
                  label: const Text('Enroll learners'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          EduviaDataTable<ClassroomStudent>(
            columns: columns,
            items: filtered,
            searchController: _searchController,
            searchQuery: _query,
            searchPlaceholder: 'Search learners...',
            onSearchChanged: (v) => setState(() => _query = v),
            filterSlot: filterMenu,
            emptyIcon: LucideIcons.users,
            emptyTitle: 'No learners enrolled yet',
            emptyDescription:
                'Invite a parent or enroll an existing learner to populate this classroom.',
          ),
        ],
      ),
    );
  }
}
