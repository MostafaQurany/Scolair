import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scolair_teacher/core/usecases/upload_file_usecase.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/save_quiz_request_model.dart';
import 'package:scolair_teacher/features/quiz/domain/usecases/quiz_usecases.dart';

import 'quiz_details_state.dart';

class QuizDetailsCubit extends Cubit<QuizDetailsState> {
  QuizDetailsCubit(
    this._getQuizUseCase,
    this._updateQuizUseCase,
    this._addQuestionToQuizUseCase,
    this._removeQuestionFromQuizUseCase,
    this._uploadFileUseCase,
  ) : super(const QuizDetailsState());

  final GetQuizUseCase _getQuizUseCase;
  final UpdateQuizUseCase _updateQuizUseCase;
  final AddQuestionToQuizUseCase _addQuestionToQuizUseCase;
  final RemoveQuestionFromQuizUseCase _removeQuestionFromQuizUseCase;
  final UploadFileUseCase _uploadFileUseCase;

  Future<void> loadQuiz(String quizName) async {
    emit(
      state.copyWith(isLoading: true, errorMessage: null, mutationError: null),
    );
    final result = await _getQuizUseCase(quizName);
    result.when(
      success: (quiz) => emit(
        state.copyWith(isLoading: false, quiz: quiz, mutationError: null),
      ),
      failure: (failure) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          mutationError: null,
        ),
      ),
    );
  }

  Future<void> addQuestion({
    required String questionName,
    required int marks,
  }) async {
    final quiz = state.quiz;
    if (quiz == null) return;
    emit(state.copyWith(isUpdating: true, mutationError: null));
    final result = await _addQuestionToQuizUseCase(
      quiz: quiz.name,
      question: questionName,
      marks: marks,
    );
    result.when(
      success: (updated) => emit(
        state.copyWith(isUpdating: false, quiz: updated, mutationError: null),
      ),
      failure: (failure) => emit(
        state.copyWith(isUpdating: false, mutationError: failure.message),
      ),
    );
  }

  Future<void> removeQuestion(String questionName) async {
    final quiz = state.quiz;
    if (quiz == null) return;
    emit(state.copyWith(isUpdating: true, mutationError: null));
    final result = await _removeQuestionFromQuizUseCase(
      quiz: quiz.name,
      question: questionName,
    );
    result.when(
      success: (updated) => emit(
        state.copyWith(isUpdating: false, quiz: updated, mutationError: null),
      ),
      failure: (failure) => emit(
        state.copyWith(isUpdating: false, mutationError: failure.message),
      ),
    );
  }

  Future<void> bulkRemoveQuestions(List<String> questionNames) async {
    final currentQuiz = state.quiz;
    if (currentQuiz == null || questionNames.isEmpty) return;

    final newQuestions = currentQuiz.questions
        .where((q) => !questionNames.contains(q.name))
        .toList();
    final updatedQuiz = currentQuiz.copyWith(questions: newQuestions);

    emit(state.copyWith(quiz: updatedQuiz, mutationError: null));

    var hasError = false;
    for (final questionName in questionNames) {
      final result = await _removeQuestionFromQuizUseCase(
        quiz: currentQuiz.name,
        question: questionName,
      );
      result.when(
        success: (_) {},
        failure: (_) {
          hasError = true;
        },
      );
    }

    if (hasError) {
      emit(
        state.copyWith(
          mutationError: 'Failed to delete some questions. Re-syncing...',
        ),
      );
      unawaited(loadQuiz(currentQuiz.name));
    }
  }

  Future<void> updateSettings(SaveQuizRequestModel request) async {
    final quiz = state.quiz;
    if (quiz == null) return;

    final fullRequest = SaveQuizRequestModel(
      quiz: quiz.name,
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

    emit(
      state.copyWith(isUpdating: true, errorMessage: null, mutationError: null),
    );
    final result = await _updateQuizUseCase(fullRequest);
    result.when(
      success: (updated) => emit(
        state.copyWith(isUpdating: false, quiz: updated, mutationError: null),
      ),
      failure: (failure) => emit(
        state.copyWith(isUpdating: false, mutationError: failure.message),
      ),
    );
  }

  Future<void> saveQuizQuestions(
    List<Map<String, dynamic>> additions,
    Set<String> deletions, {
    List<Map<String, dynamic>> marksUpdates = const [],
    int addCount = 0,
    int editCount = 0,
  }) async {
    final currentQuiz = state.quiz;
    if (currentQuiz == null) return;

    final total = additions.length + deletions.length + marksUpdates.length;
    final errors = <String>[];
    var progress = 0;

    emit(
      state.copyWith(
        isBatchSaving: true,
        batchTotal: total,
        batchProgress: 0,
        batchErrors: const [],
        batchAddCount: addCount,
        batchEditCount: editCount,
        batchDeleteCount: deletions.length,
        mutationError: null,
      ),
    );

    // 1. Deletions (remove_question one by one)
    for (final questionName in deletions) {
      final result = await _removeQuestionFromQuizUseCase(
        quiz: currentQuiz.name,
        question: questionName,
      );
      result.when(
        success: (_) {},
        failure: (failure) {
          errors.add('Remove $questionName: ${failure.message}');
        },
      );
      progress++;
      emit(
        state.copyWith(batchProgress: progress, batchErrors: List.of(errors)),
      );
    }

    // 2. Upload attachments & update quiz with additions and marks
    final allUpdates = [...marksUpdates, ...additions];
    if (allUpdates.isNotEmpty) {
      for (final update in allUpdates) {
        if (update.containsKey('inline')) {
          final inlineData = update['inline'] as Map<String, dynamic>;
          if (inlineData.containsKey('local_attachment_path')) {
            final path = inlineData.remove('local_attachment_path') as String;
            final uploadResult = await _uploadFileUseCase(
              file: File(path),
              isPrivate: 0,
            );
            var hasError = false;
            uploadResult.when(
              success: (url) {
                inlineData['attachment'] = url;
              },
              failure: (failure) {
                hasError = true;
                errors.add('Upload attachment failed: ${failure.message}');
              },
            );
            if (hasError) break;
          }
        }
      }

      if (errors.isEmpty) {
        final updateQuizRequest = SaveQuizRequestModel(
          quiz: currentQuiz.name,
          title: currentQuiz.title,
          passingPercentage: currentQuiz.passingPercentage,
          maxAttempts: currentQuiz.maxAttempts,
          showAnswers: currentQuiz.showAnswers == 1,
          shuffleQuestions: currentQuiz.shuffleQuestions == 1,
          enableNegativeMarking: currentQuiz.enableNegativeMarking == 1,
          marksToCut: currentQuiz.marksToCut,
          limitQuestionsTo: currentQuiz.limitQuestionsTo,
          dueDate: currentQuiz.dueDateParsed ?? DateTime.now(),
          durationMinutes: currentQuiz.durationMinutes,
          rawQuestions: allUpdates,
        );

        final updateResult = await _updateQuizUseCase(updateQuizRequest);
        updateResult.when(
          success: (_) {},
          failure: (failure) {
            errors.add('Update questions: ${failure.message}');
          },
        );
      }
      progress += allUpdates.length;
      emit(
        state.copyWith(batchProgress: progress, batchErrors: List.of(errors)),
      );
    }

    // 3. Reload fresh data
    await loadQuiz(currentQuiz.name);

    emit(state.copyWith(isBatchSaving: false, batchErrors: List.of(errors)));
  }
}
