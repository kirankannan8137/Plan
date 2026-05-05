import 'package:shared_preferences/shared_preferences.dart';

class SharedPreference {
  Future<void> saveOnboardStatus() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setBool('onboardStatus', true);
  }

  Future<bool> getOnboardStatus() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getBool('onboardStatus') ?? false;
  }
}
