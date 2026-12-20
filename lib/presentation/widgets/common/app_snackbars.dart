import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';

void showToastInDialog(String message, BuildContext context) {
  final overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      bottom: AppStyles.isWebScreen(context) ? 95.0 : 50,
      left: 0.0,
      right: 0.0,
      child: Center(
        child: Material(
          color: AppColors.transparent,
          child: Container(
            width: AppStyles.isWebScreen(context)
                ? MediaQuery.of(context).size.width / 3
                : MediaQuery.of(context).size.width,
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: const BoxDecoration(
              color: AppColors.navy,
            ),
            child: Text(
              message,
              style: const TextStyle(color: AppColors.surfaceLight),
            ),
          ),
        ),
      ),
    ),
  );
  Overlay.of(context).insert(overlayEntry);
  Future.delayed(const Duration(seconds: 2), () {
    overlayEntry.remove();
  });
}

void showFriendlySnackBar(BuildContext context, String message,
    {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: AppColors.surfaceLight,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.surfaceLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: EdgeInsets.only(
        bottom: 20,
        right: AppStyles.isWebScreen(context)
            ? MediaQuery.of(context).size.width / 3
            : 20,
        left: AppStyles.isWebScreen(context)
            ? MediaQuery.of(context).size.width / 3
            : 20,
      ),
      duration: const Duration(seconds: 3),
    ),
  );
}

void showErrorSnackBar(BuildContext context, dynamic error) {
  String message = "An error occurred";
  String code = "";

  final String errorStr = error.toString();

  if (error is String) {
    message = error;
  } else if (error is Response) {
    message = "Server Error";
    code = " (Code: ${error.statusCode})";
  }

  if (errorStr.contains('DioException') ||
      errorStr.contains('SocketException')) {
    message = "Server Error";
    if (errorStr.contains('errno =')) {
      final match = RegExp(r'errno = (\d+)').firstMatch(errorStr);
      if (match != null) {
        code = " (Code: ${match.group(1)})";
      }
    } else if (errorStr.contains('status code of')) {
      final match = RegExp(r'status code of (\d+)').firstMatch(errorStr);
      if (match != null) {
        code = " (Code: ${match.group(1)})";
      }
    }
  } else if (errorStr.contains('FormatException')) {
    message = "Data error";
  } else if (errorStr.contains('TimeoutException') ||
      errorStr.contains('timeout')) {
    message = "Connection timeout";
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.surfaceLight),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "$message$code",
              style: const TextStyle(
                color: AppColors.surfaceLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: EdgeInsets.only(
        bottom: 20,
        right: AppStyles.isWebScreen(context)
            ? MediaQuery.of(context).size.width / 3
            : 20,
        left: AppStyles.isWebScreen(context)
            ? MediaQuery.of(context).size.width / 3
            : 20,
      ),
      duration: const Duration(seconds: 3),
    ),
  );
}
