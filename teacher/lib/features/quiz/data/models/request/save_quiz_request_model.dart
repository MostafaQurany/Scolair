import 'package:scolair_teacher/features/quiz/data/models/request/quiz_question_item_request_model.dart';

/// Strongly-typed request model for creating or updating a Quiz.
class SaveQuizRequestModel {
  const SaveQuizRequestModel({
    required this.title,
    required this.passingPercentage,
    required this.maxAttempts,
    required this.showAnswers,
    required this.shuffleQuestions,
    required this.enableNegativeMarking,
    required this.marksToCut,
    required this.limitQuestionsTo,
    required this.dueDate,
    this.quiz,
    this.durationMinutes = 0,
    this.questions,
    this.rawQuestions,
  });

  final String? quiz;
  final String title;
  final int passingPercentage;
  final int maxAttempts;
  final bool showAnswers;
  final bool shuffleQuestions;
  final bool enableNegativeMarking;
  final int marksToCut;
  final int limitQuestionsTo;
  final DateTime dueDate;
  final int durationMinutes;
  final List<QuizQuestionItemRequestModel>? questions;
  final List<Map<String, dynamic>>? rawQuestions;

  Map<String, dynamic> toJson() {
    final body = <String, dynamic>{
      if (quiz != null) 'quiz': quiz,
      'title': title.trim(),
      'passing_percentage': passingPercentage,
      'max_attempts': maxAttempts,
      'show_answers': showAnswers ? 1 : 0,
      'shuffle_questions': shuffleQuestions ? 1 : 0,
      'enable_negative_marking': enableNegativeMarking ? 1 : 0,
      'marks_to_cut': marksToCut,
      'limit_questions_to': limitQuestionsTo,
      'due_date': dueDate.toIso8601String(),
    };

    if (durationMinutes > 0) {
      body['duration'] = '$durationMinutes';
    }

    if (rawQuestions != null) {
      body['questions'] = rawQuestions;
    } else if (questions != null) {
      final questionPayloads = <Map<String, dynamic>>[];
      for (final item in questions!) {
        final payload = item.toPayload() ?? item.toMarksPayload();
        if (payload != null) {
          questionPayloads.add(payload);
        }
      }
      body['questions'] = questionPayloads;
    }

    return body;
  }
}
