import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:orison/src/models/signin_response.dart';
import 'package:orison/src/models/user.dart';
import 'package:orison/src/resources/repository.dart';
import 'package:validators/validators.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  final Repository _repository = Repository();

  void validateInputFields({String? email, String? password}) async {
    emit(LoginBusy());
    if (validateFields(email: email, password: password)) {
      try {
        _repository.saveAccessToken('');
        SignInResponse response = await _repository.signIn(
          email: email,
          password: password,
        );
        if (response.status == 1) {
          await _repository.saveUser(response.user!);
          emit(LoginSuccess(response.user!));
        } else {
          emit(LoginError('Login failed!'));
        }
      } catch (e) {
        emit(LoginError('Failed to connect'));
      }
    } else {
      emit(LoginValidationError());
    }
  }

  bool validateFields({String? email, String? password}) {
    if ((email ?? '').isEmpty || !isEmail(email ?? '')) return false;
    if ((password ?? '').isEmpty) return false;
    return true;
  }
}
