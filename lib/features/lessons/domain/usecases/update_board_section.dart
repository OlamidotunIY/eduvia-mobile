import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class UpdateBoardSection implements Usecase<Unit, UpdateBoardSectionParams> {
  const UpdateBoardSection(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateBoardSectionParams params) {
    return _repository.updateBoardSection(
      organizationId: params.organizationId,
      boardId: params.boardId,
      sectionId: params.sectionId,
      content: params.content,
    );
  }
}

class UpdateBoardSectionParams {
  const UpdateBoardSectionParams({
    required this.organizationId,
    required this.boardId,
    required this.sectionId,
    required this.content,
  });

  final String organizationId;
  final String boardId;
  final String sectionId;
  final String content;
}
