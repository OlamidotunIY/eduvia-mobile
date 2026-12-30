import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class SearchQuestionBankParams {
  const SearchQuestionBankParams({
    required this.organizationId,
    this.search,
    this.curriculumNodeIds,
    this.take = 100,
  });

  final String organizationId;
  final String? search;
  final List<String>? curriculumNodeIds;
  final int take;
}

class SearchQuestionBank
    implements Usecase<List<QuestionBankItem>, SearchQuestionBankParams> {
  const SearchQuestionBank(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, List<QuestionBankItem>>> call(
    SearchQuestionBankParams params,
  ) => _repository.searchQuestionBank(
    organizationId: params.organizationId,
    search: params.search,
    curriculumNodeIds: params.curriculumNodeIds,
    take: params.take,
  );
}
