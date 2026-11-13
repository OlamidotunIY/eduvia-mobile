import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetBoardByLesson implements Usecase<LessonBoard, GetBoardByLessonParams> {
  const GetBoardByLesson(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, LessonBoard>> call(GetBoardByLessonParams params) {
    return _repository.getBoardByLesson(lessonId: params.lessonId);
  }
}

class GetBoardByLessonParams {
  const GetBoardByLessonParams({required this.lessonId});

  final String lessonId;
}
