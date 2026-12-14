import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/interactive_stepper.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/common/quiz_section_card.dart';

class QuizFormBehaviorCard extends StatelessWidget {
  const QuizFormBehaviorCard({
    required this.showAnswers,
    required this.shuffleQuestions,
    required this.enableNegativeMarking,
    required this.marksToCut,
    required this.onShowAnswersChanged,
    required this.onShuffleQuestionsChanged,
    required this.onNegativeMarkingChanged,
    required this.onMarksToCutChanged,
    super.key,
  });

  final bool showAnswers;
  final bool shuffleQuestions;
  final bool enableNegativeMarking;
  final int marksToCut;
  final ValueChanged<bool> onShowAnswersChanged;
  final ValueChanged<bool> onShuffleQuestionsChanged;
  final ValueChanged<bool> onNegativeMarkingChanged;
  final ValueChanged<int> onMarksToCutChanged;

  @override
  Widget build(BuildContext context) {
    return QuizSectionCard(
      title: context.l10n.quizBehavior,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.quizShuffleQuestions),
          value: shuffleQuestions,
          onChanged: onShuffleQuestionsChanged,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.quizShowCorrectAnswersToggle),
          value: showAnswers,
          onChanged: onShowAnswersChanged,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.quizNegativeMarkingToggle),
          value: enableNegativeMarking,
          onChanged: onNegativeMarkingChanged,
        ),
        if (enableNegativeMarking)
          Padding(
            padding: EdgeInsets.only(top: 14.h),
            child: NumberStepper<int>(
              label: context.l10n.quizMarksToCut,
              value: marksToCut,
              min: 1,
              step: 1,
              unit: 'pts',
              quickOptions: const [1, 2, 3],
              onChanged: onMarksToCutChanged,
            ),
          ),
      ],
    );
  }
}
