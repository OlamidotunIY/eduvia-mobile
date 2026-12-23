import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_stat_tile.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/teacher_portfolio.dart';
import 'package:eduvia_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/teacher_portfolio_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/inline_editable_row.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Teacher public portfolio editor & career track record page backed by
/// `GET /users/me/teacher-profile` and `PATCH /users/me/teacher-profile`.
class EducatorPortfolioPage extends StatelessWidget {
  const EducatorPortfolioPage({
    super.key,
    this.embedded = false,
    this.cubit,
  });

  final bool embedded;
  final TeacherPortfolioCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider.value(
        value: provided,
        child: _EducatorPortfolioContent(embedded: embedded),
      );
    }
    return BlocProvider(
      create: (_) => (sl.isRegistered<TeacherPortfolioCubit>()
              ? sl<TeacherPortfolioCubit>()
              : TeacherPortfolioCubit(sl<ProfileRepository>()))
          ..load(),
      child: _EducatorPortfolioContent(embedded: embedded),
    );
  }
}

class _EducatorPortfolioContent extends StatelessWidget {
  const _EducatorPortfolioContent({required this.embedded});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'Educator portfolio',
      subtitle: 'Headline, subjects, bio & career track record',
      embedded: embedded,
      child: BlocConsumer<TeacherPortfolioCubit, TeacherPortfolioState>(
        listener: (context, state) {
          if (state is TeacherPortfolioLoaded && state.errorMessage != null) {
            showSnackBar(context, state.errorMessage!);
          }
        },
        builder: (context, state) {
          return switch (state) {
            TeacherPortfolioInitial() || TeacherPortfolioLoading() =>
              const Loader(message: 'Loading educator portfolio…'),
            TeacherPortfolioFailure(:final message) => EduviaErrorState(
                message: message,
                onRetry: () =>
                    context.read<TeacherPortfolioCubit>().load(force: true),
              ),
            TeacherPortfolioLoaded(
              :final portfolio,
              :final availableSubjects,
              :final saving,
            ) =>
              _PortfolioBody(
                portfolio: portfolio,
                availableSubjects: availableSubjects,
                saving: saving,
              ),
          };
        },
      ),
    );
  }
}

class _PortfolioBody extends StatelessWidget {
  const _PortfolioBody({
    required this.portfolio,
    required this.availableSubjects,
    required this.saving,
  });

  final TeacherPortfolio portfolio;
  final List<String> availableSubjects;
  final bool saving;

  Future<void> _patchField(
    BuildContext context,
    Map<String, dynamic> patch,
    TeacherPortfolio optimistic,
    String successMessage,
  ) async {
    final ok = await context.read<TeacherPortfolioCubit>().updatePortfolio(
          patch,
          optimistic: optimistic,
        );
    if (ok && context.mounted) {
      showSnackBar(context, successMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final density = context.visualDensity;
    final stats = portfolio.careerStats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EduviaSectionHeader(
          title: 'Public identity & biography',
          subtitle: 'Shown to academies and parents reviewing your profile',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            InlineEditableRow(
              icon: Icons.badge_outlined,
              label: 'Teaching headline',
              value: portfolio.headline ?? '',
              placeholder: 'Add a short teaching headline',
              hintText: 'e.g. Cambridge Mathematics & Physics Specialist',
              saving: saving,
              onSave: (next) => _patchField(
                context,
                {'headline': next},
                portfolio.copyWith(headline: next),
                'Teaching headline updated.',
              ),
            ),
            InlineEditableRow(
              icon: Icons.school_outlined,
              label: 'Highest qualification',
              value: portfolio.qualification ?? '',
              placeholder: 'Add degree or teaching credential',
              hintText: 'e.g. B.Sc. Mathematics, TRCN Certified',
              saving: saving,
              onSave: (next) => _patchField(
                context,
                {'qualification': next},
                portfolio.copyWith(qualification: next),
                'Qualification updated.',
              ),
            ),
            InlineEditableRow(
              icon: Icons.work_history_outlined,
              label: 'Years of experience',
              value: portfolio.yearOfExperience?.toString() ?? '',
              placeholder: 'Not specified',
              hintText: 'Enter total years (e.g. 5)',
              keyboardType: TextInputType.number,
              saving: saving,
              validator: (val) {
                final trimmed = (val ?? '').trim();
                if (trimmed.isEmpty) return null;
                final parsed = int.tryParse(trimmed);
                if (parsed == null || parsed < 0 || parsed > 80) {
                  return 'Enter a valid number of years (0–80)';
                }
                return null;
              },
              onSave: (next) {
                final parsed = next.trim().isEmpty ? null : int.tryParse(next);
                return _patchField(
                  context,
                  {'yearOfExperience': parsed ?? 0},
                  portfolio.copyWith(
                    yearOfExperience: parsed,
                    clearYears: parsed == null,
                  ),
                  'Experience updated.',
                );
              },
            ),
            InlineEditableRow(
              icon: Icons.subject_rounded,
              label: 'Biography',
              value: portfolio.bio ?? '',
              placeholder: 'Share your teaching philosophy & focus areas',
              hintText: 'Describe how you teach and support learners',
              maxLines: 5,
              minLines: 3,
              saving: saving,
              onSave: (next) => _patchField(
                context,
                {'bio': next},
                portfolio.copyWith(bio: next),
                'Biography updated.',
              ),
            ),
          ],
        ),
        SizedBox(height: density.sectionGap),
        const EduviaSectionHeader(
          title: 'Teaching subjects',
          subtitle: 'Subjects matched across marketplace tutoring roles',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        _SubjectsEditorCard(
          selectedSubjects: portfolio.subjects,
          availableSubjects: availableSubjects,
          saving: saving,
          onSave: (nextSubjects) => _patchField(
            context,
            {'subjects': nextSubjects},
            portfolio.copyWith(subjects: nextSubjects),
            'Teaching subjects saved.',
          ),
        ),
        SizedBox(height: density.sectionGap),
        const EduviaSectionHeader(
          title: 'Credentials & accomplishments',
          subtitle: 'Certifications, teaching awards, and milestones',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        _AccomplishmentsCard(
          accomplishments: portfolio.accomplishments,
          saving: saving,
          onSave: (nextList) => _patchField(
            context,
            {
              'accomplishments':
                  nextList.map((e) => e.toJson()).toList(growable: false),
            },
            portfolio.copyWith(accomplishments: nextList),
            'Accomplishments updated.',
          ),
        ),
        SizedBox(height: density.sectionGap),
        const EduviaSectionHeader(
          title: 'Verified career track record',
          subtitle: 'Read-only metrics aggregated from live Eduvia lessons',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        _CareerStatsGrid(stats: stats),
        SizedBox(height: density.sectionGap),
        const EduviaSectionHeader(
          title: 'Academy affiliations',
          subtitle: 'Academies linked to your teaching portfolio',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        if (portfolio.affiliations.isEmpty)
          EduviaGroupedCard(
            borderless: true,
            children: const [
              ProfileActionRow(
                icon: Icons.apartment_outlined,
                title: 'No academy affiliations',
                subtitle: 'Apply to academies from Marketplace to join a team',
              ),
            ],
          )
        else
          EduviaGroupedCard(
            borderless: true,
            children: [
              for (final org in portfolio.affiliations)
                ProfileActionRow(
                  icon: Icons.apartment_rounded,
                  title: org.name,
                  subtitle: [
                    org.role,
                    if (org.country != null && org.country!.isNotEmpty)
                      org.country!,
                  ].join(' · '),
                ),
            ],
          ),
      ],
    );
  }
}

class _SubjectsEditorCard extends StatefulWidget {
  const _SubjectsEditorCard({
    required this.selectedSubjects,
    required this.availableSubjects,
    required this.saving,
    required this.onSave,
  });

  final List<String> selectedSubjects;
  final List<String> availableSubjects;
  final bool saving;
  final Future<void> Function(List<String> nextSubjects) onSave;

  @override
  State<_SubjectsEditorCard> createState() => _SubjectsEditorCardState();
}

class _SubjectsEditorCardState extends State<_SubjectsEditorCard> {
  bool _editing = false;
  late Set<String> _draft;
  final _customController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _draft = widget.selectedSubjects.toSet();
  }

  @override
  void didUpdateWidget(covariant _SubjectsEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing) {
      _draft = widget.selectedSubjects.toSet();
    }
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _addCustomSubject() {
    final text = _customController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _draft.add(text);
      _customController.clear();
    });
  }

  Future<void> _submit() async {
    final next = _draft.toList(growable: false)..sort();
    await widget.onSave(next);
    if (mounted) {
      setState(() => _editing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    final pool = <String>{
      ...widget.availableSubjects,
      ..._draft,
    }.toList(growable: false)
      ..sort();

    return EduviaGroupedCard(
      borderless: true,
      children: [
        Padding(
          padding: density.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Subjects (${widget.selectedSubjects.length})',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (!_editing)
                    IconButton(
                      tooltip: 'Edit subjects',
                      onPressed: widget.saving
                          ? null
                          : () {
                              setState(() {
                                _draft = widget.selectedSubjects.toSet();
                                _editing = true;
                              });
                            },
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: pallet.mutedForeground,
                      ),
                    ),
                ],
              ),
              SizedBox(height: density.itemGap),
              if (!_editing)
                widget.selectedSubjects.isEmpty
                    ? Text(
                        'No subjects selected yet.',
                        style: textTheme.bodySmall?.copyWith(
                          color: pallet.mutedForeground,
                        ),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final subject in widget.selectedSubjects)
                            EduviaBadge(
                              label: subject,
                              variant: EduviaBadgeVariant.primarySoft,
                              compact: true,
                            ),
                        ],
                      )
              else ...[
                if (pool.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final subject in pool)
                        FilterChip(
                          label: Text(subject),
                          selected: _draft.contains(subject),
                          onSelected: widget.saving
                              ? null
                              : (selected) {
                                  setState(() {
                                    if (selected) {
                                      _draft.add(subject);
                                    } else {
                                      _draft.remove(subject);
                                    }
                                  });
                                },
                        ),
                    ],
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customController,
                        decoration: const InputDecoration(
                          hintText: 'Add a custom subject',
                          isDense: true,
                        ).applyDefaults(context.inputStyles.outlined),
                        onSubmitted: (_) => _addCustomSubject(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _addCustomSubject,
                      child: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: widget.saving
                          ? null
                          : () => setState(() {
                                _draft = widget.selectedSubjects.toSet();
                                _editing = false;
                              }),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 6),
                    FilledButton.icon(
                      onPressed: widget.saving ? null : _submit,
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Save'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AccomplishmentsCard extends StatefulWidget {
  const _AccomplishmentsCard({
    required this.accomplishments,
    required this.saving,
    required this.onSave,
  });

  final List<TeacherAccomplishment> accomplishments;
  final bool saving;
  final Future<void> Function(List<TeacherAccomplishment> next) onSave;

  @override
  State<_AccomplishmentsCard> createState() => _AccomplishmentsCardState();
}

class _AccomplishmentsCardState extends State<_AccomplishmentsCard> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _issuerController = TextEditingController();
  final _yearController = TextEditingController();
  bool _adding = false;

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _submitNew() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final nextItem = TeacherAccomplishment(
      title: _titleController.text.trim(),
      issuer: _issuerController.text.trim().isEmpty
          ? null
          : _issuerController.text.trim(),
      year: _yearController.text.trim().isEmpty
          ? null
          : _yearController.text.trim(),
    );
    final nextList = [...widget.accomplishments, nextItem];
    await widget.onSave(nextList);
    if (mounted) {
      _titleController.clear();
      _issuerController.clear();
      _yearController.clear();
      setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return EduviaGroupedCard(
      borderless: true,
      children: [
        if (widget.accomplishments.isEmpty && !_adding)
          Padding(
            padding: density.actionRowPadding,
            child: Row(
              children: [
                Container(
                  width: density.rowIconSize,
                  height: density.rowIconSize,
                  decoration: BoxDecoration(
                    color: pallet.muted,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Icon(
                    Icons.workspace_premium_outlined,
                    size: 18,
                    color: pallet.foreground,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No credentials or accomplishments added yet',
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < widget.accomplishments.length; i++)
            _buildRow(context, i, widget.accomplishments[i]),
        if (_adding)
          Padding(
            padding: density.cardPadding,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _titleController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. Cambridge IGCSE Examiner Certificate',
                      isDense: true,
                    ).applyDefaults(context.inputStyles.outlined),
                    validator: (val) => (val ?? '').trim().isEmpty
                        ? 'Enter a credential title'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _issuerController,
                          decoration: const InputDecoration(
                            labelText: 'Issuer (optional)',
                            isDense: true,
                          ).applyDefaults(context.inputStyles.outlined),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _yearController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Year',
                            isDense: true,
                          ).applyDefaults(context.inputStyles.outlined),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: widget.saving
                            ? null
                            : () => setState(() => _adding = false),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 6),
                      FilledButton.icon(
                        onPressed: widget.saving ? null : _submitNew,
                        icon: const Icon(Icons.check_rounded, size: 16),
                        label: const Text('Save'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          InkWell(
            onTap:
                widget.saving ? null : () => setState(() => _adding = true),
            child: Padding(
              padding: density.actionRowPadding,
              child: Row(
                children: [
                  Icon(
                    Icons.add_circle_outline_rounded,
                    size: 18,
                    color: pallet.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Add credential or accomplishment',
                    style: textTheme.labelLarge?.copyWith(
                      color: pallet.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRow(
    BuildContext context,
    int index,
    TeacherAccomplishment item,
  ) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;
    final meta = [
      if (item.issuer != null && item.issuer!.isNotEmpty) item.issuer!,
      if (item.year != null && item.year!.isNotEmpty) item.year!,
    ].join(' · ');

    return Padding(
      padding: density.actionRowPadding,
      child: Row(
        children: [
          Container(
            width: density.rowIconSize,
            height: density.rowIconSize,
            decoration: BoxDecoration(
              color: pallet.accent,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(
              Icons.workspace_premium_outlined,
              size: 18,
              color: pallet.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: widget.saving
                ? null
                : () {
                    final next = List<TeacherAccomplishment>.from(
                      widget.accomplishments,
                    )..removeAt(index);
                    widget.onSave(next);
                  },
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: pallet.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _CareerStatsGrid extends StatelessWidget {
  const _CareerStatsGrid({required this.stats});

  final TeacherCareerStats stats;

  @override
  Widget build(BuildContext context) {
    final gap = context.visualDensity.compactMode ? 8.0 : 10.0;
    final tiles = [
      EduviaStatTile(
        icon: Icons.play_lesson_outlined,
        label: 'Lessons completed',
        value: '${stats.completedLessonsCount}',
        highlighted: stats.completedLessonsCount > 0,
      ),
      EduviaStatTile(
        icon: Icons.schedule_rounded,
        label: 'Teaching hours',
        value: '${stats.teachingHours}',
      ),
      EduviaStatTile(
        icon: Icons.groups_outlined,
        label: 'Students taught',
        value: '${stats.studentsTaughtCount}',
      ),
      EduviaStatTile(
        icon: Icons.description_outlined,
        label: 'Progress reports',
        value: '${stats.reportsSubmittedCount}',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        if (wide) {
          return Row(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(child: tiles[i]),
              ],
            ],
          );
        }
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
      },
    );
  }
}
