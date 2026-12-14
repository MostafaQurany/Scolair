import 'package:scolair_teacher/core/network/api_result.dart';
import 'package:scolair_teacher/core/network/paginated_list.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_submission_models.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/grade_submission_request_model.dart';
import 'package:scolair_teacher/features/quiz/domain/repositories/quiz_repository.dart';

class GetQuizSubmissionsUseCase {
  const GetQuizSubmissionsUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<PaginatedList<QuizSubmissionItemModel>>> call({
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  }) => _repository.getQuizSubmissions(
    quizName: quizName,
    pendingGrading: pendingGrading,
    start: start,
    pageSize: pageSize,
  );
}

class GetStudentQuizSubmissionsUseCase {
  const GetStudentQuizSubmissionsUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<PaginatedList<QuizSubmissionItemModel>>> call({
    String? member,
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  }) => _repository.getStudentQuizSubmissions(
    member: member,
    quizName: quizName,
    pendingGrading: pendingGrading,
    start: start,
    pageSize: pageSize,
  );
}

class GradeQuizSubmissionUseCase {
  const GradeQuizSubmissionUseCase(this._repository);
  final QuizRepository _repository;

  Future<ApiResult<GradeQuizSubmissionResponseData>> call(
    GradeSubmissionRequestModel request,
  ) => _repository.gradeQuizSubmission(request);
}
