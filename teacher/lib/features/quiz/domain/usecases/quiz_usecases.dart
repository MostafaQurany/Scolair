import 'package:scolair_teacher/core/network/api_result.dart';
import 'package:scolair_teacher/core/network/paginated_list.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/save_quiz_request_model.dart';
import 'package:scolair_teacher/features/quiz/domain/repositories/quiz_repository.dart';

// --- Quiz Use Cases ---

class ListQuizzesUseCase {
  const ListQuizzesUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<PaginatedList<QuizSummaryModel>>> call({
    int start = 0,
    int pageSize = 30,
  }) => _repository.listQuizzes(start: start, pageSize: pageSize);
}

class GetQuizUseCase {
  const GetQuizUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<QuizModel>> call(String quizName) =>
      _repository.getQuiz(quizName);
}

class CreateQuizUseCase {
  const CreateQuizUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<QuizModel>> call(SaveQuizRequestModel request) =>
      _repository.createQuiz(request);
}

class UpdateQuizUseCase {
  const UpdateQuizUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<QuizModel>> call(SaveQuizRequestModel request) =>
      _repository.updateQuiz(request);
}

class DeleteQuizUseCase {
  const DeleteQuizUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<void>> call(String quizName) =>
      _repository.deleteQuiz(quizName);
}

// --- Quiz-Question Link Use Cases ---

class AddQuestionToQuizUseCase {
  const AddQuestionToQuizUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<QuizModel>> call({
    required String quiz,
    required String question,
    required int marks,
  }) => _repository.addQuestionToQuiz(
    quiz: quiz,
    question: question,
    marks: marks,
  );
}

class RemoveQuestionFromQuizUseCase {
  const RemoveQuestionFromQuizUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<QuizModel>> call({
    required String quiz,
    required String question,
  }) => _repository.removeQuestionFromQuiz(quiz: quiz, question: question);
}
