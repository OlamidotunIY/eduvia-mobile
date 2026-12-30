import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Draggable Web-parity Question Bank sheet with two tabs:
/// 1. `Question Bank (count)` — real organization questions with 3 actions:
///    - `Write Question` (writes directly onto board canvas)
///    - `Write Solution` (writes solution directly onto board canvas)
///    - `Assign Classwork` (attaches to classwork/assignment)
/// 2. `Assigned (count)` — questions already assigned on this board.
class QuestionBankSheet extends StatefulWidget {
  const QuestionBankSheet({
    super.key,
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.attachedQuestionIds,
    this.strandNodeIds = const [],
    this.onWriteQuestion,
    this.onWriteSolution,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final Set<String> attachedQuestionIds;
  final List<String> strandNodeIds;
  final ValueChanged<QuestionBankItem>? onWriteQuestion;
  final ValueChanged<QuestionBankItem>? onWriteSolution;

  @override
  State<QuestionBankSheet> createState() => _QuestionBankSheetState();
}

class _QuestionBankSheetState extends State<QuestionBankSheet>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  late final TabController _tabController;
  String _assignMode = 'classwork';
  late bool _scopeToStrands;

  @override
  void initState() {
    super.initState();
    _scopeToStrands = widget.strandNodeIds.isNotEmpty;
    _searchController = TextEditingController();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BoardBloc>().add(
        BoardQuestionBankSearched(
          organizationId: widget.organizationId,
          curriculumNodeIds: _scopeToStrands ? widget.strandNodeIds : null,
        ),
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _triggerSearch() {
    context.read<BoardBloc>().add(
      BoardQuestionBankSearched(
        organizationId: widget.organizationId,
        search: _searchController.text.trim(),
        curriculumNodeIds: _scopeToStrands ? widget.strandNodeIds : null,
      ),
    );
  }

  void _assign(QuestionBankItem item) {
    context.read<BoardBloc>().add(
      BoardQuestionAttached(
        organizationId: widget.organizationId,
        lessonId: widget.lessonId,
        boardId: widget.boardId,
        question: item,
        maxMarks: item.maxMarks,
        mode: _assignMode,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, scrollController) => BlocBuilder<BoardBloc, BoardState>(
        builder: (context, state) {
          final loaded = state is BoardLoaded ? state : null;
          final items = loaded?.questionBankItems ?? const <QuestionBankItem>[];
          final assigned = loaded?.board.questions ?? const [];

          return Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.fileQuestionMark,
                      size: 18,
                      color: pallet.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Question Bank',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(LucideIcons.x, size: 18),
                    ),
                  ],
                ),
              ),

              // 2-Tab Bar: Question Bank (count) | Assigned (count)
              TabBar(
                controller: _tabController,
                labelColor: pallet.primary,
                unselectedLabelColor: pallet.mutedForeground,
                indicatorColor: pallet.primary,
                tabs: [
                  Tab(text: 'Question Bank (${items.length})'),
                  Tab(text: 'Assigned (${assigned.length})'),
                ],
              ),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: Question Bank
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 38,
                                  child: TextField(
                                    controller: _searchController,
                                    textInputAction: TextInputAction.search,
                                    onSubmitted: (_) => _triggerSearch(),
                                    style: textTheme.bodySmall,
                                    decoration: InputDecoration(
                                      hintText: 'Search questions...',
                                      prefixIcon: const Icon(
                                        LucideIcons.search,
                                        size: 15,
                                      ),
                                      isDense: true,
                                      filled: true,
                                      fillColor: pallet.card,
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(AppRadius.md),
                                        borderSide:
                                            BorderSide(color: pallet.border),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SegmentedButton<String>(
                                style: const ButtonStyle(
                                  visualDensity: VisualDensity.compact,
                                ),
                                segments: const [
                                  ButtonSegment(
                                    value: 'classwork',
                                    label: Text('Classwork',
                                        style: TextStyle(fontSize: 11)),
                                  ),
                                  ButtonSegment(
                                    value: 'assignment',
                                    label: Text('Assign',
                                        style: TextStyle(fontSize: 11)),
                                  ),
                                ],
                                selected: {_assignMode},
                                onSelectionChanged: (s) =>
                                    setState(() => _assignMode = s.first),
                              ),
                            ],
                          ),
                        ),
                        if (widget.strandNodeIds.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FilterChip(
                                selected: _scopeToStrands,
                                label: Text(
                                  _scopeToStrands
                                      ? 'Scoped to lesson strands (${widget.strandNodeIds.length})'
                                      : 'All strands (${widget.strandNodeIds.length})',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                onSelected: (val) {
                                  setState(() => _scopeToStrands = val);
                                  _triggerSearch();
                                },
                              ),
                            ),
                          ),
                        Expanded(
                          child: loaded == null
                              ? const SizedBox.shrink()
                              : loaded.isLoadingQuestionBank
                                  ? const Padding(
                                      padding: EdgeInsets.all(16),
                                      child: EduviaSkeletonList(
                                        itemCount: 3,
                                        showStatsRow: false,
                                      ),
                                    )
                                  : items.isEmpty
                                      ? const Center(
                                          child: Padding(
                                            padding: EdgeInsets.all(20),
                                            child: EduviaEmptyState(
                                              compact: true,
                                              icon: LucideIcons.fileQuestionMark,
                                              title: 'No matching questions',
                                              description:
                                                  'Try another search term or add questions in your Question Bank.',
                                            ),
                                          ),
                                        )
                                      : ListView.separated(
                                          controller: scrollController,
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            6,
                                            16,
                                            24,
                                          ),
                                          itemCount: items.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(height: 10),
                                          itemBuilder: (_, index) {
                                            final item = items[index];
                                            return Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: pallet.card,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadius.lg,
                                                ),
                                                border: Border.all(
                                                  color: pallet.border,
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Wrap(
                                                    spacing: 6,
                                                    runSpacing: 6,
                                                    children: [
                                                      EduviaBadge(
                                                        label: item.subject,
                                                        variant:
                                                            EduviaBadgeVariant
                                                                .secondary,
                                                        compact: true,
                                                      ),
                                                      EduviaBadge(
                                                        label: item.type
                                                            .toUpperCase(),
                                                        variant:
                                                            EduviaBadgeVariant
                                                                .outline,
                                                        compact: true,
                                                      ),
                                                      EduviaBadge(
                                                        label:
                                                            '${item.maxMarks} marks',
                                                        variant:
                                                            EduviaBadgeVariant
                                                                .primarySoft,
                                                        compact: true,
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    item.stem,
                                                    maxLines: 3,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: textTheme.bodyMedium
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Wrap(
                                                    spacing: 6,
                                                    runSpacing: 6,
                                                    children: [
                                                      OutlinedButton.icon(
                                                        style: OutlinedButton
                                                            .styleFrom(
                                                          visualDensity:
                                                              VisualDensity
                                                                  .compact,
                                                        ),
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop();
                                                          widget.onWriteQuestion
                                                              ?.call(item);
                                                        },
                                                        icon: const Icon(
                                                          LucideIcons.penTool,
                                                          size: 13,
                                                        ),
                                                        label: const Text(
                                                          'Write Question',
                                                          style: TextStyle(
                                                            fontSize: 11.5,
                                                          ),
                                                        ),
                                                      ),
                                                      OutlinedButton.icon(
                                                        style: OutlinedButton
                                                            .styleFrom(
                                                          visualDensity:
                                                              VisualDensity
                                                                  .compact,
                                                        ),
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop();
                                                          widget.onWriteSolution
                                                              ?.call(item);
                                                        },
                                                        icon: const Icon(
                                                          LucideIcons
                                                              .circleCheck,
                                                          size: 13,
                                                        ),
                                                        label: const Text(
                                                          'Write Solution',
                                                          style: TextStyle(
                                                            fontSize: 11.5,
                                                          ),
                                                        ),
                                                      ),
                                                      FilledButton.icon(
                                                        style: FilledButton
                                                            .styleFrom(
                                                          visualDensity:
                                                              VisualDensity
                                                                  .compact,
                                                        ),
                                                        onPressed: loaded
                                                                .isSubmitting
                                                            ? null
                                                            : () =>
                                                                _assign(item),
                                                        icon: const Icon(
                                                          LucideIcons.plus,
                                                          size: 13,
                                                        ),
                                                        label: Text(
                                                          _assignMode ==
                                                                  'assignment'
                                                              ? 'Assign Homework'
                                                              : 'Assign Classwork',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 11.5,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                        ),
                      ],
                    ),

                    // Tab 2: Assigned questions
                    assigned.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: EduviaEmptyState(
                                compact: true,
                                icon: LucideIcons.clipboardCheck,
                                title: 'No assigned questions yet',
                                description:
                                    'Assign questions from the Question Bank tab for classwork or homework.',
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            itemCount: assigned.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, idx) {
                              final q = assigned[idx];
                              final stem = q.question?.stem ??
                                  loaded
                                      ?.questionDetailsById[q.questionId]?.stem ??
                                  'Question ${idx + 1}';
                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: pallet.card,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.lg),
                                  border: Border.all(color: pallet.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        EduviaBadge(
                                          label: 'Q${idx + 1} · ${q.mode}',
                                          variant:
                                              EduviaBadgeVariant.primarySoft,
                                          compact: true,
                                        ),
                                        const SizedBox(width: 6),
                                        EduviaBadge(
                                          label: '${q.maxMarks} marks',
                                          variant: EduviaBadgeVariant.outline,
                                          compact: true,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      stem,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
