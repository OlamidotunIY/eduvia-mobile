import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetMyBoardResponse
    implements Usecase<StudentBoardResponse?, GetMyBoardResponseParams> {
  const GetMyBoardResponse(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, StudentBoardResponse?>> call(
    GetMyBoardResponseParams params,
  ) {
    return _repository.getMyResponse(
      boardId: params.boardId,
      boardQuestionId: params.boardQuestionId,
    );
  }
}

class GetMyBoardResponseParams {
  const GetMyBoardResponseParams({
    required this.boardId,
    required this.boardQuestionId,
  });

  final String boardId;
  final String boardQuestionId;
}
