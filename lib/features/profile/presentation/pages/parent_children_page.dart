import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/eduvia_data_table.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/eduvia_data_table_column.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_view_toggle.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/widgets/register_child_sheet.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Parent hub for linked learner profiles with full-width DataTable + Card grid toggle.
class ParentChildrenPage extends StatefulWidget {
  const ParentChildrenPage({
    super.key,
    this.embedded = false,
    this.showBackButton = true,
  });

  final bool embedded;
  final bool showBackButton;

  @override
  State<ParentChildrenPage> createState() => _ParentChildrenPageState();
}

class _ParentChildrenPageState extends State<ParentChildrenPage> {
  final _billingRemote = sl<BillingRemoteDataSource>();
  List<ParentChildProfile> _children = const [];
  EduviaDataViewMode _viewMode = EduviaDataViewMode.table;
  String _searchQuery = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _billingRemote.listMyChildren();
      if (!mounted) return;
      setState(() {
        _children = list;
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

  Future<void> _addChild() async {
    final created = await showRegisterChildSheet(context);
    if (!mounted) return;
    if (created != null) {
      await _load();
    }
  }

  void _openChildMastery(ParentChildProfile child) {
    context.push(
      ProgressPaths.studentDetail(child.id, name: child.fullName),
    );
  }

  List<ParentChildProfile> get _filteredChildren {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _children;
    return _children.where((c) {
      return c.fullName.toLowerCase().contains(q) ||
          (c.email?.toLowerCase().contains(q) ?? false) ||
          (c.gradeLevel?.toLowerCase().contains(q) ?? false);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredChildren;

    final viewToggle = EduviaDataViewToggle(
      mode: _viewMode,
      onChanged: (mode) => setState(() => _viewMode = mode),
    );

    final columns = <EduviaDataTableColumn<ParentChildProfile>>[
      EduviaDataTableColumn<ParentChildProfile>(
        id: 'learner',
        label: 'Learner',
        minWidth: 190,
        flex: 2,
        canHide: false,
        cellBuilder: (ctx, child) => Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: pallet.primary.withValues(alpha: 0.14),
              child: Text(
                child.firstName.isNotEmpty
                    ? child.firstName[0].toUpperCase()
                    : 'C',
                style: textTheme.labelMedium?.copyWith(
                  color: pallet.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                child.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: pallet.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
      EduviaDataTableColumn<ParentChildProfile>(
        id: 'email',
        label: 'Email',
        minWidth: 180,
        flex: 2,
        cellBuilder: (ctx, child) => Text(
          child.email?.isNotEmpty == true ? child.email! : '—',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
        ),
      ),
      EduviaDataTableColumn<ParentChildProfile>(
        id: 'grade',
        label: 'Grade level',
        minWidth: 120,
        cellBuilder: (ctx, child) => child.gradeLevel?.isNotEmpty == true
            ? EduviaBadge(
                label: child.gradeLevel!,
                variant: EduviaBadgeVariant.primarySoft,
                compact: true,
              )
            : Text('—', style: textTheme.bodySmall),
      ),
      EduviaDataTableColumn<ParentChildProfile>(
        id: 'actions',
        label: 'Progress',
        minWidth: 110,
        alignment: Alignment.centerRight,
        cellBuilder: (ctx, child) => EduviaButton(
          label: 'Mastery',
          size: EduviaButtonSize.sm,
          variant: EduviaButtonVariant.outline,
          fullWidth: false,
          onPressed: () => _openChildMastery(child),
        ),
      ),
    ];

    return ProfileSubPageScaffold(
      title: 'My children',
      subtitle: 'Linked learner accounts & academic overview',
      embedded: widget.embedded,
      showBackButton: widget.showBackButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Text(
                'Registered learners (${_children.length})',
                style: textTheme.titleSmall,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  viewToggle,
                  const SizedBox(width: 8),
                  EduviaButton(
                    label: 'Add child',
                    size: EduviaButtonSize.sm,
                    fullWidth: false,
                    icon: Icons.person_add_alt_1_outlined,
                    onPressed: _addChild,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Loader(),
            )
          else if (_error != null)
            EduviaErrorState(
              title: 'Could not load children',
              message: _error!,
              onRetry: _load,
            )
          else if (_children.isEmpty)
            const EduviaEmptyState(
              icon: Icons.family_restroom_outlined,
              title: 'No children registered yet',
              description:
                  'Register a child profile so you can enroll them directly into academy tuition plans.',
            )
          else if (_viewMode == EduviaDataViewMode.table)
            EduviaDataTable<ParentChildProfile>(
              columns: columns,
              items: filtered,
              searchQuery: _searchQuery,
              searchPlaceholder: 'Search children by name, email, or grade...',
              onSearchChanged: (value) => setState(() => _searchQuery = value),
              onReload: _load,
              onRowTap: _openChildMastery,
            )
          else
            LayoutBuilder(
              builder: (ctx, constraints) {
                final cols = constraints.maxWidth >= 680 ? 2 : 1;
                const gap = 12.0;
                final cardWidth =
                    (constraints.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final child in filtered)
                      SizedBox(
                        width: cardWidth,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          onTap: () => _openChildMastery(child),
                          child: EduviaCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: pallet.primary
                                          .withValues(alpha: 0.14),
                                      child: Text(
                                        child.firstName.isNotEmpty
                                            ? child.firstName[0].toUpperCase()
                                            : 'C',
                                        style: textTheme.titleSmall?.copyWith(
                                          color: pallet.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        child.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleSmall,
                                      ),
                                    ),
                                    if (child.gradeLevel?.isNotEmpty == true)
                                      EduviaBadge(
                                        label: child.gradeLevel!,
                                        variant: EduviaBadgeVariant.primarySoft,
                                        compact: true,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  child.email?.isNotEmpty == true
                                      ? child.email!
                                      : 'Learner profile active',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: pallet.mutedForeground,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      'View mastery path',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: pallet.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: pallet.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
