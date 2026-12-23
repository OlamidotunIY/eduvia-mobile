import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/data/countries.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/bloc/academy_detail_bloc.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/pages/academy_enroll_sheet.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:eduvia_mobile/router/paths/auth_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Public academy marketplace detail page mirroring `eduvia-web`'s
/// `AcademyDetailPage`.
class AcademyDetailPage extends StatelessWidget {
  const AcademyDetailPage({super.key, required this.slugOrId, this.bloc});

  final String slugOrId;
  final AcademyDetailBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final provided = bloc;
    if (provided != null) {
      return BlocProvider.value(
        value: provided,
        child: _AcademyDetailView(slugOrId: slugOrId),
      );
    }
    return BlocProvider(
      create: (_) =>
          sl<AcademyDetailBloc>()..add(AcademyDetailLoadRequested(slugOrId)),
      child: _AcademyDetailView(slugOrId: slugOrId),
    );
  }
}

class _AcademyDetailView extends StatelessWidget {
  const _AcademyDetailView({required this.slugOrId});

  final String slugOrId;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    return Scaffold(
      body: BlocConsumer<AcademyDetailBloc, AcademyDetailState>(
        listener: (context, state) {
          if (state is AcademyDetailLoaded) {
            if (state.applicationSubmitted) {
              showSnackBar(
                context,
                'Application sent to ${state.detail.name}.',
              );
            } else if (state.applicationError != null) {
              showSnackBar(context, state.applicationError!);
            }
          }
        },
        builder: (context, state) {
          final title = state is AcademyDetailLoaded
              ? state.detail.name
              : 'Academy Profile';

          return Column(
            children: [
              EduviaHeader(
                title: title,
                showBackButton: true,
              ),
              Expanded(
                child: switch (state) {
                  AcademyDetailLoading() => const Loader(
                    message: 'Loading academy details…',
                  ),
                  AcademyDetailFailure(:final message) => Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: EduviaErrorState(
                        message: message,
                        onRetry: () => context.read<AcademyDetailBloc>().add(
                          AcademyDetailLoadRequested(slugOrId),
                        ),
                      ),
                    ),
                  ),
                  AcademyDetailLoaded() => _buildLoaded(
                    context,
                    state,
                    isTeacher: user?.isTeacher ?? false,
                    canEnrollChildren: user == null || user.isParent,
                    isAuthenticated: user != null,
                  ),
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    AcademyDetailLoaded state, {
    required bool isTeacher,
    required bool canEnrollChildren,
    required bool isAuthenticated,
  }) {
    final detail = state.detail;
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final country = detail.country.isNotEmpty
        ? findCountryByCode(detail.country)
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: detail.coverImageUrl != null &&
                          detail.coverImageUrl!.isNotEmpty
                      ? Image.network(
                          detail.coverImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _DetailCoverFallback(pallet: pallet),
                        )
                      : _DetailCoverFallback(pallet: pallet),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  EduviaAvatar(
                    name: detail.name,
                    size: EduviaAvatarSize.lg,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(detail.name, style: textTheme.headlineMedium),
                        if (country != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${country.flagEmoji} ${country.name}',
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (detail.acceptingTeachers)
                    const EduviaBadge(
                      label: 'Hiring tutors',
                      variant: EduviaBadgeVariant.primarySoft,
                      compact: true,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stats = [
                    EduviaStatTile(
                      icon: Icons.people_outline_rounded,
                      label: 'Tutors',
                      value: '${detail.teacherCount}',
                    ),
                    EduviaStatTile(
                      icon: Icons.school_outlined,
                      label: 'Students',
                      value: '${detail.studentCount}',
                    ),
                    EduviaStatTile(
                      icon: Icons.class_outlined,
                      label: 'Classrooms',
                      value: '${detail.activeClassroomCount}',
                    ),
                  ];

                  if (constraints.maxWidth >= 560) {
                    return Row(
                      children: [
                        for (var i = 0; i < stats.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(child: stats[i]),
                        ],
                      ],
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < stats.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        stats[i],
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              const EduviaSectionHeader(title: 'About this academy'),
              const SizedBox(height: 8),
              Text(detail.plainDescription, style: textTheme.bodyLarge),
              if (detail.subjects.isNotEmpty) ...[
                const SizedBox(height: 22),
                const EduviaSectionHeader(title: 'Subjects offered'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final subject in detail.subjects)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: pallet.card,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: pallet.border),
                        ),
                        child: Text(
                          subject.name,
                          style: textTheme.labelLarge,
                        ),
                      ),
                  ],
                ),
              ],
              if (isTeacher && detail.acceptingTeachers) ...[
                const SizedBox(height: 24),
                EduviaCard(
                  highlighted: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Open teaching positions',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${detail.name} is accepting applications from verified educators.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      EduviaButton(
                        label: state.applicationSubmitted
                            ? 'Application submitted'
                            : 'Apply to teach',
                        icon: Icons.send_outlined,
                        isLoading: state.isSubmittingApplication,
                        onPressed:
                            state.isSubmittingApplication ||
                                state.applicationSubmitted
                            ? null
                            : () => _openApplySheet(
                                context,
                                detail,
                                context.read<AcademyDetailBloc>(),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
              if (canEnrollChildren && detail.plans.isNotEmpty) ...[
                const SizedBox(height: 24),
                EduviaCard(
                  highlighted: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Enroll children',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Select one or more children, pick a tailored tuition plan per child, and pay securely.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      EduviaButton(
                        label: isAuthenticated
                            ? 'Choose plans & enroll'
                            : 'Sign in to enroll',
                        icon: Icons.school_outlined,
                        onPressed: isAuthenticated
                            ? () => _openEnrollSheet(context, detail)
                            : () => context.push(AuthPaths.login),
                      ),
                    ],
                  ),
                ),
              ],
              if (detail.plans.isNotEmpty) ...[
                const SizedBox(height: 24),
                const EduviaSectionHeader(title: 'Tuition plans'),
                const SizedBox(height: 10),
                for (final plan in detail.plans) ...[
                  EduviaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                plan.name,
                                style: textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '${formatMinorCurrency(plan.priceAmount, plan.currency)} / ${formatBillingInterval(plan.billingInterval)}',
                              style: textTheme.labelLarge?.copyWith(
                                color: pallet.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${plan.subjectName} · ${plan.lessonsPerWeek} lessons/week',
                          style: textTheme.bodySmall?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
              if (detail.faqs.isNotEmpty) ...[
                const SizedBox(height: 20),
                const EduviaSectionHeader(title: 'Frequently asked questions'),
                const SizedBox(height: 8),
                for (final faq in detail.faqs)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 0,
                    color: pallet.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      side: BorderSide(color: pallet.border),
                    ),
                    child: ExpansionTile(
                      title: Text(faq.question, style: textTheme.labelLarge),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(faq.answer, style: textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEnrollSheet(
    BuildContext context,
    MarketplaceOrganizationDetail detail,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AcademyEnrollSheet(detail: detail),
    );
  }

  Future<void> _openApplySheet(
    BuildContext context,
    MarketplaceOrganizationDetail detail,
    AcademyDetailBloc bloc,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ApplyTeacherSheet(detail: detail, bloc: bloc),
    );
  }
}

class _DetailCoverFallback extends StatelessWidget {
  const _DetailCoverFallback({required this.pallet});

  final AppPallet pallet;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            pallet.primary.withValues(alpha: 0.18),
            pallet.accent,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.apartment_rounded,
          size: 48,
          color: pallet.primary.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _ApplyTeacherSheet extends StatefulWidget {
  const _ApplyTeacherSheet({required this.detail, required this.bloc});

  final MarketplaceOrganizationDetail detail;
  final AcademyDetailBloc bloc;

  @override
  State<_ApplyTeacherSheet> createState() => _ApplyTeacherSheetState();
}

class _ApplyTeacherSheetState extends State<_ApplyTeacherSheet> {
  final Set<String> _selectedSubjects = {};
  final TextEditingController _qualificationsController = TextEditingController();
  final TextEditingController _coverLetterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.detail.subjects.isNotEmpty) {
      _selectedSubjects.add(widget.detail.subjects.first.name);
    }
  }

  @override
  void dispose() {
    _qualificationsController.dispose();
    _coverLetterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final pallet = context.pallet;
    final options = widget.detail.subjects.isNotEmpty
        ? widget.detail.subjects.map((s) => s.name).toList()
        : widget.detail.acceptingTeachersFor;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Apply to ${widget.detail.name}',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Select the subjects you want to teach and share your experience.',
              style: textTheme.bodyMedium,
            ),
            if (options.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Subjects', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final subject in options)
                    FilterChip(
                      label: Text(subject),
                      selected: _selectedSubjects.contains(subject),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedSubjects.add(subject);
                          } else {
                            _selectedSubjects.remove(subject);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text('Qualifications', style: textTheme.labelLarge),
            const SizedBox(height: 6),
            TextField(
              controller: _qualificationsController,
              style: textTheme.bodyMedium?.copyWith(color: pallet.foreground),
              decoration: const InputDecoration(
                hintText: 'B.Sc. Mathematics, 4 years IGCSE tutoring…',
              ).applyDefaults(context.inputStyles.outlined),
            ),
            const SizedBox(height: 14),
            Text('Cover note (optional)', style: textTheme.labelLarge),
            const SizedBox(height: 6),
            TextField(
              controller: _coverLetterController,
              maxLines: 3,
              style: textTheme.bodyMedium?.copyWith(color: pallet.foreground),
              decoration: const InputDecoration(
                hintText: 'Tell the academy about your teaching style…',
              ).applyDefaults(context.inputStyles.outlined),
            ),
            const SizedBox(height: 20),
            EduviaButton(
              label: 'Submit application',
              onPressed: _selectedSubjects.isEmpty && options.isNotEmpty
                  ? null
                  : () {
                      final subjects = _selectedSubjects.isNotEmpty
                          ? _selectedSubjects.toList()
                          : ['General'];
                      widget.bloc.add(
                        AcademyApplicationSubmitted(
                          organizationId: widget.detail.id,
                          appliedSubjects: subjects,
                          qualifications: _qualificationsController.text,
                          coverLetter: _coverLetterController.text,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    );
  }
}
