import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'package:scolair_teacher/core/localization/localization_extension.dart';
import 'package:scolair_teacher/core/widgets/app_cached_network_image.dart';
import 'package:scolair_teacher/core/widgets/app_snack_bar.dart';
import 'package:scolair_teacher/features/quiz/data/models/quiz_models.dart';
import 'package:scolair_teacher/features/quiz/data/models/request/save_question_request_model.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/interactive_stepper.dart';
import 'package:scolair_teacher/features/quiz/presentation/widgets/forms/question_form_sections.dart';

class QuestionFormBody extends StatefulWidget {
  const QuestionFormBody({
    this.initialQuestion,
    this.initialMarks = 1,
    super.key,
  });

  final QuestionModel? initialQuestion;
  final int initialMarks;

  @override
  State<QuestionFormBody> createState() => QuestionFormBodyState();
}

class QuestionFormBodyState extends State<QuestionFormBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _questionController;
  late final TextEditingController _option1Controller;
  late final TextEditingController _option2Controller;
  late final TextEditingController _option3Controller;
  late final TextEditingController _option4Controller;
  late final TextEditingController _option5Controller;
  late final TextEditingController _explanation1Controller;
  late final TextEditingController _explanation2Controller;
  late final TextEditingController _explanation3Controller;
  late final TextEditingController _explanation4Controller;
  late final TextEditingController _explanation5Controller;
  late final TextEditingController _possibility1Controller;
  late final TextEditingController _possibility2Controller;
  late final TextEditingController _possibility3Controller;
  late final TextEditingController _possibility4Controller;
  late final TextEditingController _possibility5Controller;
  int _marks = 1;
  ApiQuestionType _type = ApiQuestionType.choices;
  bool _multiple = false;
  List<int> _correctOptions = [1];
  File? _selectedImageFile;
  String? _existingAttachmentUrl;

  bool get isEditing => widget.initialQuestion != null;

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuestion;
    _questionController = TextEditingController(text: q?.question ?? '');
    _option1Controller = TextEditingController(text: q?.option1 ?? '');
    _option2Controller = TextEditingController(text: q?.option2 ?? '');
    _option3Controller = TextEditingController(text: q?.option3 ?? '');
    _option4Controller = TextEditingController(text: q?.option4 ?? '');
    _option5Controller = TextEditingController(text: q?.option5 ?? '');
    _explanation1Controller = TextEditingController(
      text: q?.explanation1 ?? '',
    );
    _explanation2Controller = TextEditingController(
      text: q?.explanation2 ?? '',
    );
    _explanation3Controller = TextEditingController(
      text: q?.explanation3 ?? '',
    );
    _explanation4Controller = TextEditingController(
      text: q?.explanation4 ?? '',
    );
    _explanation5Controller = TextEditingController(
      text: q?.explanation5 ?? '',
    );
    _possibility1Controller = TextEditingController(
      text: q?.possibility1 ?? '',
    );
    _possibility2Controller = TextEditingController(
      text: q?.possibility2 ?? '',
    );
    _possibility3Controller = TextEditingController(
      text: q?.possibility3 ?? '',
    );
    _possibility4Controller = TextEditingController(
      text: q?.possibility4 ?? '',
    );
    _possibility5Controller = TextEditingController(
      text: q?.possibility5 ?? '',
    );
    _marks = widget.initialMarks;
    _type = q?.type ?? ApiQuestionType.choices;
    _multiple = (q?.multiple ?? 0) == 1;
    _existingAttachmentUrl = q?.attachment;
    if (q != null) {
      _correctOptions = [];
      if (q.isCorrect1 == 1) _correctOptions.add(1);
      if (q.isCorrect2 == 1) _correctOptions.add(2);
      if (q.isCorrect3 == 1) _correctOptions.add(3);
      if (q.isCorrect4 == 1) _correctOptions.add(4);
      if (q.isCorrect5 == 1) _correctOptions.add(5);
      if (_correctOptions.isEmpty) _correctOptions = [1];
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _option1Controller.dispose();
    _option2Controller.dispose();
    _option3Controller.dispose();
    _option4Controller.dispose();
    _option5Controller.dispose();
    _explanation1Controller.dispose();
    _explanation2Controller.dispose();
    _explanation3Controller.dispose();
    _explanation4Controller.dispose();
    _explanation5Controller.dispose();
    _possibility1Controller.dispose();
    _possibility2Controller.dispose();
    _possibility3Controller.dispose();
    _possibility4Controller.dispose();
    _possibility5Controller.dispose();
    super.dispose();
  }

  void _toggleCorrect(int index) {
    setState(() {
      if (_multiple) {
        if (_correctOptions.contains(index)) {
          _correctOptions.remove(index);
        } else {
          _correctOptions.add(index);
        }
      } else {
        _correctOptions = [index];
      }
    });
  }

  SaveQuestionRequestModel? getFormRequest() {
    if (!_formKey.currentState!.validate()) return null;

    return SaveQuestionRequestModel(
      name: isEditing ? widget.initialQuestion?.name : null,
      question: _questionController.text.trim(),
      type: _type,
      marks: _marks,
      localAttachmentPath: _selectedImageFile?.path,
      attachmentUrl: _selectedImageFile == null ? _existingAttachmentUrl : null,
      option1: _option1Controller.text,
      option2: _option2Controller.text,
      option3: _option3Controller.text,
      option4: _option4Controller.text,
      option5: _option5Controller.text,
      correctOptions: List.from(_correctOptions),
      explanation1: _explanation1Controller.text,
      explanation2: _explanation2Controller.text,
      explanation3: _explanation3Controller.text,
      explanation4: _explanation4Controller.text,
      explanation5: _explanation5Controller.text,
      multiple: _multiple,
      possibility1: _possibility1Controller.text,
      possibility2: _possibility2Controller.text,
      possibility3: _possibility3Controller.text,
      possibility4: _possibility4Controller.text,
      possibility5: _possibility5Controller.text,
    );
  }

  Map<String, dynamic>? getFormData() => getFormRequest()?.toJson();

  bool validateAndSave() {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid) return false;

    if (_type == ApiQuestionType.choices) {
      final filledOptionsCount = [
        _option1Controller.text,
        _option2Controller.text,
        _option3Controller.text,
        _option4Controller.text,
        _option5Controller.text,
      ].where((opt) => opt.trim().isNotEmpty).length;

      if (filledOptionsCount < 2) {
        AppSnackBar.showError(context, context.l10n.minTwoOptionsRequired);
        return false;
      }
    }

    return true;
  }

  void saveToDraft() => _formKey.currentState?.save();

  int getMarks() => _marks;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  QuestionTypeSelector(
                    value: _type,
                    onChanged: (type) => setState(() => _type = type),
                  ),
                  SizedBox(height: 14.h),
                  NumberStepper<int>(
                    label: 'Question Marks',
                    value: _marks,
                    min: 1,
                    step: 1,
                    unit: 'pts',
                    quickOptions: const [1, 2, 3, 5, 10],
                    onChanged: (val) => setState(() => _marks = val),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverToBoxAdapter(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.questionTextLabel,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                      ),
                      SizedBox(height: 12.h),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.4,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              child: TextFormField(
                                controller: _questionController,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText: context.l10n.questionTextLabel,
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return context.l10n.questionTextRequired;
                                  }
                                  return null;
                                },
                              ),
                            ),
                            Divider(
                              height: 1,
                              color: colorScheme.outlineVariant.withValues(
                                alpha: 0.4,
                              ),
                            ),
                            if (_selectedImageFile != null ||
                                _existingAttachmentUrl != null)
                              Padding(
                                padding: EdgeInsets.all(8.r),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: _selectedImageFile != null
                                          ? Image.file(
                                              _selectedImageFile!,
                                              width: double.infinity,
                                              height: 150.h,
                                              fit: BoxFit.contain,
                                            )
                                          : AppCachedNetworkImage(
                                              imageUrl: _existingAttachmentUrl,
                                              width: double.infinity,
                                              height: 150.h,
                                              fit: BoxFit.contain,
                                            ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: CircleAvatar(
                                        radius: 14.r,
                                        backgroundColor: colorScheme.surface,
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          iconSize: 16.r,
                                          icon: Icon(
                                            Icons.close,
                                            color: colorScheme.error,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _selectedImageFile = null;
                                              _existingAttachmentUrl = null;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 4.w,
                                  vertical: 2.h,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () async {
                                      final result = await FilePicker.platform
                                          .pickFiles(type: FileType.image);
                                      if (result != null &&
                                          result.files.single.path != null) {
                                        setState(() {
                                          _selectedImageFile = File(
                                            result.files.single.path!,
                                          );
                                        });
                                      }
                                    },
                                    icon: const Icon(Icons.image_outlined),
                                    label: Text(
                                      context.l10n.questionAttachMedia,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.all(16.r),
            sliver: SliverMainAxisGroup(
              slivers: [
                if (_type == ApiQuestionType.choices) ...[
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            context.l10n.questionMultipleCorrect,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Allows multiple selections from the choices below',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                          value: _multiple,
                          onChanged: (v) => setState(() => _multiple = v),
                        ),
                        SizedBox(height: 12.h),
                      ],
                    ),
                  ),
                  SliverList.builder(
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      final optionIndex = index + 1;
                      final controller = switch (optionIndex) {
                        1 => _option1Controller,
                        2 => _option2Controller,
                        3 => _option3Controller,
                        4 => _option4Controller,
                        _ => _option5Controller,
                      };
                      final explanationController = switch (optionIndex) {
                        1 => _explanation1Controller,
                        2 => _explanation2Controller,
                        3 => _explanation3Controller,
                        4 => _explanation4Controller,
                        _ => _explanation5Controller,
                      };
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: OptionTile(
                          index: optionIndex,
                          controller: controller,
                          explanationController: explanationController,
                          isCorrect: _correctOptions.contains(optionIndex),
                          onToggle: () => _toggleCorrect(optionIndex),
                        ),
                      );
                    },
                  ),
                  //   SliverToBoxAdapter(
                  //     child: Padding(
                  //       padding: EdgeInsets.only(top: 4.h, bottom: 16.h),
                  //       child: SizedBox(
                  //         width: double.infinity,
                  //         height: 48.h,
                  //         child: OutlinedButton(
                  //           onPressed:
                  //               null, // Visually disabled to preserve 5 controllers logic
                  //           style: OutlinedButton.styleFrom(
                  //             side: BorderSide(color: colorScheme.outlineVariant),
                  //             shape: RoundedRectangleBorder(
                  //               borderRadius: BorderRadius.circular(8.r),
                  //             ),
                  //           ),
                  //           child: Row(
                  //             mainAxisAlignment: MainAxisAlignment.center,
                  //             children: [
                  //               const Icon(Icons.add),
                  //               SizedBox(width: 8.w),
                  //               const Text('Add another choice'),
                  //             ],
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                ] else if (_type == ApiQuestionType.userInput) ...[
                  SliverToBoxAdapter(
                    child: UserInputSection(
                      possibility1: _possibility1Controller,
                      possibility2: _possibility2Controller,
                      possibility3: _possibility3Controller,
                      possibility4: _possibility4Controller,
                      possibility5: _possibility5Controller,
                    ),
                  ),
                ] else if (_type == ApiQuestionType.openEnded) ...[
                  const SliverToBoxAdapter(child: OpenEndedHint()),
                ] else ...[
                  const SliverToBoxAdapter(child: FileUploadHint()),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
