import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  String get token => _prefs.getString('token') ?? '';
  String get userId => _prefs.getString('userId') ?? '';
  String get userName => _prefs.getString('userName') ?? '';
  String get userType => _prefs.getString('userType') ?? '';
  String get userTypeName => _prefs.getString('userTypeName') ?? '';
  String get branchId => _prefs.getString('branchId') ?? '';
  String get branchName => _prefs.getString('branchName') ?? '';
  String get departmentId => _prefs.getString('departmentId') ?? '';
  String get departmentName => _prefs.getString('departmentName') ?? '';
  bool get isLoggedIn => _prefs.getBool('IsLoggedIn') ?? false;

  String get companyBaseUrl => _prefs.getString('company_base_url') ?? '';
  String get companyCode => _prefs.getString('company_code') ?? '';

  String? getString(String key) => _prefs.getString(key);
  bool? getBool(String key) => _prefs.getBool(key);
  int? getInt(String key) => _prefs.getInt(key);

  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);
  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);
  Future<bool> setInt(String key, int value) => _prefs.setInt(key, value);
  Future<bool> remove(String key) => _prefs.remove(key);

  Future<void> clearPreservingAttendanceAndBranding() async {
    final uid = _prefs.getString('userId');
    bool? isCheckedIn;
    String? checkInDate;
    String? checkInTime;
    int? attendanceId;

    if (uid != null) {
      isCheckedIn = _prefs.getBool('is_checked_in_$uid');
      checkInDate = _prefs.getString('check_in_date_$uid');
      checkInTime = _prefs.getString('check_in_time_$uid');
      attendanceId = _prefs.getInt('attendance_id_$uid');
    }

    final cachedLogo = _prefs.getString('cached_company_logo');
    final cachedTitle = _prefs.getString('cached_company_title');

    await _prefs.clear();

    if (uid != null) {
      if (isCheckedIn != null) {
        await _prefs.setBool('is_checked_in_$uid', isCheckedIn);
      }
      if (checkInDate != null) {
        await _prefs.setString('check_in_date_$uid', checkInDate);
      }
      if (checkInTime != null) {
        await _prefs.setString('check_in_time_$uid', checkInTime);
      }
      if (attendanceId != null) {
        await _prefs.setInt('attendance_id_$uid', attendanceId);
      }
    }

    if (cachedLogo != null) {
      await _prefs.setString('cached_company_logo', cachedLogo);
    }
    if (cachedTitle != null) {
      await _prefs.setString('cached_company_title', cachedTitle);
    }
  }
}
