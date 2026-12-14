import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/localization_extension.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../cubit/quiz_details_cubit.dart';
import '../cubit/quiz_details_state.dart';
import '../widgets/common/quiz_read_only_tabs.dart';

class QuizSettingsScreen extends StatefulWidget {
  const QuizSettingsScreen({super.key});

  @override
  State<QuizSettingsScreen> createState() => _QuizSettingsScreenState();
}

class _QuizSettingsScreenState extends State<QuizSettingsScreen> {
  bool _wasUpdating = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(color: Theme.of(context).colorScheme.primary),
      title: Text(context.l10n.quizTabSettings),
    ),
    body: BlocConsumer<QuizDetailsCubit, QuizDetailsState>(
      listener: (context, state) {
        if (_wasUpdating && !state.isUpdating) {
          if (state.mutationError != null) {
            AppSnackBar.showError(context, state.mutationError!);
          } else {
            AppSnackBar.showSuccess(context, context.l10n.quizSavedSuccess);
            Navigator.pop(context);
          }
        }
        _wasUpdating = state.isUpdating;
      },
      builder: (context, state) {
        final quiz = state.quiz;
        if (quiz == null) return const SizedBox.shrink();

        return Column(
          children: [
            if (state.isUpdating)
              LinearProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
              ),
            Expanded(child: QuizSettingsTab(quiz: quiz)),
          ],
        );
      },
    ),
  );
}
