import 'package:scolair_teacher/features/quiz/data/models/draft_question_model.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';

class QuizSliderDraftHelper {
  const QuizSliderDraftHelper._();

  static Set<ApiQuestionType> getBlockedBankTypes(QuizModel quiz) {
    final existingTypes = quiz.questions
        .map((question) => question.type ?? ApiQuestionType.choices)
        .toSet();
    final hasManual = existingTypes.any((type) => type.isManualGraded);
    final hasAuto = existingTypes.any((type) => !type.isManualGraded);
    if (hasManual) {
      return {ApiQuestionType.choices, ApiQuestionType.userInput};
    }
    if (hasAuto) {
      return {ApiQuestionType.openEnded, ApiQuestionType.fileUpload};
    }
    return const {};
  }

  static List<DraftQuestion> initDrafts(QuizModel quiz) {
    final drafts = <DraftQuestion>[];
    for (final q in quiz.questions) {
      drafts.add(
        DraftQuestion(
          existingQuizQuestionId: q.name,
          originalData: q,
          marks: q.marks,
          initialMarks: q.marks,
        ),
      );
    }
    if (drafts.isEmpty) {
      drafts.add(DraftQuestion());
    }
    return drafts;
  }
}
