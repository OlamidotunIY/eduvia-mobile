import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class RemoveBoardQuestionParams {
  const RemoveBoardQuestionParams({
    required this.organizationId,
    required this.boardId,
    required this.boardQuestionId,
  });

  final String organizationId;
  final String boardId;
  final String boardQuestionId;
}

class RemoveBoardQuestion implements Usecase<Unit, RemoveBoardQuestionParams> {
  const RemoveBoardQuestion(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(RemoveBoardQuestionParams params) =>
      _repository.removeBoardQuestion(
        organizationId: params.organizationId,
        boardId: params.boardId,
        boardQuestionId: params.boardQuestionId,
      );
}
