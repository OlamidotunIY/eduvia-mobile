import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class ImportBoardContent implements Usecase<Unit, ImportBoardContentParams> {
  const ImportBoardContent(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ImportBoardContentParams params) {
    return _repository.importBoardContent(
      organizationId: params.organizationId,
      targetBoardId: params.targetBoardId,
      sourceBoardId: params.sourceBoardId,
    );
  }
}

class ImportBoardContentParams {
  const ImportBoardContentParams({
    required this.organizationId,
    required this.targetBoardId,
    required this.sourceBoardId,
  });

  final String organizationId;
  final String targetBoardId;
  final String sourceBoardId;
}
