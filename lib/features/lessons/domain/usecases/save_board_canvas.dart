import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class SaveBoardCanvas implements Usecase<Unit, SaveBoardCanvasParams> {
  const SaveBoardCanvas(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SaveBoardCanvasParams params) {
    return _repository.saveCanvasState(
      boardId: params.boardId,
      canvasState: params.canvasState,
    );
  }
}

class SaveBoardCanvasParams {
  const SaveBoardCanvasParams({
    required this.boardId,
    required this.canvasState,
  });

  final String boardId;
  final BoardCanvasState canvasState;
}
