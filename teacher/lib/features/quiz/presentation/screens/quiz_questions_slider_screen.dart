import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/constants/app_route_names.dart';
import '../../../../core/localization/localization_extension.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../question/presentation/screens/question_bank_screen.dart';
import '../../data/mappers/question_model_mapper.dart';
import '../../data/models/draft_question_model.dart';
import '../../data/models/quiz_models.dart';
import '../cubit/quiz_details_cubit.dart';
import '../cubit/quiz_details_state.dart';
import '../widgets/forms/question_form_body.dart';
import '../widgets/slider/quiz_slider_app_bar.dart';
import '../widgets/slider/quiz_slider_body.dart';
import '../widgets/slider/quiz_slider_bottom_bar.dart';
import '../widgets/slider/quiz_slider_delete_dialog.dart';
import '../widgets/slider/quiz_slider_draft_helper.dart';
import 'package:scolair_teacher/features/homework/presentation/widgets/forms/marks_assignment_dialog.dart';

class QuizQuestionsSliderScreenArgs {
  const QuizQuestionsSliderScreenArgs({
    required this.cubit,
    required this.quiz,
    required this.initialIndex,
  });

  final QuizDetailsCubit cubit;
  final QuizModel quiz;
  final int initialIndex;
}

class QuizQuestionsSliderScreen extends StatefulWidget {
  const QuizQuestionsSliderScreen({
    required this.quiz,
    required this.initialIndex,
    super.key,
  });

  final QuizModel quiz;
  final int initialIndex;

  @override
  State<QuizQuestionsSliderScreen> createState() =>
      _QuizQuestionsSliderScreenState();
}

class _QuizQuestionsSliderScreenState extends State<QuizQuestionsSliderScreen> {
  late final PageController _pageController;
  late int _currentIndex;
  late List<GlobalKey<QuestionFormBodyState>> _formKeys;
  late final List<DraftQuestion> _drafts;
  final Set<String> _pendingDeletions = {};
  bool _wasBatchSaving = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _drafts = QuizSliderDraftHelper.initDrafts(widget.quiz);
    _initFormKeys();
  }

  void _initFormKeys() {
    _formKeys = List.generate(
      _drafts.length,
      (_) => GlobalKey<QuestionFormBodyState>(),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _saveCurrentQuestionLocally() {
    if (_currentIndex >= _formKeys.length) return;
    final state = _formKeys[_currentIndex].currentState;
    if (state == null) return;
    state.saveToDraft();
    final data = state.getFormData();
    if (data != null) {
      _drafts[_currentIndex].inlineData = data;
      _drafts[_currentIndex].inlineQuestionRequest = state.getFormRequest();
      _drafts[_currentIndex].marks = state.getMarks();
    }
  }

  bool _hasPendingChanges() {
    return _pendingDeletions.isNotEmpty ||
        _drafts.any((d) => d.toPayload() != null || d.toMarksPayload() != null);
  }

  void _onNext() {
    FocusScope.of(context).unfocus();
    _saveCurrentQuestionLocally();
    if (_currentIndex < _drafts.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onPrev() {
    FocusScope.of(context).unfocus();
    _saveCurrentQuestionLocally();
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _addNewDraft() {
    FocusScope.of(context).unfocus();
    _saveCurrentQuestionLocally();
    setState(() {
      _drafts.add(DraftQuestion());
      _formKeys.add(GlobalKey<QuestionFormBodyState>());
      _currentIndex = _drafts.length - 1;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(_currentIndex);
      }
    });
  }

  Future<void> _pickFromBank() async {
    FocusScope.of(context).unfocus();
    _saveCurrentQuestionLocally();

    final blockedTypes = QuizSliderDraftHelper.getBlockedBankTypes(widget.quiz);
    final blockedNames = _drafts
        .map((d) => d.existingQuizQuestionId ?? d.sourceBankQuestionName)
        .whereType<String>()
        .toSet();

    final selectedQuestions =
        (await Navigator.pushNamed(
              context,
              AppRouteNames.questionBank,
              arguments: QuestionBankScreenArgs(
                blockedTypes: blockedTypes,
                blockedQuestionNames: blockedNames,
              ),
            ))
            as List<QuestionModel>?;

    if (selectedQuestions != null && selectedQuestions.isNotEmpty && mounted) {
      final results = await showDialog<List<MarksAssignmentResult>>(
        context: context,
        builder: (_) =>
            MarksAssignmentDialog(selectedQuestions: selectedQuestions),
      );

      if (results != null && results.isNotEmpty && mounted) {
        setState(() {
          final currentDraft = _currentIndex < _drafts.length
              ? _drafts[_currentIndex]
              : null;
          var startIdx = 0;

          if (currentDraft != null && currentDraft.isEmptyDraft) {
            _drafts[_currentIndex] = DraftQuestion(
              existingQuizQuestionId: currentDraft.existingQuizQuestionId,
              originalData: currentDraft.originalData,
              sourceBankQuestionName: results.first.question.name,
              bankData: results.first.question,
              marks: results.first.marks,
              initialMarks: results.first.marks,
            );
            _formKeys[_currentIndex] = GlobalKey<QuestionFormBodyState>();
            startIdx = 1;
          }

          for (var i = startIdx; i < results.length; i++) {
            final res = results[i];
            _drafts.add(
              DraftQuestion(
                sourceBankQuestionName: res.question.name,
                bankData: res.question,
                marks: res.marks,
                initialMarks: res.marks,
              ),
            );
            _formKeys.add(GlobalKey<QuestionFormBodyState>());
          }
          _currentIndex = _drafts.length - 1;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients) {
            _pageController.jumpToPage(_currentIndex);
          }
        });
        AppSnackBar.showSuccess(
          context,
          context.l10n.questionsAddedFromBank(results.length),
        );
      }
    }
  }

  void _performDelete() {
    final draft = _drafts[_currentIndex];
    if (draft.existingQuizQuestionId != null) {
      _pendingDeletions.add(draft.existingQuizQuestionId!);
    }

    setState(() {
      _drafts.removeAt(_currentIndex);
      if (_drafts.isEmpty) {
        _drafts.add(DraftQuestion());
        _currentIndex = 0;
      } else if (_currentIndex >= _drafts.length) {
        _currentIndex = _drafts.length - 1;
      }
      _initFormKeys();
      _pageController.jumpToPage(_currentIndex);
    });
  }

  void _onDone() {
    FocusScope.of(context).unfocus();

    // Validate & save current slide
    if (_currentIndex < _formKeys.length) {
      final currentState = _formKeys[_currentIndex].currentState;
      if (currentState != null) {
        if (!currentState.validateAndSave()) return;
        final data = currentState.getFormData();
        if (data != null) {
          _drafts[_currentIndex].inlineData = data;
          _drafts[_currentIndex].inlineQuestionRequest = currentState
              .getFormRequest();
          _drafts[_currentIndex].marks = currentState.getMarks();
        }
      }
    }

    final additions = <Map<String, dynamic>>[];
    final marksUpdates = <Map<String, dynamic>>[];
    final deletions = Set<String>.from(_pendingDeletions);

    int newCount = 0;
    int editCount = 0;

    for (var i = 0; i < _drafts.length; i++) {
      final draft = _drafts[i];
      if (draft.isEmptyDraft) continue;

      if (draft.inlineData == null &&
          draft.bankData == null &&
          draft.originalData == null) {
        AppSnackBar.showError(
          context,
          context.l10n.pleaseCompleteQuestion(i + 1),
        );
        setState(() => _currentIndex = i);
        _pageController.jumpToPage(i);
        return;
      }

      final payload = draft.toPayload();
      if (payload != null) {
        additions.add(payload);
        if (draft.existingQuizQuestionId != null) {
          deletions.add(draft.existingQuizQuestionId!);
          editCount++;
        } else {
          newCount++;
        }
      } else if (draft.existingQuizQuestionId != null) {
        final marksPayload = draft.toMarksPayload();
        if (marksPayload != null) {
          marksUpdates.add(marksPayload);
        }
        deletions.remove(draft.existingQuizQuestionId);
      }
    }

    if (additions.isEmpty && deletions.isEmpty && marksUpdates.isEmpty) {
      AppSnackBar.showSuccess(context, context.l10n.quizSavedSuccess);
      Navigator.pop(context);
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.confirm),
        content: Text(
          context.l10n.questionsChangesConfirm(
            marksUpdates.length,
            additions.length,
            deletions.length,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<QuizDetailsCubit>().saveQuizQuestions(
                additions,
                deletions,
                marksUpdates: marksUpdates,
                addCount: newCount,
                editCount: editCount,
              );
            },
            child: Text(context.l10n.confirm),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasPendingChanges(),
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(context.l10n.confirm),
            content: Text(context.l10n.unsavedChangesDiscard),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(context.l10n.discard),
              ),
            ],
          ),
        );
        if ((confirm ?? false) && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: BlocConsumer<QuizDetailsCubit, QuizDetailsState>(
        listener: (context, state) {
          if (_wasBatchSaving && !state.isBatchSaving) {
            if (state.batchErrors.isNotEmpty) {
              AppSnackBar.showError(
                context,
                context.l10n.quizUpdatedWithErrors(state.batchErrors.length),
              );
            } else if (state.mutationError != null) {
              AppSnackBar.showError(context, state.mutationError!);
            } else {
              AppSnackBar.showSuccess(context, context.l10n.quizSavedSuccess);
            }
            Navigator.pop(context);
          }
          _wasBatchSaving = state.isBatchSaving;
        },
        builder: (context, state) {
          return Stack(
            children: [
              Scaffold(
                appBar: SliderAppBar(
                  currentIndex: _currentIndex,
                  total: _drafts.length,
                  onDelete: () =>
                      QuizSliderDeleteDialog.show(context, _performDelete),
                  onBank: _pickFromBank,
                ),
                body: SliderBody(
                  pageController: _pageController,
                  onPageChanged: (idx) {
                    _saveCurrentQuestionLocally();
                    setState(() => _currentIndex = idx);
                  },
                  drafts: _drafts,
                  formKeys: _formKeys,
                  buildInitialQuestion: (idx) =>
                      QuestionModelMapper.buildInitialQuestion(_drafts[idx]),
                ),
                bottomNavigationBar: SliderBottomBar(
                  currentIndex: _currentIndex,
                  isLastSlide: _currentIndex == _drafts.length - 1,
                  onBack: _onPrev,
                  onNext: _onNext,
                  onAddNew: _addNewDraft,
                  onDone: _onDone,
                ),
              ),
              if (state.isBatchSaving)
                ColoredBox(
                  color: Colors.black54,
                  child: Center(
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(24.r),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              value: state.batchTotal > 0
                                  ? state.batchProgress / state.batchTotal
                                  : null,
                              strokeWidth: 3.w,
                            ),
                            SizedBox(height: 20.h),
                            Text(
                              context.l10n.savingQuiz,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            if (state.batchAddCount > 0 ||
                                state.batchEditCount > 0 ||
                                state.batchDeleteCount > 0) ...[
                              SizedBox(height: 16.h),
                              if (state.batchAddCount > 0)
                                _StatRow(
                                  icon: Icons.add_circle_outline,
                                  color: Colors.green,
                                  label: 'Saving',
                                  count: state.batchAddCount,
                                ),
                              if (state.batchEditCount > 0)
                                _StatRow(
                                  icon: Icons.edit_outlined,
                                  color: Colors.blue,
                                  label: 'Editing',
                                  count: state.batchEditCount,
                                ),
                              if (state.batchDeleteCount > 0)
                                _StatRow(
                                  icon: Icons.delete_outline,
                                  color: Colors.red,
                                  label: 'Deleting',
                                  count: state.batchDeleteCount,
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18.r, color: color),
          SizedBox(width: 12.w),
          Text(
            '$label $count',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
