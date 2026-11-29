import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_tabs.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bottom sheet allowing teachers/admins to browse the organization's Question
/// Bank and attach questions onto the active learning board.
class QuestionBankSheet extends StatefulWidget {
  const QuestionBankSheet({
    super.key,
    required this.organizationId,
    required this.lessonId,
    required this.boardId,
    required this.attachedQuestionIds,
  });

  final String organizationId;
  final String lessonId;
  final String boardId;
  final Set<String> attachedQuestionIds;

  @override
  State<QuestionBankSheet> createState() => _QuestionBankSheetState();
}

class _QuestionBankSheetState extends State<QuestionBankSheet> {
  late final TextEditingController _searchController;
  String _attachMode = 'classwork';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BoardBloc>().add(
        BoardQuestionBankSearched(organizationId: widget.organizationId),
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _triggerSearch() {
    context.read<BoardBloc>().add(
      BoardQuestionBankSearched(
        organizationId: widget.organizationId,
        search: _searchController.text.trim(),
      ),
    );
  }

  void _attach(QuestionBankItem item) {
    context.read<BoardBloc>().add(
      BoardQuestionAttached(
        organizationId: widget.organizationId,
        lessonId: widget.lessonId,
        boardId: widget.boardId,
        question: item,
        maxMarks: item.maxMarks,
        mode: _attachMode,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Question Bank', style: textTheme.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      'Select a question to attach to this board.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'Close question bank',
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _triggerSearch(),
                  decoration: const InputDecoration(
                    hintText: 'Search questions by keyword or topic...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              EduviaButton(
                label: 'Search',
                size: EduviaButtonSize.sm,
                fullWidth: false,
                variant: EduviaButtonVariant.secondary,
                onPressed: _triggerSearch,
              ),
            ],
          ),
          const SizedBox(height: 10),
          EduviaChipGroup<String>(
            scrollable: false,
            padding: EdgeInsets.zero,
            selectedValue: _attachMode,
            options: const [
              EduviaChipOption(value: 'classwork', label: 'Classwork'),
              EduviaChipOption(value: 'assignment', label: 'Assignment'),
            ],
            onSelected: (value) => setState(() => _attachMode = value),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: BlocBuilder<BoardBloc, BoardState>(
              builder: (context, state) {
                if (state is! BoardLoaded) return const SizedBox.shrink();
                if (state.isLoadingQuestionBank) {
                  return const SingleChildScrollView(
                    child: EduviaSkeletonList(itemCount: 2, showStatsRow: false),
                  );
                }
                final items = state.questionBankItems;
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: EduviaEmptyState(
                      compact: true,
                      icon: Icons.quiz_outlined,
                      title: 'No matching questions',
                      description:
                          'Try another keyword or publish questions in your organization Question Bank.',
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final item = items[index];
                    final isAttached = widget.attachedQuestionIds.contains(
                      item.id,
                    );

                    return EduviaCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              EduviaBadge(
                                label: item.subject,
                                variant: EduviaBadgeVariant.secondary,
                                compact: true,
                              ),
                              EduviaBadge(
                                label: item.type.toUpperCase(),
                                variant: EduviaBadgeVariant.outline,
                                compact: true,
                              ),
                              EduviaBadge(
                                label: '${item.maxMarks} marks',
                                variant: EduviaBadgeVariant.primarySoft,
                                compact: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.stem,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              color: pallet.foreground,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: EduviaButton(
                              label: isAttached
                                  ? 'Attach again'
                                  : 'Attach to board',
                              icon: Icons.add_rounded,
                              size: EduviaButtonSize.sm,
                              fullWidth: false,
                              variant: isAttached
                                  ? EduviaButtonVariant.outline
                                  : EduviaButtonVariant.primary,
                              onPressed: state.isSubmitting
                                  ? null
                                  : () => _attach(item),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
