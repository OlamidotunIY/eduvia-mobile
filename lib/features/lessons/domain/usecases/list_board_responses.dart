import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class ListBoardResponses
    implements Usecase<List<StudentBoardResponse>, ListBoardResponsesParams> {
  const ListBoardResponses(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, List<StudentBoardResponse>>> call(
    ListBoardResponsesParams params,
  ) {
    return _repository.listResponses(
      boardId: params.boardId,
      boardQuestionId: params.boardQuestionId,
    );
  }
}

class ListBoardResponsesParams {
  const ListBoardResponsesParams({
    required this.boardId,
    required this.boardQuestionId,
  });

  final String boardId;
  final String boardQuestionId;
}
