import 'package:flutter/material.dart';

class AppColors {
  // Core "xeno" 60 / 30 / 10 palette
  static const Color ink = Color(0xFF020715); // Darkest (primary text, emphasis)
  static const Color navy = Color(0xFF22293E); // Dark (appbar, nav, primary CTA)
  static const Color slate = Color(0xFF5A5A66); // Mid (secondary text 14sp+/light surface, icons)
  static const Color greyMid = Color(0xFF6B6B6A); // Mid (borders, dividers, disabled, decorative)
  static const Color silver = Color(0xFFCAC9CA); // Lightest (60% dominant scaffold/bg)
  static const Color transparent = Colors.transparent;

  // Derived surface & container tints
  static const Color surfaceLight = Color(0xFFDCDCDD); // Elevated cards/dialogs/sheets (4.96:1 w/ slate)
  static const Color surfaceSubtle = Color(0xFFD2D1D2); // Subtle nested container
  static const Color surfaceMuted = Color(0xFFBDBCBF); // Muted chip/track fill

  // Accessible muted semantic colors (user-approved)
  static const Color success = Color(0xFF2E7D32);
  static const Color successSurface = Color(0xFFD7E4D8);
  static const Color error = Color(0xFFAE392D);
  static const Color errorSurface = Color(0xFFEAD9D7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSurface = Color(0xFFEBE0D4);
  static const Color info = Color(0xFF22293E);
  static const Color infoSurface = Color(0xFFD4D6DC);

  // Harmonious muted categorical colors for charts & badges
  static const List<Color> chartPalette = [
    navy,
    Color(0xFF3E567C),
    Color(0xFF4F7570),
    Color(0xFF8C6D46),
    Color(0xFF7A4B56),
    slate,
    Color(0xFF4E5D6C),
    Color(0xFF6E5A7A),
  ];

  // Legacy token aliases mapped to the "xeno" palette & semantic roles
  static const Color scaffoldColor = silver;
  static const Color whiteColor = surfaceLight;
  static const Color whiteOnDark = silver;

  static const Color statusColor = errorSurface;

  static const Color lightBlueColor = infoSurface;
  static const Color lightBlueColor2 = surfaceSubtle;
  static const Color darkGrey = greyMid;
  static const Color textBlue800 = navy;
  static const Color textBlack = ink;
  static const Color primaryViolet = navy;
  static const Color primaryBlue = navy;

  static const Color violet = Color(0xFF5D4B7A);
  static const Color buttonBackgroundColor = surfaceMuted;

  static const Color secondaryBlue = navy;
  static const Color appViolet = navy;
  static const Color lightGreen = successSurface;
  static const Color surfaceGrey = surfaceSubtle;
  static const Color techityfyGrey = navy;
  static const Color darkGreen = success;
  static const Color textGrey1 = greyMid;
  static const Color textGrey2 = greyMid;
  static const Color textGrey3 = slate;
  static const Color textGrey4 = slate;
  static const Color grey300 = surfaceMuted;

  static const Color grey = surfaceSubtle;
  static const Color textRed = error;
  static const Color btnRed = error;
  static const Color darkBlue = navy;
  static const Color textYellow = warning;
  static const Color textGreen = success;
  static const Color statusGreen = success;
  static const Color bluebutton = navy;

  static const Color green = successSurface;

  // Common colors
  static const Color commonBackgroundColor = silver;
  static const Color commonTextColor = ink;
  static const Color commonTextBoxColor = surfaceLight;
  static const Color commonBorderColor = greyMid;

  static Color parseColor(String colorCode) {
    try {
      if (colorCode.isEmpty ||
          colorCode == 'null' ||
          colorCode == 'Color(null)') {
        return greyMid;
      }

      // Handle format: Color(0xFFFFFFFF)
      if (colorCode.contains("0x")) {
        final hexString =
            colorCode.replaceAll("Color(", "").replaceAll(")", "").trim();
        return Color(int.parse(hexString));
      }

      // Handle format: Color(alpha: 1.0000, red: 0.2510, green: 0.3686, blue: 0.8510, colorSpace: ColorSpace.sRGB)
      if (colorCode.contains("alpha:") &&
          colorCode.contains("red:") &&
          colorCode.contains("green:") &&
          colorCode.contains("blue:")) {
        final regex = RegExp(
            r'alpha:\s*([0-9.]+),\s*red:\s*([0-9.]+),\s*green:\s*([0-9.]+),\s*blue:\s*([0-9.]+)');
        final match = regex.firstMatch(colorCode);

        if (match != null) {
          final double alpha = double.parse(match.group(1)!);
          final double red = double.parse(match.group(2)!);
          final double green = double.parse(match.group(3)!);
          final double blue = double.parse(match.group(4)!);

          return Color.fromARGB(
            (alpha * 255).round().clamp(0, 255),
            (red * 255).round().clamp(0, 255),
            (green * 255).round().clamp(0, 255),
            (blue * 255).round().clamp(0, 255),
          );
        }
      }

      return success;
    } catch (e) {
      return success;
    }
  }
}

Color getAvatarColor(String name) {
  final nameHash = name.hashCode.abs();
  return AppColors.chartPalette[nameHash % AppColors.chartPalette.length]
      .withValues(alpha: 0.85);
}

class StatusUtils {
  static Color getStatusColor(int status) {
    switch (status) {
      case 3:
        return AppColors.infoSurface;
      case 2:
        return AppColors.successSurface;
      case 1:
        return AppColors.warningSurface;
      case 4:
        return AppColors.surfaceSubtle;
      case 5:
        return AppColors.errorSurface;
      default:
        return AppColors.infoSurface;
    }
  }

  static Color getStatusTextColor(int status) {
    switch (status) {
      case 3:
        return AppColors.navy;
      case 2:
        return AppColors.success;
      case 1:
        return AppColors.warning;
      case 4:
        return AppColors.ink;
      case 5:
        return AppColors.error;
      default:
        return AppColors.slate;
    }
  }

  static Color getTaskColor(int status) {
    switch (status) {
      case 3:
        return AppColors.successSurface;
      case 2:
        return AppColors.warningSurface;
      case 1:
        return AppColors.errorSurface;
      default:
        return AppColors.infoSurface;
    }
  }

  static Color getTaskTextColor(int status) {
    switch (status) {
      case 3:
        return AppColors.success;
      case 2:
        return AppColors.warning;
      case 1:
        return AppColors.error;
      default:
        return AppColors.slate;
    }
  }

  static Color getStatusMobileColor(String statusName) {
    switch (statusName) {
      case "Completed":
        return AppColors.success;
      case "In Progress":
        return AppColors.warning;
      default:
        return AppColors.error;
    }
  }
}
