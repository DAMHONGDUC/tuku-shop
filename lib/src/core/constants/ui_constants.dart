import 'package:system_design/system_design.dart';

class UIConstants {
  // banner
  static const bannerHeight = 200.0;
  static double get bannerBorderRadius => SDSpacingConstant.r16;
  static const bannerTagWidth = 80.0;
  static const bannerAutoPlayInterval = Duration(seconds: 3);

  // categories
  static const categoriesImageWidth = 64.0;
  static const categoriesImageHeight = 64.0;
  static const categoriesListHeight = 92.0;
  static const categoriesCardWidth = categoriesImageWidth + 12.0;

  // motion (cloned from the V3 floating bar timings)
  static const navFast = Duration(milliseconds: 150);
  static const navNormal = Duration(milliseconds: 250);
  static const navSlow = Duration(milliseconds: 600);

  // cards
  static double get cardRadius => SDSpacingConstant.r24;
  static double get imageRadius => SDSpacingConstant.r12;
  static double get sheetRadius => SDSpacingConstant.r24;
  static const productImageAspect = 4 / 5;
  static const productStripCardWidth = 156.0;

  // lists
  static const pageSize = 10;
  static const loadMoreThreshold = 300.0;
}
