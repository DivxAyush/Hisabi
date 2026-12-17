import 'package:flutter/material.dart';
import 'tokens.dart';

ThemeData buildHisabiTheme() {
  const colorScheme = ColorScheme.light(
    primary: HisabiColors.brand,
    onPrimary: HisabiColors.surface,
    secondary: HisabiColors.brandPressed,
    onSecondary: HisabiColors.surface,
    surface: HisabiColors.surface,
    onSurface: HisabiColors.ink,
    error: HisabiColors.criticalInk,
    onError: HisabiColors.surface,
    outline: HisabiColors.controlBorder,
    outlineVariant: HisabiColors.divider,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: HisabiColors.canvas,
    fontFamily: HisabiType.fontFamily,
    fontFamilyFallback: HisabiType.fontFallback,
    appBarTheme: const AppBarTheme(
      backgroundColor: HisabiColors.canvas,
      foregroundColor: HisabiColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: HisabiType.pageTitle,
    ),
    cardTheme: CardThemeData(
      color: HisabiColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HisabiRadii.card),
        side: const BorderSide(color: HisabiColors.divider, width: 1),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: HisabiColors.divider,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: HisabiColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisabiRadii.control),
        borderSide: const BorderSide(color: HisabiColors.controlBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisabiRadii.control),
        borderSide: const BorderSide(color: HisabiColors.controlBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisabiRadii.control),
        borderSide: const BorderSide(color: HisabiColors.brand, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisabiRadii.control),
        borderSide: const BorderSide(color: HisabiColors.criticalInk, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: HisabiColors.brand,
        foregroundColor: HisabiColors.surface,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisabiRadii.control),
        ),
        textStyle: HisabiType.body.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: HisabiColors.ink,
        minimumSize: const Size(48, 52),
        side: const BorderSide(color: HisabiColors.controlBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisabiRadii.control),
        ),
        textStyle: HisabiType.body.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: HisabiColors.surface,
      indicatorColor: HisabiColors.paidFill,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return HisabiType.label.copyWith(
          color: selected ? HisabiColors.brand : HisabiColors.muted,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? HisabiColors.brand : HisabiColors.muted,
          size: 22,
        );
      }),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: HisabiColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(HisabiRadii.sheetTop)),
      ),
    ),
  );
}
