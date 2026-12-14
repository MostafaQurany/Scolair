import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:scolair_teacher/core/extensions/adaptive_layout_extension.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/quiz_form_behavior_card.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/quiz_form_general_card.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/quiz_form_grading_card.dart';

class QuizFormBody extends StatelessWidget {
  const QuizFormBody({
    required this.formKey,
    required this.titleController,
    required this.passingPercentage,
    required this.maxAttempts,
    required this.durationMinutes,
    required this.dueDate,
    required this.dueDateError,
    required this.marksToCut,
    required this.limitQuestionsTo,
    required this.showAnswers,
    required this.shuffleQuestions,
    required this.enableNegativeMarking,
    required this.isLoading,
    required this.isEditing,
    required this.onPassingPercentageChanged,
    required this.onMaxAttemptsChanged,
    required this.onLimitQuestionsToChanged,
    required this.onMarksToCutChanged,
    required this.onPickDueDate,
    required this.onPickDuration,
    required this.onShowAnswersChanged,
    required this.onShuffleQuestionsChanged,
    required this.onNegativeMarkingChanged,
    required this.onSubmit,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final int passingPercentage;
  final int maxAttempts;
  final int durationMinutes;
  final DateTime? dueDate;
  final String? dueDateError;
  final int marksToCut;
  final int limitQuestionsTo;
  final bool showAnswers;
  final bool shuffleQuestions;
  final bool enableNegativeMarking;
  final bool isLoading;
  final bool isEditing;

  final ValueChanged<int> onPassingPercentageChanged;
  final ValueChanged<int> onMaxAttemptsChanged;
  final ValueChanged<int> onLimitQuestionsToChanged;
  final ValueChanged<int> onMarksToCutChanged;
  final VoidCallback onPickDueDate;
  final VoidCallback onPickDuration;
  final ValueChanged<bool> onShowAnswersChanged;
  final ValueChanged<bool> onShuffleQuestionsChanged;
  final ValueChanged<bool> onNegativeMarkingChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final isTablet = context.isTabletLayout;
    final pad = isTablet ? 24.0.w : 16.0.w;

    return Form(
      key: formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: pad, vertical: 16.h),
              children: [
                if (isTablet)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            QuizFormGeneralCard(
                              titleController: titleController,
                              durationMinutes: durationMinutes,
                              dueDate: dueDate,
                              dueDateError: dueDateError,
                              onPickDueDate: onPickDueDate,
                              onPickDuration: onPickDuration,
                            ),
                            SizedBox(height: 16.h),
                            QuizFormBehaviorCard(
                              showAnswers: showAnswers,
                              shuffleQuestions: shuffleQuestions,
                              enableNegativeMarking: enableNegativeMarking,
                              marksToCut: marksToCut,
                              onShowAnswersChanged: onShowAnswersChanged,
                              onShuffleQuestionsChanged:
                                  onShuffleQuestionsChanged,
                              onNegativeMarkingChanged:
                                  onNegativeMarkingChanged,
                              onMarksToCutChanged: onMarksToCutChanged,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: QuizFormGradingCard(
                          passingPercentage: passingPercentage,
                          maxAttempts: maxAttempts,
                          limitQuestionsTo: limitQuestionsTo,
                          onPassingPercentageChanged:
                              onPassingPercentageChanged,
                          onMaxAttemptsChanged: onMaxAttemptsChanged,
                          onLimitQuestionsToChanged: onLimitQuestionsToChanged,
                        ),
                      ),
                    ],
                  )
                else ...[
                  QuizFormGeneralCard(
                    titleController: titleController,
                    durationMinutes: durationMinutes,
                    dueDate: dueDate,
                    dueDateError: dueDateError,
                    onPickDueDate: onPickDueDate,
                    onPickDuration: onPickDuration,
                  ),
                  SizedBox(height: 16.h),
                  QuizFormGradingCard(
                    passingPercentage: passingPercentage,
                    maxAttempts: maxAttempts,
                    limitQuestionsTo: limitQuestionsTo,
                    onPassingPercentageChanged: onPassingPercentageChanged,
                    onMaxAttemptsChanged: onMaxAttemptsChanged,
                    onLimitQuestionsToChanged: onLimitQuestionsToChanged,
                  ),
                  SizedBox(height: 16.h),
                  QuizFormBehaviorCard(
                    showAnswers: showAnswers,
                    shuffleQuestions: shuffleQuestions,
                    enableNegativeMarking: enableNegativeMarking,
                    marksToCut: marksToCut,
                    onShowAnswersChanged: onShowAnswersChanged,
                    onShuffleQuestionsChanged: onShuffleQuestionsChanged,
                    onNegativeMarkingChanged: onNegativeMarkingChanged,
                    onMarksToCutChanged: onMarksToCutChanged,
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(pad),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: isLoading ? null : onSubmit,
                  style: FilledButton.styleFrom(
                    minimumSize: Size(double.infinity, 50.h),
                  ),
                  child: isLoading
                      ? SizedBox(
                          height: 20.r,
                          width: 20.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : Text(
                          isEditing
                              ? context.l10n.quizSaveSettings
                              : context.l10n.quizCreateTitle,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
