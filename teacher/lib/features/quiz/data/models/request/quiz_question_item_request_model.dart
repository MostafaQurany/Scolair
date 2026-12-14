import 'package:scolair_teacher/features/quiz/data/models/request/save_question_request_model.dart';

/// Strongly-typed request item for attaching, updating, or inline creating a question in a quiz.
class QuizQuestionItemRequestModel {
  const QuizQuestionItemRequestModel({
    this.existingQuizQuestionId,
    this.sourceBankQuestionName,
    this.inlineQuestion,
    this.marks,
  });

  final String? existingQuizQuestionId;
  final String? sourceBankQuestionName;
  final SaveQuestionRequestModel? inlineQuestion;
  final int? marks;

  bool get isQuestionPayload =>
      sourceBankQuestionName != null || inlineQuestion != null;

  Map<String, dynamic>? toPayload() {
    if (sourceBankQuestionName != null) {
      final payload = <String, dynamic>{'question': sourceBankQuestionName};
      if (marks != null) payload['marks'] = marks;
      return payload;
    }
    if (inlineQuestion != null) {
      final inlineMap = inlineQuestion!.toJson();
      final payload = <String, dynamic>{'inline': inlineMap};
      if (marks != null) payload['marks'] = marks;
      return payload;
    }
    return null;
  }

  Map<String, dynamic>? toMarksPayload() {
    if (existingQuizQuestionId != null && marks != null) {
      return {'question': existingQuizQuestionId, 'marks': marks};
    }
    return null;
  }
}
