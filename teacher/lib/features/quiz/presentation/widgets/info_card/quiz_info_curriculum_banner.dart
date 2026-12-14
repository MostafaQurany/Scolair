import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/details/add_to_lesson_sheet.dart';

class QuizInfoCurriculumBanner extends StatelessWidget {
  const QuizInfoCurriculumBanner({required this.quiz, super.key});

  final QuizModel quiz;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final hasCourse = quiz.course != null && quiz.course!.isNotEmpty;
    final hasLesson = quiz.lesson != null && quiz.lesson!.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: (hasCourse || hasLesson)
            ? colorScheme.primaryContainer.withValues(alpha: 0.35)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: (hasCourse || hasLesson)
              ? colorScheme.primary.withValues(alpha: 0.3)
              : colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: (hasCourse || hasLesson)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasCourse) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.school_outlined,
                        size: 16.r,
                        color: colorScheme.primary,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${context.l10n.coursesMyCoursesTab}: ',
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          quiz.course!,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                if (hasCourse && hasLesson) SizedBox(height: 6.h),
                if (hasLesson) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.auto_stories_outlined,
                        size: 16.r,
                        color: colorScheme.secondary,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${context.l10n.courseLesson}: ',
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.secondary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          quiz.lesson!,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.link_off_outlined,
                      size: 18.r,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Unassigned to Lesson',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => AddToLessonSheet.show(context, quiz.name),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    child: Row(
                      children: [
                        Text(
                          context.l10n.addToLessonTitle,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 10.r,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
