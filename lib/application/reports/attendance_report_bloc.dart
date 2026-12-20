import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';

part 'attendance_report_bloc.freezed.dart';

@freezed
sealed class AttendanceReportEvent with _$AttendanceReportEvent {
  const factory AttendanceReportEvent.refresh() = _Refresh;
}

@freezed
abstract class AttendanceReportState with _$AttendanceReportState {
  const factory AttendanceReportState({
    @Default(0) int revision,
  }) = _AttendanceReportState;
}

class AttendanceReportBloc
    extends Bloc<AttendanceReportEvent, AttendanceReportState> {
  final ApiClient _apiClient;

  AttendanceReportBloc(this._apiClient)
      : super(const AttendanceReportState()) {
    on<_Refresh>((event, emit) {
      emit(state.copyWith(revision: state.revision + 1));
    });
  }

  void _notify() {
    if (!isClosed) {
      add(const AttendanceReportEvent.refresh());
    }
  }

  final TextEditingController assignToFollowUpController =
      TextEditingController();

  String _currentCheckInTime = '';
  String get currentCheckInTime => _currentCheckInTime;

  String _currentCheckOutTime = '';
  String get currentCheckOutTime => _currentCheckOutTime;

  bool _isCompletedToday = false;
  bool get isCompletedToday => _isCompletedToday;

  int _currentAttendanceDetailId = 0;

  String location = '';
  double latitude = 0.0;
  double longitude = 0.0;

  Future<void> getLocation({
    required BuildContext context,
    bool showLoading = true,
  }) async {
    try {
      if (showLoading) {
        await GlobalLoader.showLoader(context);
      }
      var locationStatus = await Permission.location.status;
      if (locationStatus.isDenied) {
        locationStatus = await Permission.location.request();
      }
      if (locationStatus.isGranted) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );
        latitude = pos.latitude;
        longitude = pos.longitude;
        try {
          final placemarks =
              await placemarkFromCoordinates(pos.latitude, pos.longitude);
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            location = [
              p.name,
              p.subLocality,
              p.locality,
              p.administrativeArea,
            ].where((e) => e != null && e.isNotEmpty).join(', ');
          }
        } catch (_) {}
      }
    } catch (e) {
      log('Error getting location: $e');
    } finally {
      if (showLoading) {
        GlobalLoader.stopLoader(context);
      }
    }
  }

  Future<bool> checkIsCheckedIn(int userId, {bool forceApi = false}) async {
    _isCompletedToday = false;
    _currentCheckInTime = '';
    _currentCheckOutTime = '';
    _currentAttendanceDetailId = 0;

    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final prefs = await SharedPreferences.getInstance();

      final savedStatus = prefs.getBool('is_checked_in_$userId') ?? false;
      final savedDate = prefs.getString('check_in_date_$userId');
      final savedCheckIn = prefs.getString('check_in_time_$userId') ?? '';
      final savedCheckOut = prefs.getString('check_out_time_$userId') ?? '';
      final savedId = prefs.getInt('attendance_id_$userId') ?? 0;
      final savedCompleted =
          prefs.getBool('is_completed_today_$userId') ?? false;

      final bool localStateIsValidToday = (savedDate == dateStr);
      if (localStateIsValidToday) {
        _currentAttendanceDetailId = savedId;
        _currentCheckInTime = savedCheckIn;
        _currentCheckOutTime = savedCheckOut;
        _isCompletedToday = savedCompleted;
      }

      if (!forceApi && localStateIsValidToday) {
        _notify();
        return savedStatus;
      }

      final response = await _apiClient.get(
        endPoint:
            '${ApiEndpoints.getAttendanceByDate}?fromDate=$dateStr&toDate=$dateStr&userId=$userId',
      );
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is Map && data['data'] != null) {
          final dataItem = data['data'] ?? [];
          if (dataItem is List && dataItem.isNotEmpty) {
            bool foundActiveCheckIn = false;
            _isCompletedToday = false;

            for (var item in dataItem) {
              final String checkIn = item['Check_In_Time']?.toString() ?? '';
              final String checkOut = item['Check_Out_Time']?.toString() ?? '';
              final int attendanceId = int.tryParse(
                      item['Attendance_Master_Id']?.toString() ?? '0') ??
                  0;

              if (checkIn.isNotEmpty &&
                  (checkOut.isEmpty || checkOut == 'null')) {
                foundActiveCheckIn = true;
                _currentAttendanceDetailId = attendanceId;
                _currentCheckInTime = checkIn;
                _isCompletedToday = false;

                await prefs.setBool('is_checked_in_$userId', true);
                await prefs.setString('check_in_date_$userId', dateStr);
                await prefs.setInt('attendance_id_$userId', attendanceId);
                await prefs.setString('check_in_time_$userId', checkIn);
                await prefs.setBool('is_completed_today_$userId', false);
              }

              if (checkIn.isNotEmpty &&
                  checkOut.isNotEmpty &&
                  checkOut != 'null') {
                if (!foundActiveCheckIn) {
                  _isCompletedToday = true;
                  _currentCheckOutTime = checkOut;
                  await prefs.setString('check_out_time_$userId', checkOut);
                }
              }
            }

            if (foundActiveCheckIn) {
              _notify();
              return true;
            } else {
              await prefs.setBool('is_checked_in_$userId', false);
              await prefs.setString('check_in_date_$userId', dateStr);
              await prefs.remove('attendance_id_$userId');
              await prefs.remove('check_in_time_$userId');
              await prefs.setBool(
                  'is_completed_today_$userId', _isCompletedToday);

              _currentAttendanceDetailId = 0;
              _currentCheckInTime = '';
              _notify();
              return false;
            }
          } else {
            await prefs.setBool('is_checked_in_$userId', false);
            await prefs.setString('check_in_date_$userId', dateStr);
            await prefs.remove('attendance_id_$userId');
            await prefs.remove('check_in_time_$userId');
            await prefs.setBool('is_completed_today_$userId', false);
            await prefs.remove('check_out_time_$userId');
            _currentAttendanceDetailId = 0;
            _currentCheckInTime = '';
            _currentCheckOutTime = '';
            _isCompletedToday = false;
            _notify();
            return false;
          }
        }
      } else if (localStateIsValidToday) {
        _notify();
        return savedStatus;
      }
    } catch (e) {
      log('Error checking check-in status: $e');
    }
    _notify();
    return false;
  }

  Future<bool> saveAttendance(
    int selectedUserId,
    BuildContext context, {
    String? checkInTime,
    String? checkOutTime,
    String? employeeCode,
    bool closeOnSuccess = true,
    bool showLoading = true,
  }) async {
    try {
      if (showLoading) {
        await GlobalLoader.showLoader(context);
      }

      final Map<String, dynamic> bodyData = {
        "User_Details_Id": selectedUserId,
        "User_Details_Name": assignToFollowUpController.text.toString(),
        "photo": "",
        "location": location,
        "latitude": latitude,
        "longitude": longitude,
        "Employee_Code": employeeCode ?? "",
        "Attendance_Master_Id":
            checkInTime != null ? 0 : _currentAttendanceDetailId,
      };

      if (checkInTime != null) {
        final dt = DateTime.parse(checkInTime);
        bodyData["Check_In_Date"] = DateFormat('yyyy-MM-dd').format(dt);
        bodyData["Check_In_Time_Only"] = DateFormat('HH:mm:ss').format(dt);
      }

      if (checkOutTime != null) {
        final dt = DateTime.parse(checkOutTime);
        bodyData["Check_Out_Date"] = DateFormat('yyyy-MM-dd').format(dt);
        bodyData["Check_Out_Time_Only"] = DateFormat('HH:mm:ss').format(dt);
      }

      final response = await _apiClient.post(
        endPoint: ApiEndpoints.saveAttendance,
        data: bodyData,
      );

      if (showLoading) {
        GlobalLoader.stopLoader(context);
      }

      if (response != null && response.statusCode == 200) {
        assignToFollowUpController.clear();
        final prefs = await SharedPreferences.getInstance();
        final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

        if (checkInTime != null) {
          await prefs.setBool('is_checked_in_$selectedUserId', true);
          await prefs.setString('check_in_date_$selectedUserId', todayStr);
          await prefs.setString('check_in_time_$selectedUserId', checkInTime);
          await prefs.setBool('is_completed_today_$selectedUserId', false);
          await prefs.remove('check_out_time_$selectedUserId');
          _currentCheckInTime = checkInTime;
          _currentCheckOutTime = '';
          _isCompletedToday = false;
          await checkIsCheckedIn(selectedUserId, forceApi: true);
        } else if (checkOutTime != null) {
          await prefs.setBool('is_checked_in_$selectedUserId', false);
          await prefs.setString('check_in_date_$selectedUserId', todayStr);
          await prefs.remove('attendance_id_$selectedUserId');
          await prefs.remove('check_in_time_$selectedUserId');
          await prefs.setString(
              'check_out_time_$selectedUserId', checkOutTime);
          await prefs.setBool('is_completed_today_$selectedUserId', true);
          _currentCheckOutTime = checkOutTime;
          _isCompletedToday = true;
        }
        _notify();
        if (closeOnSuccess && context.mounted) {
          Navigator.pop(context);
          showSuccessDialog(context, checkInTime != null);
        }
        return true;
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Server Error')),
          );
        }
        return false;
      }
    } catch (e) {
      if (showLoading) {
        GlobalLoader.stopLoader(context);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred')),
        );
      }
      return false;
    }
  }

  void showSuccessDialog(BuildContext context, bool isCheckIn) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(isCheckIn ? 'Checked In' : 'Checked Out'),
          content: Text(isCheckIn
              ? 'Attendance check-in recorded successfully.'
              : 'Attendance check-out recorded successfully.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Future<void> close() {
    assignToFollowUpController.dispose();
    return super.close();
  }
}
