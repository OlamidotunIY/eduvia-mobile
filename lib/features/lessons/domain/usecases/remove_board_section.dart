import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class RemoveBoardSection implements Usecase<Unit, RemoveBoardSectionParams> {
  const RemoveBoardSection(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(RemoveBoardSectionParams params) {
    return _repository.removeBoardSection(
      organizationId: params.organizationId,
      boardId: params.boardId,
      sectionId: params.sectionId,
    );
  }
}

class RemoveBoardSectionParams {
  const RemoveBoardSectionParams({
    required this.organizationId,
    required this.boardId,
    required this.sectionId,
  });

  final String organizationId;
  final String boardId;
  final String sectionId;
}
