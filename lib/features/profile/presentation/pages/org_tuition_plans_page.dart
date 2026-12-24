import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Standalone Organization Tuition Plans page.
class OrgTuitionPlansPage extends StatefulWidget {
  const OrgTuitionPlansPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<OrgTuitionPlansPage> createState() => _OrgTuitionPlansPageState();
}

class _OrgTuitionPlansPageState extends State<OrgTuitionPlansPage> {
  final _billingRemote = sl<BillingRemoteDataSource>();
  String? _loadedOrgId;
  bool _loading = false;
  String? _error;
  List<TuitionPlanOption> _plans = const [];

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
      final plans = await _billingRemote.listOrgTuitionPlans(orgId);
      if (!mounted) return;
      setState(() {
        _plans = plans;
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

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    final isReadOnly =
        context.watchIsReadOnly(AppFeature.orgBillingTuitionPlans);
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return ProfileSubPageScaffold(
      title: 'Tuition plans',
      subtitle: 'Published parent enrollment tiers & billing intervals',
      embedded: widget.embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: Icons.sell_outlined,
              title: 'No organization selected',
              description:
                  'Select an active organization to view tuition plans.',
            )
          : _loading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Loader(),
                )
              : _error != null
                  ? EduviaErrorState(
                      title: 'Could not load tuition plans',
                      message: _error!,
                      onRetry: () => _load(orgId),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isReadOnly) ...[
                          const ReadOnlyPermissionBanner(
                            featureLabel: 'Tuition plans',
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_plans.isEmpty)
                          const EduviaEmptyState(
                            icon: Icons.sell_outlined,
                            title: 'No tuition plans published',
                            description:
                                'Published enrollment plans for this organization will appear here.',
                          )
                        else
                          for (final plan in _plans) ...[
                            EduviaCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          plan.name,
                                          style: textTheme.titleSmall,
                                        ),
                                      ),
                                      Text(
                                        formatMinorCurrency(
                                          plan.priceAmount,
                                          plan.currency,
                                        ),
                                        style: textTheme.titleSmall?.copyWith(
                                          color: pallet.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (plan.description != null &&
                                      plan.description!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      plan.description!,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      EduviaBadge(
                                        label: '${plan.lessonsPerWeek}/wk',
                                        variant: EduviaBadgeVariant.secondary,
                                        compact: true,
                                      ),
                                      EduviaBadge(
                                        label: plan.billingInterval,
                                        variant: EduviaBadgeVariant.outline,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                      ],
                    ),
    );
  }
}
