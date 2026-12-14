import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/localization_extension.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../data/models/quiz_models.dart';
import '../../data/models/request/save_quiz_request_model.dart';
import '../cubit/quiz_form_cubit.dart';
import '../cubit/quiz_form_state.dart';
import '../widgets/forms/duration_picker_sheet.dart';
import '../widgets/forms/quiz_form_body.dart';

class QuizFormScreen extends StatefulWidget {
  const QuizFormScreen({this.editingQuiz, super.key});

  final QuizSummaryModel? editingQuiz;

  @override
  State<QuizFormScreen> createState() => _QuizFormScreenState();
}

class _QuizFormScreenState extends State<QuizFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  int _passingPercentage = 50;
  int _maxAttempts = 0;
  int _durationMinutes = 0;
  DateTime? _dueDate;
  String? _dueDateError;
  int _marksToCut = 1;
  int _limitQuestionsTo = 0;
  bool _showAnswers = true;
  bool _shuffleQuestions = false;
  bool _enableNegativeMarking = false;

  bool get _isEditing => widget.editingQuiz != null;

  @override
  void initState() {
    super.initState();
    final quiz = widget.editingQuiz;
    _titleController = TextEditingController(text: quiz?.title ?? '');
    _passingPercentage = quiz?.passingPercentage ?? 50;
    _maxAttempts = quiz?.maxAttempts ?? 0;
    _durationMinutes = _parseDuration(quiz?.duration);
    _dueDate = quiz?.dueDate != null ? DateTime.tryParse(quiz!.dueDate!) : null;
    _marksToCut = quiz?.marksToCut ?? 1;
    _limitQuestionsTo = quiz?.limitQuestionsTo ?? 0;
    _showAnswers = (quiz?.showAnswers ?? 1) == 1;
    _shuffleQuestions = (quiz?.shuffleQuestions ?? 0) == 1;
    _enableNegativeMarking = (quiz?.enableNegativeMarking ?? 0) == 1;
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
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate(BuildContext context) async {
    final now = DateTime.now();
    final initialDate = _dueDate ?? now.add(const Duration(days: 7));
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(now) ? now : initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (pickedDate != null && context.mounted) {
      final initialTime = TimeOfDay.fromDateTime(_dueDate ?? now);
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: initialTime,
      );

      if (context.mounted) {
        final time = pickedTime ?? const TimeOfDay(hour: 23, minute: 59);
        setState(() {
          _dueDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            time.hour,
            time.minute,
          );
          _dueDateError = null;
        });
      }
    }
  }

  Future<void> _pickDuration(BuildContext context) async {
    final result = await DurationPickerSheet.show(context, _durationMinutes);
    if (result != null && mounted) {
      setState(() => _durationMinutes = result);
    }
  }

  void _submit(BuildContext context) {
    if (_dueDate == null) {
      setState(() {
        _dueDateError = context.l10n.questionRequiredLabel;
      });
      AppSnackBar.showError(context, context.l10n.questionRequiredLabel);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final request = SaveQuizRequestModel(
      quiz: _isEditing ? widget.editingQuiz!.name : null,
      title: _titleController.text.trim(),
      passingPercentage: _passingPercentage,
      maxAttempts: _maxAttempts,
      showAnswers: _showAnswers,
      shuffleQuestions: _shuffleQuestions,
      enableNegativeMarking: _enableNegativeMarking,
      marksToCut: _marksToCut,
      limitQuestionsTo: _limitQuestionsTo,
      dueDate: _dueDate!,
      durationMinutes: _durationMinutes,
    );

    final cubit = context.read<QuizFormCubit>();
    if (_isEditing) {
      cubit.updateQuiz(request);
    } else {
      cubit.createQuiz(request);
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<QuizFormCubit>(),
    child: Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          leading: BackButton(color: Theme.of(context).colorScheme.primary),
          title: Text(
            _isEditing
                ? context.l10n.quizCreateTitle
                : context.l10n.quizCreateTitle,
          ),
        ),
        body: BlocConsumer<QuizFormCubit, QuizFormState>(
          listener: (context, state) {
            state.whenOrNull(
              success: () {
                AppSnackBar.showSuccess(context, context.l10n.quizSavedSuccess);
                Navigator.pop(context, true);
              },
              error: (message) => AppSnackBar.showError(context, message),
            );
          },
          builder: (context, state) {
            final isLoading = state.maybeWhen(
              submitting: () => true,
              orElse: () => false,
            );

            return QuizFormBody(
              formKey: _formKey,
              titleController: _titleController,
              passingPercentage: _passingPercentage,
              maxAttempts: _maxAttempts,
              durationMinutes: _durationMinutes,
              dueDate: _dueDate,
              dueDateError: _dueDateError,
              marksToCut: _marksToCut,
              limitQuestionsTo: _limitQuestionsTo,
              showAnswers: _showAnswers,
              shuffleQuestions: _shuffleQuestions,
              enableNegativeMarking: _enableNegativeMarking,
              isLoading: isLoading,
              isEditing: _isEditing,
              onPassingPercentageChanged: (v) =>
                  setState(() => _passingPercentage = v),
              onMaxAttemptsChanged: (v) => setState(() => _maxAttempts = v),
              onLimitQuestionsToChanged: (v) =>
                  setState(() => _limitQuestionsTo = v),
              onMarksToCutChanged: (v) => setState(() => _marksToCut = v),
              onPickDueDate: () => _pickDueDate(context),
              onPickDuration: () => _pickDuration(context),
              onShowAnswersChanged: (v) => setState(() => _showAnswers = v),
              onShuffleQuestionsChanged: (v) =>
                  setState(() => _shuffleQuestions = v),
              onNegativeMarkingChanged: (v) =>
                  setState(() => _enableNegativeMarking = v),
              onSubmit: () => _submit(context),
            );
          },
        ),
      ),
    ),
  );
}
