part of 'quiz_models.dart';

enum ApiQuestionType {
  @JsonValue('Choices')
  choices('Choices'),
  @JsonValue('User Input')
  userInput('User Input'),
  @JsonValue('Open Ended')
  openEnded('Open Ended'),
  @JsonValue('File Upload')
  fileUpload('File Upload');

  const ApiQuestionType(this.value);
  final String value;

  bool get isManualGraded =>
      this == ApiQuestionType.openEnded || this == ApiQuestionType.fileUpload;
}
