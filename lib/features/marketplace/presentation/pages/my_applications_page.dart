import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_filter_chip.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/bloc/my_applications_bloc.dart';
import 'package:eduvia_mobile/router/paths/home_paths.dart';
import 'package:eduvia_mobile/router/paths/marketplace_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Teacher applications tracker in Marketplace Mode mirroring `eduvia-web`'s
/// `MyApplicationsPage`.
class MyApplicationsPage extends StatelessWidget {
  const MyApplicationsPage({
    super.key,
    this.bloc,
    this.embedded = false,
  });

  final MyApplicationsBloc? bloc;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final provided = bloc;
    if (provided != null) {
      return BlocProvider.value(
        value: provided,
        child: _MyApplicationsView(embedded: embedded),
      );
    }
    return BlocProvider(
      create: (_) =>
          sl<MyApplicationsBloc>()..add(const MyApplicationsLoadRequested()),
      child: _MyApplicationsView(embedded: embedded),
    );
  }
}

class _MyApplicationsView extends StatelessWidget {
  const _MyApplicationsView({required this.embedded});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final body = BlocBuilder<MyApplicationsBloc, MyApplicationsState>(
      builder: (context, state) {
        return switch (state) {
          MyApplicationsLoading() => const Loader(
            message: 'Loading your applications…',
          ),
          MyApplicationsFailure(:final message) => Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: EduviaErrorState(
                message: message,
                onRetry: () => context.read<MyApplicationsBloc>().add(
                  const MyApplicationsLoadRequested(),
                ),
              ),
            ),
          ),
          MyApplicationsLoaded() => _buildLoaded(context, state),
        };
      },
    );

    if (embedded) {
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: body,
        ),
      );
    }

    return Column(
      children: [
        const EduviaHeader(
          title: 'My Applications',
          subtitle: 'Track applications to tutoring academies on Eduvia',
        ),
        Expanded(child: body),
      ],
    );
  }

  Widget _buildLoaded(BuildContext context, MyApplicationsLoaded state) {
    final density = context.visualDensity;
    return RefreshIndicator(
      onRefresh: () async {
        context.read<MyApplicationsBloc>().add(
          const MyApplicationsLoadRequested(),
        );
      },
      child: ListView(
        padding: embedded
            ? density.pagePadding(embedded: true)
            : const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final bloc = context.read<MyApplicationsBloc>();
              final gap = density.compactMode ? 8.0 : 10.0;
              final tiles = [
                EduviaStatTile(
                  icon: Icons.send_outlined,
                  label: 'Total',
                  value: '${state.totalCount}',
                  highlighted: state.filter == ApplicationStatusFilter.all,
                  onTap: () => bloc.add(
                    const MyApplicationsFilterChanged(
                      ApplicationStatusFilter.all,
                    ),
                  ),
                ),
                EduviaStatTile(
                  icon: Icons.schedule_rounded,
                  label: 'Pending',
                  value: '${state.pendingCount}',
                  highlighted:
                      state.filter == ApplicationStatusFilter.pendingReview,
                  onTap: () => bloc.add(
                    const MyApplicationsFilterChanged(
                      ApplicationStatusFilter.pendingReview,
                    ),
                  ),
                ),
                EduviaStatTile(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Approved',
                  value: '${state.approvedCount}',
                  highlighted: state.filter == ApplicationStatusFilter.approved,
                  onTap: () => bloc.add(
                    const MyApplicationsFilterChanged(
                      ApplicationStatusFilter.approved,
                    ),
                  ),
                ),
                EduviaStatTile(
                  icon: Icons.cancel_outlined,
                  label: 'Declined',
                  value: '${state.rejectedCount}',
                  highlighted: state.filter == ApplicationStatusFilter.rejected,
                  onTap: () => bloc.add(
                    const MyApplicationsFilterChanged(
                      ApplicationStatusFilter.rejected,
                    ),
                  ),
                ),
              ];
              final twoCols = constraints.maxWidth >= 520;
              if (!twoCols) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: tiles[0]),
                        SizedBox(width: gap),
                        Expanded(child: tiles[1]),
                      ],
                    ),
                    SizedBox(height: gap),
                    Row(
                      children: [
                        Expanded(child: tiles[2]),
                        SizedBox(width: gap),
                        Expanded(child: tiles[3]),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  for (var i = 0; i < tiles.length; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    Expanded(child: tiles[i]),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              EduviaFilterChip(
                label: 'All',
                selected: state.filter == ApplicationStatusFilter.all,
                onTap: () => context.read<MyApplicationsBloc>().add(
                  const MyApplicationsFilterChanged(ApplicationStatusFilter.all),
                ),
              ),
              EduviaFilterChip(
                label: 'Pending review',
                selected: state.filter == ApplicationStatusFilter.pendingReview,
                onTap: () => context.read<MyApplicationsBloc>().add(
                  const MyApplicationsFilterChanged(
                    ApplicationStatusFilter.pendingReview,
                  ),
                ),
              ),
              EduviaFilterChip(
                label: 'Approved',
                selected: state.filter == ApplicationStatusFilter.approved,
                onTap: () => context.read<MyApplicationsBloc>().add(
                  const MyApplicationsFilterChanged(
                    ApplicationStatusFilter.approved,
                  ),
                ),
              ),
              EduviaFilterChip(
                label: 'Declined',
                selected: state.filter == ApplicationStatusFilter.rejected,
                onTap: () => context.read<MyApplicationsBloc>().add(
                  const MyApplicationsFilterChanged(
                    ApplicationStatusFilter.rejected,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.filteredItems.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: EduviaEmptyState(
                icon: Icons.assignment_outlined,
                title: 'No applications found',
                description: state.allItems.isEmpty
                    ? 'Apply to academies hiring tutors from the Marketplace tab.'
                    : 'No applications match this status filter.',
                actionLabel: 'Browse academies',
                onAction: () => context.go(HomePaths.home),
              ),
            )
          else
            for (final app in state.filteredItems) ...[
              _ApplicationCard(application: app),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application});

  final TeacherApplicationItem application;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    final (statusLabel, variant) = application.isApproved
        ? ('Approved', EduviaBadgeVariant.primarySoft)
        : application.isRejected
        ? ('Declined', EduviaBadgeVariant.destructive)
        : ('Pending review', EduviaBadgeVariant.outline);

    return EduviaCard(
      onTap: () {
        final key = application.orgSlug.isNotEmpty
            ? application.orgSlug
            : application.orgId;
        context.push(MarketplacePaths.academyDetail(key));
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EduviaAvatar(
                name: application.orgName,
                size: EduviaAvatarSize.md,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.orgName,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (application.orgCountry != null &&
                        application.orgCountry!.isNotEmpty)
                      Text(
                        application.orgCountry!,
                        style: textTheme.bodySmall?.copyWith(
                          color: pallet.mutedForeground,
                        ),
                      ),
                  ],
                ),
              ),
              EduviaBadge(label: statusLabel, variant: variant, compact: true),
            ],
          ),
          if (application.appliedSubjectNames.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final subject in application.appliedSubjectNames)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: pallet.muted,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      subject,
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.foreground,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (application.rejectionReason != null &&
              application.rejectionReason!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Note: ${application.rejectionReason!.trim()}',
              style: textTheme.bodySmall?.copyWith(
                color: pallet.destructiveForeground,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
