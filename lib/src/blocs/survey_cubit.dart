import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:orison/src/models/submit_response.dart';
import 'package:orison/src/models/survey_response.dart';
import 'package:orison/src/resources/repository.dart';

part 'survey_state.dart';

class SurveyCubit extends Cubit<SurveyState> {
  SurveyCubit() : super(SurveyInitial());

  final Repository _repository = Repository();

  Future<void> getSurveyWithQuestions(int id) async {
    emit(SurveyBusy());
    try {
      SurveyResponse? response = await _repository.getSurveyWithQuestions(id);
      if (response != null) {
        emit(SurveySuccess(response));
      } else {
        emit(SurveyError());
      }
    } catch (_) {
      emit(SurveyError());
    }
  }

  Future<void> updateQuestion(int id, Questions question) async {
    await _repository.updateQuestion(id, question);
  }

  Future<void> validateSurvey(int id) async {
    emit(SurveyValidationBusy());
    try {
      bool valid = true;
      SurveyResponse? response = await _repository.getSurveyWithQuestions(id);
      if (response == null) {
        emit(SurveyValidationError(null, "Survey not found"));
        return;
      }
      final questions = response.questions ?? [];
      for (int index = 0; index < questions.length; index++) {
        if (questions[index].visible == true) {
          final answers = questions[index].answers ?? [];
          if (answers.isNotEmpty) {
            final options = questions[index].options ?? [];
            for (var answer in answers) {
              AnsOptions option =
                  options.firstWhere((element) => element.id == answer.id);
              if (option.photoRequired == 1 && answer.images == null) {
                emit(SurveyValidationError(index,
                    "${questions[index].questionId}, for option '${option.option}' photo is required."));
                valid = false;
                break;
              }
              if (option.commentRequired == 1 && (answer.comment == "")) {
                emit(SurveyValidationError(index,
                    "${questions[index].questionId}, for option '${option.option}' comment is required."));
                valid = false;
                break;
              }
            }
          } else {
            emit(SurveyValidationError(index,
                "${questions[index].questionId} is unanswered. all the questions should be answered."));
            valid = false;
            break;
          }
        }
      }
      if (valid) emit(SurveyValidationSuccess(response));
    } catch (_) {
      print(_.toString());
      emit(SurveyValidationError(null, "Something went wrong!"));
    }
  }

  Future<void> submitSurvey(int id) async {
    emit(SurveySubmitBusy());
    try {
      bool success = true;
      SurveyResponse? response =
          await _repository.getSurveyWithQuestionsForSubmit(id);
      if (response == null) {
        emit(SurveySubmitError());
        return;
      }
      final questions = response.questions ?? [];
      if (questions.isNotEmpty) {
        for (int index = 0; index < questions.length; index++) {
          SubmitResponse responseSubmit = await _repository.submitAnswer(
              surveyId: id,
              question: questions[index],
              onProgress: (progress) {
                emitUploadProgress(
                    progress: progress,
                    total: questions.length,
                    current: index);
              });
          if (responseSubmit.status ?? false) {
            _repository.updateQuestionSubmitted(id, questions[index]);
          } else {
            emit(SurveySubmitError());
            success = false;
            break;
          }
        }
        if (success) {
          SubmitResponse responseComplete =
              await _repository.completeSurvey(surveyId: id);
          if (responseComplete.status ?? false) {
            await _repository.deleteSurvey(id);
            emit(SurveySubmitSuccess());
          } else {
            emit(SurveySubmitError());
          }
        }
      } else {
        SubmitResponse responseComplete =
            await _repository.completeSurvey(surveyId: id);
        if (responseComplete.status ?? false) {
          await _repository.deleteSurvey(id);
          emit(SurveySubmitSuccess());
        } else {
          emit(SurveySubmitError());
        }
      }
    } catch (_) {
      print(_.toString());
      emit(SurveySubmitError());
    }
  }

  void emitUploadProgress({int? progress, int? current, int? total}) {
    emit(SurveySubmitBusyProgress(
        progress: progress ?? 0, current: current ?? 0, total: total ?? 0));
  }

  Future<void> calculatePoints(SurveyResponse response) async {
    final questions = response.questions ?? [];
    int total = questions
        .map<int>((m) => m.visible == true
            ? (m.options ?? [])
                .map<int>((o) => o.points ?? 0)
                .fold(0, (a, b) => a > b ? a : b)
            : 0)
        .fold(0, (a, b) => a + b);

    int earned = questions
        .map<int>((m) => (m.answers?.isNotEmpty ?? false)
            ? (m.answers ?? [])
                .map<int>((e) => (m.visible == true ? (e.points ?? 0) : 0))
                .fold(0, (c, d) => c + d)
            : 0)
        .fold(0, (a, b) => a + b);

    emit(SurveyPointsUpdated(total: total, earned: earned));
  }

  Future<void> incrementPoints(int total, int earned, int value) async {
    // print("increment" + value.toString());
    emit(SurveyPointsUpdated(total: total, earned: earned + value));
  }

  Future<void> decrementPoints(int total, int earned, int value) async {
    // print("decrement" + value.toString());
    emit(SurveyPointsUpdated(total: total, earned: (earned - value)));
  }

  Future<void> decrementAndIncrementPoints(
      int total, int earned, SurveyResponse survey) async {
    // print("update" + ((earned - dec) + inc).toString());

    final questions = survey.questions ?? [];
    total = questions
        .map<int>((m) => m.visible == true
            ? (m.options ?? [])
                .map<int>((o) => o.points ?? 0)
                .fold(0, (a, b) => a > b ? a : b)
            : 0)
        .fold(0, (a, b) => a + b);

    earned = questions
        .map<int>((m) => (m.answers?.isNotEmpty ?? false)
            ? (m.answers ?? [])
                .map<int>((e) => (m.visible == true ? (e.points ?? 0) : 0))
                .fold(0, (c, d) => c + d)
            : 0)
        .fold(0, (a, b) => a + b);

    emit(SurveyPointsUpdated(total: total, earned: earned));
  }
}
