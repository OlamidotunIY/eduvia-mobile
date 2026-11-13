import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class CompleteBoardPlan implements Usecase<Unit, CompleteBoardPlanParams> {
  const CompleteBoardPlan(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(CompleteBoardPlanParams params) {
    return _repository.completeBoardPlan(
      organizationId: params.organizationId,
      boardId: params.boardId,
    );
  }
}

class CompleteBoardPlanParams {
  const CompleteBoardPlanParams({
    required this.organizationId,
    required this.boardId,
  });

  final String organizationId;
  final String boardId;
}
