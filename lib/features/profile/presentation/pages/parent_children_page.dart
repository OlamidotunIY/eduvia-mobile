import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/billing/presentation/widgets/register_child_sheet.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/router/paths/progress_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Parent hub for linked learner profiles and inline child account registration.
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

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return ProfileSubPageScaffold(
      title: 'My children',
      subtitle: 'Linked learner accounts & academic overview',
      embedded: widget.embedded,
      showBackButton: widget.showBackButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Registered learners (${_children.length})',
                  style: textTheme.titleSmall,
                ),
              ),
              EduviaButton(
                label: 'Add child',
                size: EduviaButtonSize.sm,
                fullWidth: false,
                icon: Icons.person_add_alt_1_outlined,
                onPressed: _addChild,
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
          else
            for (final child in _children) ...[
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push(
                  ProgressPaths.studentDetail(
                    child.id,
                    name: child.fullName,
                  ),
                ),
                child: EduviaCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: pallet.primary.withValues(alpha: 0.14),
                        child: Text(
                          child.firstName.isNotEmpty
                              ? child.firstName[0].toUpperCase()
                              : 'C',
                          style: textTheme.titleMedium?.copyWith(
                            color: pallet.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(child.fullName, style: textTheme.titleSmall),
                            if (child.email != null &&
                                child.email!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(child.email!, style: textTheme.bodySmall),
                            ],
                          ],
                        ),
                      ),
                      if (child.gradeLevel != null &&
                          child.gradeLevel!.isNotEmpty)
                        EduviaBadge(
                          label: child.gradeLevel!,
                          variant: EduviaBadgeVariant.primarySoft,
                          compact: true,
                        ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: pallet.mutedForeground,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
