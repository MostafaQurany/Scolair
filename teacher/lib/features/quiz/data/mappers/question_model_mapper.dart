import '../models/draft_question_model.dart';
import '../models/quiz_models.dart';

class QuestionModelMapper {
  const QuestionModelMapper._();

  static QuestionModel? buildInitialQuestion(DraftQuestion draft) {
    if (draft.inlineData != null) {
      return fromInline(draft);
    } else if (draft.bankData != null) {
      return draft.bankData;
    } else if (draft.originalData != null) {
      return fromOriginal(draft.originalData!);
    }
    return null;
  }

  static QuestionModel fromInline(DraftQuestion draft) {
    final data = draft.inlineData!;
    final typeStr = data['type'] as String?;
    final type = switch (typeStr) {
      'User Input' => ApiQuestionType.userInput,
      'Open Ended' => ApiQuestionType.openEnded,
      'File Upload' => ApiQuestionType.fileUpload,
      _ => ApiQuestionType.choices,
    };

    return QuestionModel(
      name: draft.existingQuizQuestionId ?? draft.sourceBankQuestionName ?? '',
      question: data['question'] as String? ?? '',
      attachment: data['attachment'] as String?,
      type: type,
      multiple: (data['multiple'] as num?)?.toInt() ?? 0,
      option1: data['option_1'] as String?,
      option2: data['option_2'] as String?,
      option3: data['option_3'] as String?,
      option4: data['option_4'] as String?,
      option5: data['option_5'] as String?,
      isCorrect1: (data['is_correct_1'] as num?)?.toInt() ?? 0,
      isCorrect2: (data['is_correct_2'] as num?)?.toInt() ?? 0,
      isCorrect3: (data['is_correct_3'] as num?)?.toInt() ?? 0,
      isCorrect4: (data['is_correct_4'] as num?)?.toInt() ?? 0,
      isCorrect5: (data['is_correct_5'] as num?)?.toInt() ?? 0,
      explanation1: data['explanation_1'] as String?,
      explanation2: data['explanation_2'] as String?,
      explanation3: data['explanation_3'] as String?,
      explanation4: data['explanation_4'] as String?,
      explanation5: data['explanation_5'] as String?,
      possibility1: data['possibility_1'] as String?,
      possibility2: data['possibility_2'] as String?,
      possibility3: data['possibility_3'] as String?,
      possibility4: data['possibility_4'] as String?,
      possibility5: data['possibility_5'] as String?,
    );
  }

  static QuestionModel fromOriginal(QuizQuestionModel q) => QuestionModel(
    name: q.question,
    question: q.questionDetail ?? q.question,
    attachment: q.attachment,
    type: q.type ?? ApiQuestionType.choices,
    multiple: q.multiple,
    option1: q.option1,
    option2: q.option2,
    option3: q.option3,
    option4: q.option4,
    option5: q.option5,
    isCorrect1: q.isCorrect1,
    isCorrect2: q.isCorrect2,
    isCorrect3: q.isCorrect3,
    isCorrect4: q.isCorrect4,
    isCorrect5: q.isCorrect5,
    explanation1: q.explanation1,
    explanation2: q.explanation2,
    explanation3: q.explanation3,
    explanation4: q.explanation4,
    explanation5: q.explanation5,
    possibility1: q.possibility1,
    possibility2: q.possibility2,
    possibility3: q.possibility3,
    possibility4: q.possibility4,
    possibility5: q.possibility5,
  );
}
