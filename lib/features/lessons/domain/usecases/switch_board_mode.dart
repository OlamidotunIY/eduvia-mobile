import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class SwitchBoardMode implements Usecase<Unit, SwitchBoardModeParams> {
  const SwitchBoardMode(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SwitchBoardModeParams params) {
    return _repository.switchBoardMode(
      organizationId: params.organizationId,
      boardId: params.boardId,
      mode: params.mode,
      lessonStatus: params.lessonStatus,
    );
  }
}

class SwitchBoardModeParams {
  const SwitchBoardModeParams({
    required this.organizationId,
    required this.boardId,
    required this.mode,
    this.lessonStatus,
  });

  final String organizationId;
  final String boardId;
  final BoardMode mode;
  final String? lessonStatus;
}
