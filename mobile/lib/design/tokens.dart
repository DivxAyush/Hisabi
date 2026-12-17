import 'package:flutter/material.dart';

class HisabiColors {
  HisabiColors._();

  static const Color brand = Color(0xFF006B3C);
  static const Color brandPressed = Color(0xFF00512E);
  static const Color mint = Color(0xFF9BFFA0);
  static const Color ink = Color(0xFF202020);
  static const Color canvas = Color(0xFFFAFAF5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF53615B);
  static const Color divider = Color(0xFFE2E8E3);
  static const Color controlBorder = Color(0xFF78847D);

  static const Color creditInk = Color(0xFFA62D27);
  static const Color creditFill = Color(0xFFFFF0ED);

  static const Color paidInk = Color(0xFF00643B);
  static const Color paidFill = Color(0xFFE8F7EE);

  static const Color amberInk = Color(0xFF835000);
  static const Color amberFill = Color(0xFFFFF5D9);

  static const Color overdueInk = Color(0xFF964000);
  static const Color overdueFill = Color(0xFFFFF0E1);

  static const Color criticalInk = Color(0xFF971D32);
  static const Color criticalFill = Color(0xFFFFEAF0);
}

class HisabiSpacing {
  HisabiSpacing._();

  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  static double outerGutter(double width) {
    if (width < 360) return s12;
    if (width > 480) return s24;
    return s16;
  }
}

class HisabiRadii {
  HisabiRadii._();

  static const double card = 18;
  static const double control = 12;
  static const double sheetTop = 24;
  static const double pill = 999;
}

class HisabiType {
  HisabiType._();

  static const String fontFamily = 'Inter';
  static const List<String> fontFallback = ['NotoSansDevanagari'];

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static const TextStyle amountHero = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 34,
    height: 42 / 34,
    fontWeight: FontWeight.w700,
    fontFeatures: tabular,
    color: HisabiColors.surface,
  );

  static const TextStyle entryAmount = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 40,
    height: 48 / 40,
    fontWeight: FontWeight.w700,
    fontFeatures: tabular,
    color: HisabiColors.ink,
  );

  static const TextStyle pageTitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 23,
    height: 30 / 23,
    fontWeight: FontWeight.w700,
    color: HisabiColors.ink,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
    color: HisabiColors.ink,
  );

  static const TextStyle rowName = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 16,
    height: 23 / 16,
    fontWeight: FontWeight.w600,
    color: HisabiColors.ink,
  );

  static const TextStyle rowAmount = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w700,
    fontFeatures: tabular,
    color: HisabiColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w500,
    color: HisabiColors.ink,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 13,
    height: 19 / 13,
    fontWeight: FontWeight.w500,
    color: HisabiColors.muted,
  );
}
