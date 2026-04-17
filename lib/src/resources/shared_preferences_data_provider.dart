import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesDataProvider {
  static const String TOKEN = 'authorization_token';
  static const String USER_ID = 'user_id';
  static const String USER_NAME = 'user_name';
  static const String USER_MAIL = 'user_mail';

  Future<bool> saveAccessToken({required String? accessToken}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (accessToken == null) {
      await prefs.remove(TOKEN);
    } else {
      await prefs.setString(TOKEN, accessToken);
    }
    return true;
  }

  Future<String> getAccessToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(TOKEN) ?? '';
  }

  Future<bool> saveUserId(int? id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove(USER_ID);
    } else {
      await prefs.setInt(USER_ID, id);
    }
    return true;
  }

  Future<int> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt(USER_ID) ?? 0;
  }

  Future<bool> saveUserName(String? name) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (name == null) {
      await prefs.remove(USER_NAME);
    } else {
      await prefs.setString(USER_NAME, name);
    }
    return true;
  }

  Future<String> getUserName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(USER_NAME) ?? '';
  }

  Future<bool> saveUserMail(String? mail) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (mail == null) {
      await prefs.remove(USER_MAIL);
    } else {
      await prefs.setString(USER_MAIL, mail);
    }
    return true;
  }

  Future<String> getUserMail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(USER_MAIL) ?? '';
  }
}
