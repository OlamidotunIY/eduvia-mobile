import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_info_banner.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/bloc/classroom_detail_bloc.dart';
import 'package:eduvia_mobile/features/classrooms/presentation/widgets/classroom_student_tile.dart';
import 'package:flutter/material.dart';

/// Enrolled learners roster tab for [ClassroomDetailPage].
class ClassroomLearnersTab extends StatefulWidget {
  const ClassroomLearnersTab({super.key, required this.state});

  final ClassroomDetailLoaded state;

  @override
  State<ClassroomLearnersTab> createState() => _ClassroomLearnersTabState();
}

class _ClassroomLearnersTabState extends State<ClassroomLearnersTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final students = widget.state.students;
    final activeCount = students.where((s) => s.isActive).length;
    final normalized = _query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? students
        : students.where((s) {
            final nameHit = s.displayName.toLowerCase().contains(normalized);
            final emailHit =
                s.email?.toLowerCase().contains(normalized) ?? false;
            return nameHit || emailHit;
          }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          children: [
            const EduviaInfoBanner(
              message: 'Learner enrollment changes are managed on Eduvia Web.',
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                EduviaBadge(
                  label: '$activeCount active learners',
                  variant: EduviaBadgeVariant.primarySoft,
                ),
                const SizedBox(width: 8),
                EduviaBadge(
                  label: '${students.length} total',
                  variant: EduviaBadgeVariant.secondary,
                ),
              ],
            ),
            if (students.length > 5) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search learners by name or email...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? Semantics(
                          button: true,
                          label: 'Clear learner search',
                          child: IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                        )
                      : null,
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (students.isEmpty)
              const EduviaEmptyState(
                icon: Icons.people_outline_rounded,
                title: 'No learners enrolled',
                description:
                    'Enroll students to this classroom from Eduvia Web.',
              )
            else if (filtered.isEmpty)
              EduviaEmptyState(
                compact: true,
                icon: Icons.search_off_rounded,
                title: 'No matching learners',
                description: 'Try searching another name or email address.',
                actionLabel: 'Clear search',
                onAction: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              )
            else
              EduviaGroupedCard(
                borderless: true,
                children: [
                  for (final student in filtered)
                    ClassroomStudentTile(
                      student: student,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
