import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class AttachBoardQuestionParams {
  const AttachBoardQuestionParams({
    required this.organizationId,
    required this.boardId,
    required this.questionId,
    required this.maxMarks,
    this.mode = 'classwork',
    this.showOptions = true,
  });

  final String organizationId;
  final String boardId;
  final String questionId;
  final num maxMarks;
  final String mode;
  final bool showOptions;
}

class AttachBoardQuestion implements Usecase<Unit, AttachBoardQuestionParams> {
  const AttachBoardQuestion(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AttachBoardQuestionParams params) =>
      _repository.attachBoardQuestion(
        organizationId: params.organizationId,
        boardId: params.boardId,
        questionId: params.questionId,
        maxMarks: params.maxMarks,
        mode: params.mode,
        showOptions: params.showOptions,
      );
}
