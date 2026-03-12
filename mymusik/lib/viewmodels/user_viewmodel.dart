import 'package:flutter/material.dart';
import 'package:mymusik/database/database_service.dart';
import 'package:mymusik/models/user.dart';
import 'package:mymusik/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserViewmodel extends ChangeNotifier {
  final UserService userService = UserService();
  final DatabaseService databaseService = DatabaseService();
  bool isLoading = false;
  String? message;
  User? user;

  Future<void> saveUser(String name, String? userProfile) async {
    isLoading = true;
    notifyListeners();
    userService.saveUser(name, userProfile);
    isLoading = false;
    notifyListeners();
  }

  Future<void> getUser() async {
    isLoading = true;
    notifyListeners();
    final key = await SharedPreferences.getInstance();
    user = User(
        name: key.getString("user_name") ?? "",
        userProfile: key.getString("user_photo"),
        createAt: key.getInt("created_at") ?? 0,
        playedCount: await databaseService.playedCount());
    isLoading = false;
    notifyListeners();
  }

  void playCount(){
    user?.playedCount += 1;
    notifyListeners();
  }
}
