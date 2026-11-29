import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class AddBoardSection implements Usecase<Unit, AddBoardSectionParams> {
  const AddBoardSection(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AddBoardSectionParams params) {
    return _repository.addBoardSection(
      organizationId: params.organizationId,
      boardId: params.boardId,
      type: params.type,
      content: params.content,
      position: params.position,
      isTeacherOnly: params.isTeacherOnly,
    );
  }
}

class AddBoardSectionParams {
  const AddBoardSectionParams({
    required this.organizationId,
    required this.boardId,
    required this.type,
    required this.content,
    this.position,
    this.isTeacherOnly = false,
  });

  final String organizationId;
  final String boardId;
  final String type;
  final String content;
  final int? position;
  final bool isTeacherOnly;
}
