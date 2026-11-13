import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class SetBoardLock implements Usecase<Unit, SetBoardLockParams> {
  const SetBoardLock(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SetBoardLockParams params) {
    return _repository.setBoardLock(
      organizationId: params.organizationId,
      boardId: params.boardId,
      lock: params.lock,
    );
  }
}

class SetBoardLockParams {
  const SetBoardLockParams({
    required this.organizationId,
    required this.boardId,
    required this.lock,
  });

  final String organizationId;
  final String boardId;
  final bool lock;
}
