import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  Future<void>saveUser(String userName, String? userFoto)async{
    final key = await SharedPreferences.getInstance();
    await key.setString("user_name", userName);
    await key.setString("user_photo", userFoto ?? "");
    await key.setBool("is_first_launch", true);
    await key.setInt("created_at", DateTime.now().millisecondsSinceEpoch);
  }
}