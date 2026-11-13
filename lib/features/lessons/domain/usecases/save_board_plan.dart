import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class SaveBoardPlan implements Usecase<Unit, SaveBoardPlanParams> {
  const SaveBoardPlan(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SaveBoardPlanParams params) {
    return _repository.saveBoardPlan(
      organizationId: params.organizationId,
      boardId: params.boardId,
      learningObjectives: params.learningObjectives,
      topicsCovered: params.topicsCovered,
      teachingNotes: params.teachingNotes,
      homeworkDescription: params.homeworkDescription,
    );
  }
}

class SaveBoardPlanParams {
  const SaveBoardPlanParams({
    required this.organizationId,
    required this.boardId,
    required this.learningObjectives,
    required this.topicsCovered,
    this.teachingNotes,
    this.homeworkDescription,
  });

  final String organizationId;
  final String boardId;
  final List<String> learningObjectives;
  final List<String> topicsCovered;
  final String? teachingNotes;
  final String? homeworkDescription;
}
