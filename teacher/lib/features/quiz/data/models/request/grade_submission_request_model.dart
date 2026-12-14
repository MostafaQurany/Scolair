/// Strongly-typed request model for grading student quiz submissions.
class GradeSubmissionRequestModel {
  const GradeSubmissionRequestModel({
    required this.submissionName,
    required this.questionMarks,
  });

  final String submissionName;
  final Map<String, double> questionMarks;

  Map<String, dynamic> toJson() => {
    'submission': submissionName,
    'question_marks': questionMarks,
  };
}
