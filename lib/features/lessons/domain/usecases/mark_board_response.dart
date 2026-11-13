import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class MarkBoardResponse implements Usecase<Unit, MarkBoardResponseParams> {
  const MarkBoardResponse(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(MarkBoardResponseParams params) {
    return _repository.markResponse(
      boardId: params.boardId,
      boardQuestionId: params.boardQuestionId,
      responseId: params.responseId,
      marksAwarded: params.marksAwarded,
      maxMarks: params.maxMarks,
      feedback: params.feedback,
    );
  }
}

class MarkBoardResponseParams {
  const MarkBoardResponseParams({
    required this.boardId,
    required this.boardQuestionId,
    required this.responseId,
    required this.marksAwarded,
    required this.maxMarks,
    this.feedback,
  });

  final String boardId;
  final String boardQuestionId;
  final String responseId;
  final num marksAwarded;
  final num maxMarks;
  final String? feedback;
}
