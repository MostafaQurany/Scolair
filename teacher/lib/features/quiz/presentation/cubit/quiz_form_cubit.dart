import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scolair_teacher/core/network/api_result.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/save_quiz_request_model.dart';
import 'package:scolair_teacher/features/quiz/domain/usecases/quiz_usecases.dart';

import 'quiz_form_state.dart';

class QuizFormCubit extends Cubit<QuizFormState> {
  QuizFormCubit(this._createQuizUseCase, this._updateQuizUseCase)
    : super(const QuizFormState.initial());

  final CreateQuizUseCase _createQuizUseCase;
  final UpdateQuizUseCase _updateQuizUseCase;

  Future<void> createQuiz(SaveQuizRequestModel request) async {
    emit(const QuizFormState.submitting());
    final result = await _createQuizUseCase(request);
    switch (result) {
      case ApiSuccess(data: final createdQuiz):
        final updateRequest = SaveQuizRequestModel(
          quiz: createdQuiz.name,
          title: request.title,
          passingPercentage: request.passingPercentage,
          maxAttempts: request.maxAttempts,
          showAnswers: request.showAnswers,
          shuffleQuestions: request.shuffleQuestions,
          enableNegativeMarking: request.enableNegativeMarking,
          marksToCut: request.marksToCut,
          limitQuestionsTo: request.limitQuestionsTo,
          dueDate: request.dueDate,
          durationMinutes: request.durationMinutes,
        );
        final updateResult = await _updateQuizUseCase(updateRequest);
        switch (updateResult) {
          case ApiSuccess():
            emit(const QuizFormState.success());
          case ApiFailure():
            emit(const QuizFormState.success());
        }
      case ApiFailure(error: final failure):
        emit(QuizFormState.error(failure.message));
    }
  }

  Future<void> updateQuiz(SaveQuizRequestModel request) async {
    emit(const QuizFormState.submitting());
    final result = await _updateQuizUseCase(request);
    result.when(
      success: (_) => emit(const QuizFormState.success()),
      failure: (failure) => emit(QuizFormState.error(failure.message)),
    );
  }
}
