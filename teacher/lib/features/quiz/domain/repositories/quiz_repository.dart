import 'package:scolair_teacher/core/network/api_result.dart';
import 'package:scolair_teacher/core/network/paginated_list.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_submission_models.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/grade_submission_request_model.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/save_quiz_request_model.dart';

/// Quiz feature repository contract.
abstract class QuizRepository {
  // Quizzes
  Future<ApiResult<PaginatedList<QuizSummaryModel>>> listQuizzes({
    int start = 0,
    int pageSize = 30,
  });
  Future<ApiResult<QuizModel>> getQuiz(String quizName);
  Future<ApiResult<QuizModel>> createQuiz(SaveQuizRequestModel request);
  Future<ApiResult<QuizModel>> updateQuiz(SaveQuizRequestModel request);
  Future<ApiResult<void>> deleteQuiz(String quizName);

  // Quiz-Question link
  Future<ApiResult<QuizModel>> addQuestionToQuiz({
    required String quiz,
    required String question,
    required int marks,
  });
  Future<ApiResult<QuizModel>> removeQuestionFromQuiz({
    required String quiz,
    required String question,
  });

  // Submissions
  Future<ApiResult<PaginatedList<QuizSubmissionItemModel>>> getQuizSubmissions({
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  });

  Future<ApiResult<PaginatedList<QuizSubmissionItemModel>>>
  getStudentQuizSubmissions({
    String? member,
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  });

  Future<ApiResult<GradeQuizSubmissionResponseData>> gradeQuizSubmission(
    GradeSubmissionRequestModel request,
  );
}
