import 'package:eduvia_mobile/core/error/failures.dart';
import 'package:eduvia_mobile/core/usecase/usecase.dart';
import 'package:eduvia_mobile/features/lessons/domain/repository/lessons_repository.dart';
import 'package:fpdart/fpdart.dart';

class SubmitBoardResponse implements Usecase<Unit, SubmitBoardResponseParams> {
  const SubmitBoardResponse(this._repository);

  final LessonsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SubmitBoardResponseParams params) {
    return _repository.submitResponse(
      boardId: params.boardId,
      boardQuestionId: params.boardQuestionId,
      responseType: params.responseType,
      textContent: params.textContent,
      selectedOption: params.selectedOption,
      imageUrl: params.imageUrl,
    );
  }
}

class SubmitBoardResponseParams {
  const SubmitBoardResponseParams({
    required this.boardId,
    required this.boardQuestionId,
    required this.responseType,
    this.textContent,
    this.selectedOption,
    this.imageUrl,
  });

  final String boardId;
  final String boardQuestionId;
  final String responseType;
  final String? textContent;
  final String? selectedOption;
  final String? imageUrl;
}
