import '../../../../../core/network/api_client.dart';
import '../../models/quiz_models.dart';
import '../../models/quiz_submission_models.dart';

/// Abstracts quiz-related API calls.
abstract class QuizRemoteDataSource {
  // Quizzes
  Future<ListQuizzesResponseData> listQuizzes({
    int start = 0,
    int pageSize = 30,
  });
  Future<GetQuizResponseData> getQuiz(String quizName);
  Future<CreateQuizResponseData> createQuiz(Map<String, dynamic> body);
  Future<UpdateQuizResponseData> updateQuiz(Map<String, dynamic> body);
  Future<DeleteQuizResponseData> deleteQuiz(Map<String, dynamic> body);

  // Quiz-Question link
  Future<AddQuestionToQuizResponseData> addQuestionToQuiz(
    Map<String, dynamic> body,
  );
  Future<RemoveQuestionFromQuizResponseData> removeQuestionFromQuiz(
    Map<String, dynamic> body,
  );

  // Submissions
  Future<GetQuizSubmissionsResponseData> getQuizSubmissions({
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  });

  Future<GetQuizSubmissionsResponseData> getStudentQuizSubmissions({
    String? member,
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  });

  Future<GradeQuizSubmissionResponseData> gradeQuizSubmission(
    Map<String, dynamic> body,
  );
}

class QuizRemoteDataSourceImpl implements QuizRemoteDataSource {
  const QuizRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  // --- Quizzes ---

  @override
  Future<ListQuizzesResponseData> listQuizzes({
    int start = 0,
    int pageSize = 30,
  }) => _apiClient.listQuizzes(start, pageSize);

  @override
  Future<GetQuizResponseData> getQuiz(String quizName) =>
      _apiClient.getQuiz(quizName);

  @override
  Future<CreateQuizResponseData> createQuiz(Map<String, dynamic> body) =>
      _apiClient.createQuiz(body);

  @override
  Future<UpdateQuizResponseData> updateQuiz(Map<String, dynamic> body) =>
      _apiClient.updateQuiz(body);

  @override
  Future<DeleteQuizResponseData> deleteQuiz(Map<String, dynamic> body) =>
      _apiClient.deleteQuiz(body);

  // --- Quiz-Question link ---

  @override
  Future<AddQuestionToQuizResponseData> addQuestionToQuiz(
    Map<String, dynamic> body,
  ) => _apiClient.addQuestionToQuiz(body);

  @override
  Future<RemoveQuestionFromQuizResponseData> removeQuestionFromQuiz(
    Map<String, dynamic> body,
  ) => _apiClient.removeQuestionFromQuiz(body);

  // --- Submissions ---

  @override
  Future<GetQuizSubmissionsResponseData> getQuizSubmissions({
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  }) =>
      _apiClient.getQuizSubmissions(quizName, pendingGrading, start, pageSize);

  @override
  Future<GetQuizSubmissionsResponseData> getStudentQuizSubmissions({
    String? member,
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  }) => _apiClient.getStudentQuizSubmissions(
    member,
    quizName,
    pendingGrading,
    start,
    pageSize,
  );

  @override
  Future<GradeQuizSubmissionResponseData> gradeQuizSubmission(
    Map<String, dynamic> body,
  ) => _apiClient.gradeQuizSubmission(body);
}
