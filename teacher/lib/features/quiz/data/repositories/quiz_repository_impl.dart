import 'package:scolair_teacher/core/errors/error_handler.dart';
import 'package:scolair_teacher/core/network/api_result.dart';
import 'package:scolair_teacher/core/network/paginated_list.dart';
import 'package:scolair_teacher/features/quiz/data/datasources/remote/quiz_remote_datasource.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_submission_models.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/grade_submission_request_model.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/save_quiz_request_model.dart';
import 'package:scolair_teacher/features/quiz/domain/repositories/quiz_repository.dart';

class QuizRepositoryImpl implements QuizRepository {
  const QuizRepositoryImpl(this._remoteDataSource);

  final QuizRemoteDataSource _remoteDataSource;

  Future<ApiResult<T>> _getResult<T>(Future<T> Function() call) async {
    try {
      final result = await call();
      return ApiSuccess(result);
    } on Object catch (e) {
      return ApiFailure(ErrorHandler.handle(e));
    }
  }

  // --- Quizzes ---

  @override
  Future<ApiResult<PaginatedList<QuizSummaryModel>>> listQuizzes({
    int start = 0,
    int pageSize = 30,
  }) => _getResult(
    () async => (await _remoteDataSource.listQuizzes(
      start: start,
      pageSize: pageSize,
    )).data,
  );

  @override
  Future<ApiResult<QuizModel>> getQuiz(String quizName) =>
      _getResult(() async => (await _remoteDataSource.getQuiz(quizName)).data);

  @override
  Future<ApiResult<QuizModel>> createQuiz(SaveQuizRequestModel request) =>
      _getResult(
        () async => (await _remoteDataSource.createQuiz(request.toJson())).data,
      );

  @override
  Future<ApiResult<QuizModel>> updateQuiz(SaveQuizRequestModel request) =>
      _getResult(
        () async => (await _remoteDataSource.updateQuiz(request.toJson())).data,
      );

  @override
  Future<ApiResult<void>> deleteQuiz(String quizName) =>
      _getResult(() => _remoteDataSource.deleteQuiz({'quiz': quizName}));

  // --- Quiz-Question link ---

  @override
  Future<ApiResult<QuizModel>> addQuestionToQuiz({
    required String quiz,
    required String question,
    required int marks,
  }) => _getResult(
    () async => (await _remoteDataSource.addQuestionToQuiz({
      'quiz': quiz,
      'question': question,
      'marks': marks,
    })).data,
  );

  @override
  Future<ApiResult<QuizModel>> removeQuestionFromQuiz({
    required String quiz,
    required String question,
  }) => _getResult(
    () async => (await _remoteDataSource.removeQuestionFromQuiz({
      'quiz': quiz,
      'question': question,
    })).data,
  );

  // --- Submissions ---

  @override
  Future<ApiResult<PaginatedList<QuizSubmissionItemModel>>> getQuizSubmissions({
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  }) => _getResult(() async {
    final response = await _remoteDataSource.getQuizSubmissions(
      quizName: quizName,
      pendingGrading: pendingGrading,
      start: start,
      pageSize: pageSize,
    );
    final data = response.data;
    return PaginatedList(
      items: data.items,
      total: data.total,
      start: data.start,
      pageSize: data.pageSize,
      hasNextPage: data.hasNextPage,
    );
  });

  @override
  Future<ApiResult<PaginatedList<QuizSubmissionItemModel>>>
  getStudentQuizSubmissions({
    String? member,
    String? quizName,
    bool? pendingGrading,
    int start = 0,
    int pageSize = 30,
  }) => _getResult(() async {
    final response = await _remoteDataSource.getStudentQuizSubmissions(
      member: member,
      quizName: quizName,
      pendingGrading: pendingGrading,
      start: start,
      pageSize: pageSize,
    );
    final data = response.data;
    return PaginatedList(
      items: data.items,
      total: data.total,
      start: data.start,
      pageSize: data.pageSize,
      hasNextPage: data.hasNextPage,
    );
  });

  @override
  Future<ApiResult<GradeQuizSubmissionResponseData>> gradeQuizSubmission(
    GradeSubmissionRequestModel request,
  ) => _getResult(() async {
    final response = await _remoteDataSource.gradeQuizSubmission(
      request.toJson(),
    );
    return response;
  });
}
