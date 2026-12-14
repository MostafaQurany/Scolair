import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'package:scolair_teacher/core/constants/app_route_names.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/core/utils/app_date_time_formatter.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';
import 'package:scolair_teacher/features/quiz/presentation/cubit/quiz_details_cubit.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/duration_picker_sheet.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/info_card/quiz_info_config_badge.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/info_card/quiz_info_curriculum_banner.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/info_card/quiz_info_metric_tile.dart';

class QuizInfoCard extends StatelessWidget {
  const QuizInfoCard({required this.quiz, super.key});

  final QuizModel quiz;

  int _parseDuration(String? durStr) {
    if (durStr == null || durStr.trim().isEmpty) return 0;
    final match = RegExp(r'\d+').firstMatch(durStr);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    return 0;
  }

  void _onEditQuiz(BuildContext context) {
    final cubit = context.read<QuizDetailsCubit>();
    Navigator.pushNamed(context, AppRouteNames.quizSettings, arguments: cubit);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final durationMinutes = _parseDuration(quiz.duration);
    DateTime? dueDateParsed;
    if (quiz.dueDate != null && quiz.dueDate!.isNotEmpty) {
      dueDateParsed = DateTime.tryParse(quiz.dueDate!);
    }

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Title & Edit Button
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.quiz_outlined,
                    color: colorScheme.primary,
                    size: 24.r,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    quiz.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                IconButton.filledTonal(
                  onPressed: () => _onEditQuiz(context),
                  icon: const Icon(Icons.edit_outlined),
                  iconSize: 18.r,
                  tooltip: context.l10n.edit,
                  style: IconButton.styleFrom(
                    padding: EdgeInsets.all(8.r),
                    minimumSize: Size(36.r, 36.r),
                  ),
                ),
              ],
            ),

            SizedBox(height: 14.h),
            QuizInfoCurriculumBanner(quiz: quiz),
            SizedBox(height: 16.h),
            Divider(
              height: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
            SizedBox(height: 16.h),

            // Key Metrics 2x2 Grid
            Row(
              children: [
                Expanded(
                  child: QuizInfoMetricTile(
                    icon: Icons.calendar_today_outlined,
                    label: 'Due Date',
                    value: dueDateParsed != null
                        ? AppDateTimeFormatter.formatDate(
                            dueDateParsed,
                            locale: context.l10n.localeName,
                          )
                        : 'No due date',
                    highlight: dueDateParsed != null,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: QuizInfoMetricTile(
                    icon: Icons.timer_outlined,
                    label: context.l10n.quizDurationLabel,
                    value: DurationFormatter.formatMinutes(durationMinutes),
                    highlight: durationMinutes > 0,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: QuizInfoMetricTile(
                    icon: Icons.verified_outlined,
                    label: context.l10n.quizPassingPercentage,
                    value: '${quiz.passingPercentage}% Pass',
                    highlight: true,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: QuizInfoMetricTile(
                    icon: Icons.replay,
                    label: context.l10n.quizMaxAttempts,
                    value: quiz.maxAttempts == 0
                        ? 'Unlimited'
                        : '${quiz.maxAttempts} attempts',
                  ),
                ),
              ],
            ),

            SizedBox(height: 16.h),
            // Behavior Chips Wrap
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                if (quiz.limitQuestionsTo > 0)
                  QuizInfoConfigBadge(
                    label: 'Limit: ${quiz.limitQuestionsTo} Qs',
                    icon: Icons.filter_list,
                  ),
                if (quiz.enableNegativeMarking == 1)
                  QuizInfoConfigBadge(
                    label: 'Negative (-${quiz.marksToCut} pts)',
                    icon: Icons.remove_circle_outline,
                    color: colorScheme.error,
                  ),
                QuizInfoConfigBadge(
                  label: quiz.shuffleQuestions == 1 ? 'Shuffled' : 'Sequential',
                  icon: Icons.shuffle,
                ),
                QuizInfoConfigBadge(
                  label: quiz.showAnswers == 1
                      ? 'Answers Shown'
                      : 'Answers Hidden',
                  icon: quiz.showAnswers == 1
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
