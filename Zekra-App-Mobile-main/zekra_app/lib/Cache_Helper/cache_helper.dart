/// @author Abdelaziz Salah.
/// @date 31/7/2024
/// @description This control the cache of the app
library;
import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static late SharedPreferences sharedPreferences;

  static init() async {
    print('CacheHelper init called');
    sharedPreferences = await SharedPreferences.getInstance();
  }

  static Future<dynamic> putData(
      {required String key, required dynamic value}) async {
    if (value is String) {
      return await sharedPreferences.setString(key, value);
    } else if (value is int) {
      return await sharedPreferences.setInt(key, value);
    } else if (value is bool) {
      return await sharedPreferences.setBool(key, value);
    } else if (value is double) {
      return await sharedPreferences.setDouble(key, value);
    } 
    // else if (value is UserData) {
    //   return await sharedPreferences.setString(key, value.toJson().toString());
    // }
  }

  static dynamic getData({required String key}) {
    return sharedPreferences.get(key);
  }

  static dynamic removeData({required key}) {
    return sharedPreferences.remove(key);
  }
}
