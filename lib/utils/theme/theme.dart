import 'package:ex_store/utils/theme/custom_theme/appbar_theme.dart';
import 'package:ex_store/utils/theme/custom_theme/buttom_sheet_theme.dart';
import 'package:ex_store/utils/theme/custom_theme/checkbox_theme.dart';
import 'package:ex_store/utils/theme/custom_theme/chilp_theme.dart';
import 'package:ex_store/utils/theme/custom_theme/elevated_button_theme.dart';
import 'package:ex_store/utils/theme/custom_theme/outlined_button_theme.dart';
import 'package:ex_store/utils/theme/custom_theme/text_field_theme.dart';
import 'package:flutter/material.dart';

import 'custom_theme/text_theme.dart';

class ExAppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    brightness: Brightness.light,
    primaryColor: Colors.blue,
    scaffoldBackgroundColor: Colors.white,
    textTheme: ExTextTheme.lightTextTheme,
    chipTheme: ExChipTheme.lightChipTheme,
    appBarTheme: ExAppBarTheme.lightAppBarTheme,
    checkboxTheme: ExCheckBoxTheme.lightCheckBoxTheme,
    bottomSheetTheme: ExBottomSheetTheme.lightBottomSheetTheme,
    elevatedButtonTheme: ExElevatedButtonTheme.lightElevatedButtonTheme,
    outlinedButtonTheme: ExOutLinedButtonTheme.lightOutlinedButtonTheme,
    inputDecorationTheme: EXTextFromFieldTheme.lightInputDecorationTheme,
  );
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    brightness: Brightness.dark,
    primaryColor: Colors.blue,
    scaffoldBackgroundColor: Colors.black,
    textTheme: ExTextTheme.darkTextTheme,
    chipTheme: ExChipTheme.darkChipTheme,
    appBarTheme: ExAppBarTheme.darkAppBarTheme,
    checkboxTheme: ExCheckBoxTheme.darkCheckBoxTheme,
    bottomSheetTheme: ExBottomSheetTheme.darkBottomSheetTheme,
    elevatedButtonTheme: ExElevatedButtonTheme.darkElevatedButtonTheme,
    outlinedButtonTheme: ExOutLinedButtonTheme.darkOutlinedButtonTheme,
    inputDecorationTheme: EXTextFromFieldTheme.darkInputDecorationTheme,
  );
}
