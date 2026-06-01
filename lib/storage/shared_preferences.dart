
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';


class MySharedPreferences {
  static final MySharedPreferences _instance = MySharedPreferences._internal();
  late SharedPreferences _prefs;

  factory MySharedPreferences() {
    return _instance;
  }

  MySharedPreferences._internal();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<bool> saveString(String key, String value) {
    return _prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    return _prefs.getString(key);
  }

  void deleteData(String key) {
    _prefs.remove(key);
  }

  Future<void> removeAll() async{
    _prefs.clear();
  }

  // Future<LoginResponse?> getUserDetail() async {
  //   var data =await getString(MyEnumConstants.USER_DETAILS.toString());
  //   if(data==null) {
  //     return null;
  //   }
  //   return LoginResponse.fromJson(jsonDecode(data.toString()));
  // }
  // Future<void> saveUserDetail(LoginResponse data) async {
  //   bool isSaved=await saveString(MyEnumConstants.USER_DETAILS.toString(), jsonEncode(data.toJson()));
  //   print("LOGG"+" userDetails while saving:"+ jsonEncode(data));
  //   print("LOGG"+ " isSaved: "+ isSaved.toString());
  // }
   Future<void> saveAsLoggedIn(){
    return saveString(MyEnumConstants.IS_LOGGED_IN.toString(), "true");
   }
  Future<String?> isLoggedIn(){
    return getString(MyEnumConstants.IS_LOGGED_IN.toString());
  }


}