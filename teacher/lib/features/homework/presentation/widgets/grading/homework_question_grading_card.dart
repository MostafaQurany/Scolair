import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../../core/localization/localization_extension.dart';
import '../../../domain/entities/homework_submission.dart';
import '../../cubit/grading/homework_grading_cubit.dart';

class HomeworkQuestionGradingCard extends StatelessWidget {
  const HomeworkQuestionGradingCard({
    required this.question,
    required this.index,
    super.key,
  });

  final SubmissionQuestionDetail question;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.symmetric(horizontal: 16.r, vertical: 8.r),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${context.l10n.homeworkQuestionTab} ${index + 1}: ${question.questionText.isNotEmpty ? question.questionText : question.question}',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Chip(
                  label: Text('${question.maxMarks} ${context.l10n.marks}'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            SizedBox(height: 12.h),
            _buildAnswerSection(context, colors, textTheme),
            SizedBox(height: 16.h),
            if (question.isManualGraded)
              _ManualGradingSection(question: question)
            else
              _buildAutoGradedSection(context, colors),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerSection(
    BuildContext context,
    ColorScheme colors,
    TextTheme textTheme,
  ) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(12.r),
    decoration: BoxDecoration(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(8.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.homeworkAnswer,
          style: textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 6.h),
        if (question.type.toLowerCase().contains('file') &&
            question.answer != null &&
            question.answer!.isNotEmpty)
          Row(
            children: [
              Icon(Icons.attach_file, size: 20.r, color: colors.primary),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  question.answer!,
                  style: textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton.icon(
                onPressed: () => context
                    .read<HomeworkGradingCubit>()
                    .downloadFile(question.question),
                icon: const Icon(Icons.download_outlined),
                label: Text(context.l10n.download),
              ),
            ],
          )
        else if (question.answer != null && question.answer!.isNotEmpty)
          Text(question.answer!, style: textTheme.bodyMedium)
        else
          Text(
            context.l10n.homeworkNoAnswer,
            style: textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: colors.onSurfaceVariant,
            ),
          ),
      ],
    ),
  );

  Widget _buildAutoGradedSection(
    BuildContext context,
    ColorScheme colors,
  ) {
    final isCorrect = question.isCorrect ?? false;
    final color = isCorrect ? colors.secondary : colors.error;
    final bgColor = isCorrect
        ? colors.secondaryContainer.withAlpha(80)
        : colors.errorContainer.withAlpha(80);
    final icon = isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined;

    return Container(
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18.r, color: color),
          SizedBox(width: 8.w),
          Text(
            '${context.l10n.homeworkAutoGraded}: ${question.marksAwarded ?? 0} / ${question.maxMarks}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualGradingSection extends StatefulWidget {
  const _ManualGradingSection({required this.question});

  final SubmissionQuestionDetail question;

  @override
  State<_ManualGradingSection> createState() => _ManualGradingSectionState();
}

class _ManualGradingSectionState extends State<_ManualGradingSection> {
  late final TextEditingController _marksController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomeworkGradingCubit>();
    final currentMark =
        cubit.state.questionMarks[widget.question.question] ??
        (widget.question.marksAwarded ?? 0);
    final currentNote =
        cubit.state.questionNotes[widget.question.question] ??
        (widget.question.note ?? '');

    _marksController = TextEditingController(text: '$currentMark');
    _noteController = TextEditingController(text: currentNote);
  }

  @override
  void dispose() {
    _marksController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              context.l10n.homeworkAssignMarks,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            SizedBox(
              width: 100.w,
              child: TextFormField(
                controller: _marksController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.r,
                    vertical: 8.r,
                  ),
                  border: const OutlineInputBorder(),
                  suffixText: '/ ${widget.question.maxMarks}',
                ),
                onChanged: (val) {
                  final parsed = num.tryParse(val) ?? 0;
                  context.read<HomeworkGradingCubit>().setMark(
                    widget.question.question,
                    parsed,
                    widget.question.maxMarks,
                  );
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        TextFormField(
          controller: _noteController,
          decoration: InputDecoration(
            labelText: context.l10n.homeworkQuestionNote,
            hintText: context.l10n.homeworkAddNoteHint,
            isDense: true,
            border: const OutlineInputBorder(),
          ),
          onChanged: (val) => context.read<HomeworkGradingCubit>().setNote(
            widget.question.question,
            val,
          ),
        ),
      ],
    );
  }
}
