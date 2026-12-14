import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:scolair_teacher/core/constants/app_route_names.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';
import 'package:scolair_teacher/features/quiz/presentation/cubit/quiz_details_cubit.dart';
import 'package:scolair_teacher/features/quiz/presentation/screens/quiz_questions_screen.dart';
import 'package:scolair_teacher/features/quiz/presentation/screens/quiz_questions_slider_screen.dart';

class QuizQuestionsNavCard extends StatelessWidget {
  const QuizQuestionsNavCard({
    required this.cubit,
    required this.quiz,
    super.key,
  });

  final QuizDetailsCubit cubit;
  final QuizModel quiz;

  void _addQuestion(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRouteNames.quizQuestionsSlider,
      arguments: QuizQuestionsSliderScreenArgs(
        cubit: cubit,
        quiz: quiz,
        initialIndex: quiz.questions.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final count = quiz.questions.length;
    final totalMarks = quiz.totalMarks;

    return Card(
      elevation: 0,
      color: colors.primaryContainer.withAlpha(50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: colors.primary.withAlpha(80)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () {
          Navigator.pushNamed(
            context,
            AppRouteNames.quizQuestions,
            arguments: QuizQuestionsScreenArgs(cubit: cubit, quiz: quiz),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.help_outline,
                  color: colors.onPrimary,
                  size: 24.r,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.quizTabQuestions,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${context.l10n.homeworkQuestionsCount(count)} • $totalMarks ${context.l10n.marks}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16.r,
                color: colors.onSurfaceVariant,
              ),
              SizedBox(width: 8.w),
              IconButton(
                icon: Icon(Icons.add_circle, color: colors.primary, size: 28.r),
                onPressed: () => _addQuestion(context),
                tooltip: context.l10n.questionAddTitle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
