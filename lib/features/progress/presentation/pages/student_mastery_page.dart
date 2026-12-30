/// Purpose:
///   Full curriculum mastery graph screen for a single learner, mirroring Web's
///   `StudentMasteryTree` inside `StudentProgressProfilePage`.
///
/// Responsibilities:
///   - Fetch `GET /students/:studentId/mastery-graph` via `ProgressRemoteDataSource`.
///   - Provide search and status filter chips (`All`, `Mastered`, `In Progress`, `Not Started`).
///   - Render `MasteryPathGraph` and open `showMasteryNodeDetailSheet` on node tap.
///   - Allow teachers/admins with `assessments:mark` permission to override scores.
///
/// Non-responsibilities:
///   - Does not compute curriculum resolution or mastery percentages.
///
/// Collaborators:
///   - `ProgressRemoteDataSource`, `MasteryPathGraph`, `showMasteryNodeDetailSheet`, `RbacCubit`.
library;

import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/rbac/rbac_cubit.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/progress/data/datasources/progress_remote_data_source.dart';
import 'package:eduvia_mobile/features/progress/domain/entities/student_mastery_node.dart';
import 'package:eduvia_mobile/features/progress/presentation/widgets/mastery_node_detail_sheet.dart';
import 'package:eduvia_mobile/features/progress/presentation/widgets/mastery_path_graph.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class StudentMasteryPage extends StatefulWidget {
  const StudentMasteryPage({
    super.key,
    required this.studentId,
    this.orgId,
    this.studentName,
    this.embedded = false,
  });

  final String studentId;
  final String? orgId;
  final String? studentName;
  final bool embedded;

  @override
  State<StudentMasteryPage> createState() => _StudentMasteryPageState();
}

class _StudentMasteryPageState extends State<StudentMasteryPage> {
  final _remote = sl<ProgressRemoteDataSource>();
  final _searchCtrl = TextEditingController();

  List<StudentMasteryNode> _nodes = const [];
  String _statusFilter = 'all';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (widget.studentId.trim().isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Missing student identifier.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await _remote.getStudentMasteryGraph(
        studentId: widget.studentId,
        orgId: widget.orgId,
      );
      if (!mounted) return;
      setState(() {
        _nodes = rows;
        _loading = false;
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  List<StudentMasteryNode> get _filteredNodes {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _nodes.where((n) {
      final matchesSearch = q.isEmpty ||
          n.displayTitle.toLowerCase().contains(q) ||
          n.displayUnit.toLowerCase().contains(q) ||
          (n.curriculumCode?.toLowerCase().contains(q) ?? false);
      final matchesStatus = switch (_statusFilter) {
        'mastered' => n.status == MasteryNodeStatus.mastered,
        'in_progress' => n.status == MasteryNodeStatus.inProgress,
        'not_started' => n.status == MasteryNodeStatus.notStarted,
        _ => true,
      };
      return matchesSearch && matchesStatus;
    }).toList(growable: false);
  }

  void _openNodeDetails(StudentMasteryNode node, bool canOverride) {
    final orgId = widget.orgId;
    final allowEdit = canOverride && orgId != null && orgId.isNotEmpty;
    showMasteryNodeDetailSheet(
      context: context,
      node: node,
      canOverride: allowEdit,
      onSaveOverride: allowEdit
          ? (scorePercent) async {
              await _remote.applyMasteryOverride(
                studentId: widget.studentId,
                nodeId: node.nodeId,
                orgId: orgId,
                scorePercent: scorePercent,
              );
              await _load();
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final rbac = context.watch<RbacCubit>();
    final canOverride = rbac.hasPermission('assessments:mark') &&
        widget.orgId != null &&
        widget.orgId!.isNotEmpty;
    final filtered = _filteredNodes;
    final nodeById = {for (final n in filtered) n.nodeId: n};

    final body = RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (!_loading && _error == null) ...[
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search topics by name, strand, or code...',
                prefixIcon: const Icon(LucideIcons.search, size: 18),
                isDense: true,
                filled: true,
                fillColor: pallet.card,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide(color: pallet.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide(color: pallet.border),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All (${_nodes.length})',
                    selected: _statusFilter == 'all',
                    onTap: () => setState(() => _statusFilter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Mastered',
                    selected: _statusFilter == 'mastered',
                    onTap: () => setState(() => _statusFilter = 'mastered'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'In Progress',
                    selected: _statusFilter == 'in_progress',
                    onTap: () => setState(() => _statusFilter = 'in_progress'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Not Started',
                    selected: _statusFilter == 'not_started',
                    onTap: () => setState(() => _statusFilter = 'not_started'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Loader(),
            )
          else if (_error != null)
            EduviaErrorState(
              title: 'Could not load mastery graph',
              message: _error!,
              onRetry: _load,
            )
          else
            MasteryPathGraph(
              items: filtered.map((n) => n.toPathItem()).toList(growable: false),
              onNodeTap: (item) {
                final node = nodeById[item.nodeId];
                if (node != null) _openNodeDetails(node, canOverride);
              },
            ),
        ],
      ),
    );

    if (widget.embedded) return body;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.studentName != null && widget.studentName!.trim().isNotEmpty
              ? '${widget.studentName!.trim()} — Mastery'
              : 'Curriculum Mastery',
        ),
      ),
      body: body,
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? pallet.primaryForeground : pallet.foreground,
          ),
      selectedColor: pallet.primary,
      backgroundColor: pallet.card,
      side: BorderSide(color: selected ? pallet.primary : pallet.border),
    );
  }
}
