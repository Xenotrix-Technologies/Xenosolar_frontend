import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';

class AppTheme {
  static const Color seedColor = AppColors.navy;

  static const ColorScheme xenoColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.navy,
    onPrimary: AppColors.silver,
    primaryContainer: AppColors.infoSurface,
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.ink,
    onSecondary: AppColors.silver,
    secondaryContainer: AppColors.surfaceSubtle,
    onSecondaryContainer: AppColors.ink,
    tertiary: AppColors.slate,
    onTertiary: AppColors.silver,
    error: AppColors.error,
    onError: AppColors.silver,
    errorContainer: AppColors.errorSurface,
    onErrorContainer: AppColors.error,
    surface: AppColors.surfaceLight,
    onSurface: AppColors.ink,
    surfaceContainerHighest: AppColors.surfaceSubtle,
    onSurfaceVariant: AppColors.slate,
    outline: AppColors.greyMid,
    outlineVariant: AppColors.surfaceMuted,
    shadow: AppColors.ink,
    scrim: AppColors.ink,
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.silver,
    inversePrimary: AppColors.silver,
  );

  static ThemeData get lightTheme => ThemeData(
        colorScheme: xenoColorScheme,
        scaffoldBackgroundColor: AppColors.silver,
        canvasColor: AppColors.silver,
        dividerColor: AppColors.greyMid,
        disabledColor: AppColors.greyMid,
        useMaterial3: true,
        fontFamily: 'PlusJakartaSans',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          bodyMedium: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          bodySmall: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          labelLarge: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          labelMedium: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.slate),
          labelSmall: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          titleLarge: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          titleMedium: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          titleSmall: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          displayLarge: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          displayMedium: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
          displaySmall: TextStyle(fontFamily: 'PlusJakartaSans', color: AppColors.ink),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.silver,
          iconTheme: IconThemeData(color: AppColors.silver),
          actionsIconTheme: IconThemeData(color: AppColors.silver),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: AppColors.navy,
          surfaceTintColor: Colors.transparent,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.navy,
          selectedItemColor: AppColors.silver,
          unselectedItemColor: AppColors.greyMid,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surfaceLight,
          surfaceTintColor: Colors.transparent,
          elevation: 1,
          shadowColor: AppColors.ink.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.greyMid.withValues(alpha: 0.25)),
          ),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColors.surfaceLight,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            fontFamily: 'PlusJakartaSans',
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          contentTextStyle: TextStyle(
            fontFamily: 'PlusJakartaSans',
            color: AppColors.ink,
            fontSize: 14,
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.silver,
          surfaceTintColor: Colors.transparent,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.navy,
            foregroundColor: AppColors.silver,
            disabledBackgroundColor: AppColors.greyMid.withValues(alpha: 0.35),
            disabledForegroundColor: AppColors.ink.withValues(alpha: 0.5),
            surfaceTintColor: Colors.transparent,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.greyMid),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.navy,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.silver,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceLight,
          hintStyle: const TextStyle(color: AppColors.slate),
          labelStyle: const TextStyle(color: AppColors.slate),
          prefixIconColor: AppColors.slate,
          suffixIconColor: AppColors.slate,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.greyMid),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.greyMid),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.error),
          ),
        ),
        tabBarTheme: const TabBarThemeData(
          labelColor: AppColors.ink,
          unselectedLabelColor: AppColors.slate,
          indicatorColor: AppColors.navy,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.surfaceSubtle,
          selectedColor: AppColors.navy,
          disabledColor: AppColors.greyMid.withValues(alpha: 0.3),
          labelStyle: const TextStyle(color: AppColors.ink),
          secondaryLabelStyle: const TextStyle(color: AppColors.silver),
          side: const BorderSide(color: AppColors.greyMid),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.silver
                  : AppColors.greyMid),
          trackColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.navy
                  : AppColors.surfaceMuted),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.navy
                  : Colors.transparent),
          checkColor: WidgetStateProperty.all(AppColors.silver),
          side: const BorderSide(color: AppColors.greyMid, width: 1.5),
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.greyMid,
          thickness: 1,
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppColors.ink,
          contentTextStyle: TextStyle(
            fontFamily: 'PlusJakartaSans',
            color: AppColors.silver,
          ),
        ),
        popupMenuTheme: const PopupMenuThemeData(
          color: AppColors.surfaceLight,
          surfaceTintColor: Colors.transparent,
          textStyle: TextStyle(color: AppColors.ink),
        ),
        listTileTheme: const ListTileThemeData(
          iconColor: AppColors.slate,
          textColor: AppColors.ink,
        ),
      );

  static ScrollBehavior get scrollBehavior =>
      const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.trackpad,
        },
      );
}
