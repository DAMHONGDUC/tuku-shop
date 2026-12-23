import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_palette.dart';

/// The app's two themes, and the one place [AppPalette] is registered; a widget test pumps one of them too.
abstract final class AppTheme {
  /// Liquid Glass from iOS 26, plain surfaces everywhere else.
  static final SDStyle _style = SDLook.detect(
    isIos: Platform.isIOS,
    osVersion: Platform.operatingSystemVersion,
  );

  static ThemeData get light =>
      _build(const AppPalette.light(), Brightness.light);

  static ThemeData get dark => _build(const AppPalette.dark(), Brightness.dark);

  /// Material's own body styles are tracked out, and every plain [Text] inherits that.
  static TextStyle _plain(TextStyle style) => style.copyWith(letterSpacing: 0);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.primary,
        brightness: brightness,
        primary: palette.primary,
        onPrimary: palette.onPrimary,
        surface: palette.surface,
        onSurface: palette.ink,
        onSurfaceVariant: palette.muted,
        outline: palette.line,
        outlineVariant: palette.line,
        error: palette.danger,
      ),
      extensions: <ThemeExtension<dynamic>>[palette, SDLook(_style)],
      scaffoldBackgroundColor: palette.background,
      // Text outside a kit widget still reads like the kit's: no added letter spacing.
      textTheme: TextTheme(
        bodyMedium: _plain(SDTextStyle.body(palette)),
        bodyLarge: _plain(SDTextStyle.body(palette)),
        bodySmall: _plain(SDTextStyle.caption(palette)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.primary,
        selectionHandleColor: palette.primary,
        selectionColor: palette.accentSoft,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: palette.ink),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: palette.ink,
        labelStyle: SDTextStyle.bodyStrong(palette),
        unselectedLabelColor: palette.muted,
        unselectedLabelStyle: SDTextStyle.body(palette),
        indicatorColor: palette.primary,
        dividerColor: palette.line,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: palette.pressed,
      hoverColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
