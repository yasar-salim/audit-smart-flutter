import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orison/src/blocs/survey_cubit.dart';
import 'package:orison/src/models/survey_response.dart';
import 'package:orison/src/utils/app_config.dart';
import 'package:orison/src/widgets/custom_checkbox.dart';
import 'package:orison/src/widgets/image_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuestionMultiple extends StatefulWidget {
  final SurveyResponse? survey;
  final Questions? question;
  final int? surveyId;
  final void Function(List, List<AnsOptions>)? onOptionClick;

  const QuestionMultiple(
      {Key? key, this.survey, this.question, this.surveyId, this.onOptionClick})
      : super(key: key);

  @override
  _QuestionMultipleState createState() => _QuestionMultipleState();
}

class _QuestionMultipleState extends State<QuestionMultiple> {
  var _selected;
  List<AnsOptions> _selectedOptions = [];

  List<TextEditingController> _textEditingControllers = [];

  late SurveyCubit _surveyCubit;
  int total = 0;
  int earned = 0;

  @override
  void initState() {
    _surveyCubit = BlocProvider.of<SurveyCubit>(context);
    for (var option in (widget.question?.options ?? [])) {
      _textEditingControllers.add(TextEditingController());
    }

    final answers = widget.question?.answers ?? [];
    if (answers.isNotEmpty) {
      final options = widget.question?.options ?? [];
      for (var answer in answers) {
        int index = options.indexWhere((element) => element.id == answer.id);
        if (index >= 0) {
          _selectedOptions.add(options[index]);
          _textEditingControllers[index].text = answer.comment ?? '';
        }
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(left: 25, right: 25, top: 20, bottom: 2),
        decoration: BoxDecoration(boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: Offset(0, 3),
              blurRadius: 30.0,
              spreadRadius: 1.0)
        ], borderRadius: BorderRadius.circular(15.0), color: Colors.white),
        child: BlocBuilder(
          bloc: _surveyCubit,
          builder: (context, state) {
            if (state is SurveyPointsUpdated) {
              // print('got points');
              total = state.total;
              earned = state.earned;
            }
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((widget.question?.category ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppConfig.hintTextColor, width: 1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.question!.category!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppConfig.hintTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  Text(
                    '${widget.question?.questionId}: ${widget.question?.question}',
                    style: TextStyle(
                      fontSize: 20.sp,
                      color: AppConfig.hintTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.left,
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                              onTap: () {
                                showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                          content: Text(
                                              '${widget.question?.guidelines}'),
                                        ));
                              },
                              child: Icon(
                                Icons.info_outline,
                                color: AppConfig.hintTextColor,
                              )),
                        ),
                  SizedBox(
                    height: 5,
                  ),
                  ListView.builder(
                    physics: NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: (widget.question?.options?.length ?? 0),
                    itemBuilder: (context, index) {
                      final opts = widget.question?.options ?? [];
                      final opt = opts[index];
                      final answers = widget.question?.answers ?? [];
                      final isSelected = _selectedOptions.any((it) => it.id == opt.id);
                      final selectedOpt = _selectedOptions.where((e) => e.id == opt.id).isNotEmpty
                          ? _selectedOptions.firstWhere((e) => e.id == opt.id)
                          : null;
                      final commentRequired = selectedOpt?.commentRequired == 1;
                      return Column(
                        children: [
                          CustomCheckbox(
                            onSelect: (value) {
                              setState(() { _selected = value; });
                              if (value) {
                                _selectedOptions.removeWhere((e) => e.id == opt.id);
                                _selectedOptions.add(opt);
                                widget.question?.answers?.removeWhere((e) => e.id == opt.id);
                                widget.question?.answers?.add(Answer(
                                    id: opt.id,
                                    comment: _textEditingControllers[index].text,
                                    images: null,
                                    points: opt.points));
                                _surveyCubit.incrementPoints(total, earned, opt.points ?? 0);
                              } else {
                                _selectedOptions.removeWhere((e) => e.id == opt.id);
                                widget.question?.answers?.removeWhere((e) => e.id == opt.id);
                                _surveyCubit.decrementPoints(total, earned, opt.points ?? 0);
                              }
                              widget.onOptionClick?.call(opts, _selectedOptions);
                              _saveQuestion();
                            },
                            isChecked: isSelected,
                            textFontSize: 18,
                            text: opt.option ?? '',
                          ),
                          if (isSelected) ...[
                            TextField(
                              controller: _textEditingControllers[index],
                              style: TextStyle(color: AppConfig.hintTextColor),
                              minLines: 3,
                              maxLines: 10,
                              onChanged: (s) {
                                widget.question?.answers
                                    ?.where((e) => e.id == opt.id)
                                    .forEach((e) => e.comment = _textEditingControllers[index].text);
                                _saveQuestion();
                              },
                              decoration: InputDecoration(
                                hintText: 'Comments',
                                hintStyle: TextStyle(color: AppConfig.hintTextColor, fontSize: 14.sp),
                                filled: true,
                                fillColor: AppConfig.textFieldFillColor,
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: commentRequired ? Colors.red : AppConfig.textFieldFillColor,
                                      width: 1),
                                  borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: commentRequired ? Colors.red : AppConfig.textFieldFillColor,
                                      width: 1),
                                  borderRadius: const BorderRadius.all(Radius.circular(15.0)),
                                ),
                              ),
                            ),
                            SizedBox(height: 15),
                            ImagePickerWidget(
                              enableGallery: widget.question?.gallery,
                              onSelect: (image) {
                                widget.question?.answers
                                    ?.where((e) => e.id == opt.id)
                                    .forEach((e) => e.images = image);
                                _saveQuestion();
                              },
                              selectedFile: answers.where((e) => e.id == opt.id).isNotEmpty
                                  ? answers.firstWhere((e) => e.id == opt.id).images
                                  : null,
                              isRequired: selectedOpt?.photoRequired == 1,
                            ),
                            SizedBox(height: 10),
                          ],
                        ],
                      );
                    },
                  ),
                  SizedBox(
                    height: 15,
                  ),
                ],
              ),
            );
          },
        ));
  }

  _saveQuestion() async {
    if (widget.surveyId != null && widget.question != null) {
      _surveyCubit.updateQuestion(widget.surveyId!, widget.question!);
    }
    if (widget.survey != null) {
      await _surveyCubit.decrementAndIncrementPoints(total, earned, widget.survey!);
    }
  }
}
