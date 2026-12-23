import 'package:material_ui/material_ui.dart';

/// Raw colours: white page, soft grey fills, ink type and the brand purple of the app icon.
/// Screens read the roles in `context.palette`, never these.
class AppColors {
  // Whites
  static const Color white = Color(0xFFFFFFFF);
  static const Color mist = Color(0xFFF6F6F8);
  static const Color cloud = Color(0xFFEFEFF2);
  static const Color line = Color(0xFFE6E6EA);

  // Ink
  static const Color ink = Color(0xFF141414);
  static const Color inkSoft = Color(0xFF6E6E73);
  static const Color inkFaint = Color(0xFF8A8A90);
  static const Color inkHint = Color(0xFFA6A6AC);

  // Night, the dark theme's surfaces from the page up
  static const Color night = Color(0xFF0F0F14);
  static const Color nightRaised = Color(0xFF1A1A22);
  static const Color nightHigh = Color(0xFF22222C);
  static const Color nightLine = Color(0xFF2A2A35);

  // Moon, the dark theme's text
  static const Color moon = Color(0xFFF2F2F7);
  static const Color moonSoft = Color(0xFF9A9AAA);
  static const Color moonFaint = Color(0xFF7E7E8E);
  static const Color moonHint = Color(0xFF656574);

  // Brand purple, sampled from assets/images/app_icon.png. The native launch screens
  // (android/.../values/colors.xml, pubspec background_color_ios) use it too; keep them in step by hand.
  static const Color brand = Color(0xFF504EB7);
  static const Color brandLight = Color(0xFF6466D4);
  static const Color brandDeep = Color(0xFF3F3C9E);
  static const Color brandSoft = Color(0xFFF1F1F9);

  /// [brand] lifted for dark backgrounds.
  static const Color brandOnDark = Color(0xFF8583EE);
  static const Color brandSoftOnDark = Color(0xFF292940);

  // Status
  static const Color red = Color(0xFFE5484D);
  static const Color redOnDark = Color(0xFFFF6B6F);
  static const Color green = Color(0xFF2E9E6B);
  static const Color greenSoft = Color(0xFFE3F4EC);
  static const Color greenOnDark = Color(0xFF4CC38A);
  static const Color greenSoftOnDark = Color(0xFF1C322B);
  static const Color amber = Color(0xFFF2B01E);
  static const Color amberOnDark = Color(0xFFF5C451);
}
