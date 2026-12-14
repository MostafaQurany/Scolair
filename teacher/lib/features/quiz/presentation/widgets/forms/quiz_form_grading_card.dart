import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/interactive_stepper.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/passing_percentage_picker.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/common/quiz_section_card.dart';

class QuizFormGradingCard extends StatelessWidget {
  const QuizFormGradingCard({
    required this.passingPercentage,
    required this.maxAttempts,
    required this.limitQuestionsTo,
    required this.onPassingPercentageChanged,
    required this.onMaxAttemptsChanged,
    required this.onLimitQuestionsToChanged,
    super.key,
  });

  final int passingPercentage;
  final int maxAttempts;
  final int limitQuestionsTo;
  final ValueChanged<int> onPassingPercentageChanged;
  final ValueChanged<int> onMaxAttemptsChanged;
  final ValueChanged<int> onLimitQuestionsToChanged;

  @override
  Widget build(BuildContext context) {
    return QuizSectionCard(
      title: context.l10n.quizGradingLimits,
      children: [
        PassingPercentagePicker(
          value: passingPercentage,
          onChanged: onPassingPercentageChanged,
        ),
        SizedBox(height: 16.h),
        NumberStepper<int>(
          label: context.l10n.quizMaxAttempts,
          value: maxAttempts,
          min: 0,
          step: 1,
          quickOptions: const [0, 1, 2, 3, 5],
          quickOptionLabels: const {0: 'Unlimited'},
          onChanged: onMaxAttemptsChanged,
        ),
        SizedBox(height: 16.h),
        NumberStepper<int>(
          label: context.l10n.quizLimitQuestions,
          value: limitQuestionsTo,
          min: 0,
          step: 5,
          quickOptions: const [0, 5, 10, 15, 20],
          quickOptionLabels: const {0: 'All'},
          onChanged: onLimitQuestionsToChanged,
        ),
      ],
    );
  }
}
