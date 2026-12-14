import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';

/// Strongly-typed request model for creating or editing a question.
class SaveQuestionRequestModel {
  const SaveQuestionRequestModel({
    required this.question,
    required this.type,
    this.name,
    this.marks = 1,
    this.localAttachmentPath,
    this.attachmentUrl,
    this.option1,
    this.option2,
    this.option3,
    this.option4,
    this.option5,
    this.correctOptions = const [1],
    this.explanation1,
    this.explanation2,
    this.explanation3,
    this.explanation4,
    this.explanation5,
    this.multiple = false,
    this.possibility1,
    this.possibility2,
    this.possibility3,
    this.possibility4,
    this.possibility5,
  });

  final String? name;
  final String question;
  final ApiQuestionType type;
  final int marks;
  final String? localAttachmentPath;
  final String? attachmentUrl;
  final String? option1;
  final String? option2;
  final String? option3;
  final String? option4;
  final String? option5;
  final List<int> correctOptions;
  final String? explanation1;
  final String? explanation2;
  final String? explanation3;
  final String? explanation4;
  final String? explanation5;
  final bool multiple;
  final String? possibility1;
  final String? possibility2;
  final String? possibility3;
  final String? possibility4;
  final String? possibility5;

  Map<String, dynamic> toJson() {
    final body = <String, dynamic>{
      'question': question.trim(),
      'type': type.value,
      if (name != null) 'name': name,
      if (localAttachmentPath != null)
        'local_attachment_path': localAttachmentPath
      else if (attachmentUrl != null)
        'attachment': attachmentUrl,
    };

    if (type == ApiQuestionType.choices) {
      _addNonEmpty(body, 'option_1', option1);
      _addNonEmpty(body, 'option_2', option2);
      _addNonEmpty(body, 'option_3', option3);
      _addNonEmpty(body, 'option_4', option4);
      _addNonEmpty(body, 'option_5', option5);
      body['is_correct_1'] = correctOptions.contains(1) ? 1 : 0;
      body['is_correct_2'] = correctOptions.contains(2) ? 1 : 0;
      body['is_correct_3'] = correctOptions.contains(3) ? 1 : 0;
      body['is_correct_4'] = correctOptions.contains(4) ? 1 : 0;
      body['is_correct_5'] = correctOptions.contains(5) ? 1 : 0;
      _addNonEmpty(body, 'explanation_1', explanation1);
      _addNonEmpty(body, 'explanation_2', explanation2);
      _addNonEmpty(body, 'explanation_3', explanation3);
      _addNonEmpty(body, 'explanation_4', explanation4);
      _addNonEmpty(body, 'explanation_5', explanation5);
      if (multiple) body['multiple'] = 1;
    } else if (type == ApiQuestionType.userInput) {
      _addNonEmpty(body, 'possibility_1', possibility1);
      _addNonEmpty(body, 'possibility_2', possibility2);
      _addNonEmpty(body, 'possibility_3', possibility3);
      _addNonEmpty(body, 'possibility_4', possibility4);
      _addNonEmpty(body, 'possibility_5', possibility5);
    }
    return body;
  }

  static void _addNonEmpty(Map<String, dynamic> body, String key, String? val) {
    if (val != null) {
      final trimmed = val.trim();
      if (trimmed.isNotEmpty) body[key] = trimmed;
    }
  }
}
