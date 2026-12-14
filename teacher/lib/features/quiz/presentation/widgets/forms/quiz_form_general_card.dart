import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/core/utils/app_date_time_formatter.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/duration_picker_sheet.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/common/quiz_section_card.dart';

class QuizFormGeneralCard extends StatelessWidget {
  const QuizFormGeneralCard({
    required this.titleController,
    required this.durationMinutes,
    required this.dueDate,
    required this.dueDateError,
    required this.onPickDueDate,
    required this.onPickDuration,
    super.key,
  });

  final TextEditingController titleController;
  final int durationMinutes;
  final DateTime? dueDate;
  final String? dueDateError;
  final VoidCallback onPickDueDate;
  final VoidCallback onPickDuration;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return QuizSectionCard(
      title: context.l10n.quizGeneralDetails,
      children: [
        TextFormField(
          controller: titleController,
          decoration: InputDecoration(
            labelText: context.l10n.quizTitleLabel,
            hintText: context.l10n.quizTitleHint,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.l10n.quizTitleRequired;
            }
            return null;
          },
        ),
        SizedBox(height: 14.h),
        InkWell(
          onTap: onPickDueDate,
          borderRadius: BorderRadius.circular(12.r),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Due Date *',
              errorText: dueDateError,
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.calendar_today_outlined),
            ),
            child: Text(
              dueDate != null
                  ? AppDateTimeFormatter.formatDate(
                      dueDate!,
                      locale: context.l10n.localeName,
                    )
                  : context.l10n.homeworkSelectDate,
              style: TextStyle(
                color: dueDate != null
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                fontWeight: dueDate != null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
        ),
        SizedBox(height: 14.h),
        InkWell(
          onTap: onPickDuration,
          borderRadius: BorderRadius.circular(12.r),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: context.l10n.quizDurationLabel,
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.timer_outlined),
            ),
            child: Text(
              DurationFormatter.formatMinutes(durationMinutes),
              style: TextStyle(
                color: durationMinutes > 0
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                fontWeight: durationMinutes > 0
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
