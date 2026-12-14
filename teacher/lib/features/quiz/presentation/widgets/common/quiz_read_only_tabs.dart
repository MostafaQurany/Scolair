import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'package:scolair_teacher/core/extensions/adaptive_layout_extension.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/core/utils/app_date_time_formatter.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/save_quiz_request_model.dart';
import 'package:scolair_teacher/features/quiz/presentation/cubit/quiz_details_cubit.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/common/quiz_section_card.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/duration_picker_sheet.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/interactive_stepper.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/passing_percentage_picker.dart';

class QuizSettingsTab extends StatefulWidget {
  const QuizSettingsTab({required this.quiz, super.key});

  final QuizModel quiz;

  @override
  State<QuizSettingsTab> createState() => _QuizSettingsTabState();
}

class _QuizSettingsTabState extends State<QuizSettingsTab> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late int _passingPercentage;
  late int _durationMinutes;
  DateTime? _dueDate;
  late int _maxAttempts;
  late int _limitQuestions;
  late int _marksToCut;
  late bool _shuffleQuestions;
  late bool _showAnswers;
  late bool _enableNegativeMarking;

  @override
  void initState() {
    super.initState();
    _syncFromQuiz(widget.quiz);
  }

  @override
  void didUpdateWidget(covariant QuizSettingsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quiz != oldWidget.quiz) {
      _syncFromQuiz(widget.quiz);
    }
  }

  void _syncFromQuiz(QuizModel quiz) {
    _titleCtrl = TextEditingController(text: quiz.title);
    _passingPercentage = quiz.passingPercentage <= 0
        ? 50
        : quiz.passingPercentage;
    _durationMinutes = _parseDuration(quiz.duration);
    _dueDate = quiz.dueDate != null && quiz.dueDate!.isNotEmpty
        ? DateTime.tryParse(quiz.dueDate!)
        : null;
    _maxAttempts = quiz.maxAttempts;
    _limitQuestions = quiz.limitQuestionsTo;
    _marksToCut = quiz.marksToCut <= 0 ? 1 : quiz.marksToCut;
    _shuffleQuestions = quiz.shuffleQuestions == 1;
    _showAnswers = quiz.showAnswers == 1;
    _enableNegativeMarking = quiz.enableNegativeMarking == 1;
  }

  int _parseDuration(String? durStr) {
    if (durStr == null || durStr.trim().isEmpty) return 0;
    final match = RegExp(r'\d+').firstMatch(durStr);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    return 0;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final initialDate = _dueDate ?? now.add(const Duration(days: 7));
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(now) ? now : initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (pickedDate != null && mounted) {
      final initialTime = TimeOfDay.fromDateTime(_dueDate ?? now);
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: initialTime,
      );

      if (mounted) {
        final time = pickedTime ?? const TimeOfDay(hour: 23, minute: 59);
        setState(() {
          _dueDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _pickDuration() async {
    final result = await DurationPickerSheet.show(context, _durationMinutes);
    if (result != null && mounted) {
      setState(() => _durationMinutes = result);
    }
  }

  void _saveSettings() {
    if (!_formKey.currentState!.validate()) return;

    final request = SaveQuizRequestModel(
      quiz: widget.quiz.name,
      title: _titleCtrl.text.trim(),
      passingPercentage: _passingPercentage,
      maxAttempts: _maxAttempts,
      showAnswers: _showAnswers,
      shuffleQuestions: _shuffleQuestions,
      enableNegativeMarking: _enableNegativeMarking,
      marksToCut: _marksToCut,
      limitQuestionsTo: _limitQuestions,
      dueDate: _dueDate ?? DateTime.now(),
      durationMinutes: _durationMinutes,
    );

    context.read<QuizDetailsCubit>().updateSettings(request);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = context.isTabletLayout;
    final pad = isTablet ? 24.0.w : 16.0.w;

    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: pad, vertical: 16.h),
        children: [
          if (isTablet) _tabletLayout() else _mobileLayout(),
          SizedBox(height: 24.h),
          FilledButton(
            onPressed: _saveSettings,
            style: FilledButton.styleFrom(
              minimumSize: Size(double.infinity, 50.h),
            ),
            child: Text(context.l10n.quizSaveSettings),
          ),
        ],
      ),
    );
  }

  Widget _mobileLayout() => Column(
    children: [
      _buildGeneralSection(),
      SizedBox(height: 16.h),
      _buildGradingSection(),
      SizedBox(height: 16.h),
      _buildBehaviorSection(),
    ],
  );

  Widget _tabletLayout() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          children: [
            _buildGeneralSection(),
            SizedBox(height: 16.h),
            _buildBehaviorSection(),
          ],
        ),
      ),
      SizedBox(width: 16.w),
      Expanded(child: _buildGradingSection()),
    ],
  );

  Widget _buildGeneralSection() {
    final colorScheme = Theme.of(context).colorScheme;

    return QuizSectionCard(
      title: context.l10n.quizGeneralDetails,
      children: [
        TextFormField(
          controller: _titleCtrl,
          decoration: InputDecoration(labelText: context.l10n.quizTitleLabel),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return context.l10n.quizTitleRequired;
            }
            return null;
          },
        ),
        SizedBox(height: 14.h),
        InkWell(
          onTap: _pickDueDate,
          borderRadius: BorderRadius.circular(12.r),
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Due Date',
              border: OutlineInputBorder(),
              suffixIcon: Icon(Icons.calendar_today_outlined),
            ),
            child: Text(
              _dueDate != null
                  ? AppDateTimeFormatter.formatDate(
                      _dueDate!,
                      locale: context.l10n.localeName,
                    )
                  : context.l10n.homeworkSelectDate,
              style: TextStyle(
                color: _dueDate != null
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                fontWeight: _dueDate != null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
        ),
        SizedBox(height: 14.h),
        InkWell(
          onTap: _pickDuration,
          borderRadius: BorderRadius.circular(12.r),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: context.l10n.quizDurationLabel,
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.timer_outlined),
            ),
            child: Text(
              DurationFormatter.formatMinutes(_durationMinutes),
              style: TextStyle(
                color: _durationMinutes > 0
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                fontWeight: _durationMinutes > 0
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGradingSection() => QuizSectionCard(
    title: context.l10n.quizGradingLimits,
    children: [
      PassingPercentagePicker(
        value: _passingPercentage,
        onChanged: (val) => setState(() => _passingPercentage = val),
      ),
      SizedBox(height: 16.h),
      NumberStepper<int>(
        label: context.l10n.quizMaxAttempts,
        value: _maxAttempts,
        min: 0,
        step: 1,
        quickOptions: const [0, 1, 2, 3, 5],
        quickOptionLabels: const {0: 'Unlimited'},
        onChanged: (val) => setState(() => _maxAttempts = val),
      ),
      SizedBox(height: 16.h),
      NumberStepper<int>(
        label: context.l10n.quizLimitQuestions,
        value: _limitQuestions,
        min: 0,
        step: 5,
        quickOptions: const [0, 5, 10, 15, 20],
        quickOptionLabels: const {0: 'All'},
        onChanged: (val) => setState(() => _limitQuestions = val),
      ),
    ],
  );

  Widget _buildBehaviorSection() => QuizSectionCard(
    title: context.l10n.quizBehavior,
    children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(context.l10n.quizShuffleQuestions),
        value: _shuffleQuestions,
        onChanged: (val) => setState(() => _shuffleQuestions = val),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(context.l10n.quizShowCorrectAnswersToggle),
        value: _showAnswers,
        onChanged: (val) => setState(() => _showAnswers = val),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(context.l10n.quizNegativeMarkingToggle),
        value: _enableNegativeMarking,
        onChanged: (val) => setState(() => _enableNegativeMarking = val),
      ),
      if (_enableNegativeMarking)
        Padding(
          padding: EdgeInsets.only(top: 14.h),
          child: NumberStepper<int>(
            label: context.l10n.quizMarksToCut,
            value: _marksToCut,
            min: 1,
            step: 1,
            unit: 'pts',
            quickOptions: const [1, 2, 3],
            onChanged: (val) => setState(() => _marksToCut = val),
          ),
        ),
    ],
  );
}
