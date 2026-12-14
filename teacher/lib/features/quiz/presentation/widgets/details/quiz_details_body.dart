import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'package:scolair_teacher/core/constants/app_route_names.dart';
import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/core/widgets/app_snack_bar.dart';
import 'package:scolair_teacher/features/quiz/presentation/cubit/quiz_details_cubit.dart';
import 'package:scolair_teacher/features/quiz/presentation/cubit/quiz_details_state.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/common/quiz_state_widgets.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/details/add_to_lesson_sheet.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/details/quiz_info_card.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/details/quiz_questions_nav_card.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/details/quiz_submissions_nav_card.dart';

class QuizDetailsBody extends StatelessWidget {
  const QuizDetailsBody({required this.quizName, super.key});

  final String quizName;

  void _openSettings(BuildContext context, QuizDetailsCubit cubit) {
    Navigator.pushNamed(context, AppRouteNames.quizSettings, arguments: cubit);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuizDetailsCubit, QuizDetailsState>(
      listenWhen: (previous, current) =>
          previous.mutationError != current.mutationError,
      listener: (context, state) {
        final mutationError = state.mutationError;
        if (mutationError != null) {
          AppSnackBar.showError(context, mutationError);
        }
      },
      builder: (context, state) {
        if (state.isLoading) {
          return const QuizQuestionsShimmer();
        }

        final errorMessage = state.errorMessage;
        if (errorMessage != null) {
          return QuizErrorState(
            message: errorMessage,
            onRetry: () => context.read<QuizDetailsCubit>().loadQuiz(quizName),
          );
        }

        final quiz = state.quiz;
        if (quiz == null) return const SizedBox.shrink();

        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final cubit = context.read<QuizDetailsCubit>();

        return RefreshIndicator(
          onRefresh: () => cubit.loadQuiz(quizName),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
                surfaceTintColor: Colors.transparent,
                leading: BackButton(color: colorScheme.primary),
                title: Text(
                  quiz.title,
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      Icons.settings,
                      color: colorScheme.onSurface,
                      size: 22.r,
                    ),
                    onPressed: () => _openSettings(context, cubit),
                    tooltip: context.l10n.quizTabSettings,
                  ),
                  SizedBox(width: 8.w),
                ],
              ),
              SliverPadding(
                padding: EdgeInsets.all(16.r),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    QuizInfoCard(quiz: quiz),
                    SizedBox(height: 16.h),
                    FilledButton.icon(
                      onPressed: () => AddToLessonSheet.show(context, quizName),
                      icon: const Icon(Icons.playlist_add),
                      label: Text(context.l10n.addToLessonTitle),
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    QuizQuestionsNavCard(cubit: cubit, quiz: quiz),
                    SizedBox(height: 12.h),
                    QuizSubmissionsNavCard(quiz: quiz),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
