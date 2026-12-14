import 'package:flutter/material.dart';

import '../../../../core/localization/localization_extension.dart';
import '../widgets/submissions/quiz_submissions_view.dart';

class QuizSubmissionsScreen extends StatelessWidget {
  const QuizSubmissionsScreen({required this.quizName, super.key});

  final String quizName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(color: Theme.of(context).colorScheme.primary),
        title: Text(context.l10n.quizSubmissionsTitle),
      ),
      body: QuizSubmissionsView(quizName: quizName),
    );
  }
}
