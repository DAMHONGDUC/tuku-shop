import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:system_design/system_design.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/core/l10n/app_localizations.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/cart/presentation/cart/cart_controller.dart';
import 'package:tuku_shop/src/features/chat/presentation/chat_badge/chat_unread_controller.dart';
import 'package:tuku_shop/src/features/notification/presentation/notification_badge/notification_badge_controller.dart';
import 'package:tuku_shop/src/features/product/presentation/favorites/favorites_controller.dart';
import 'package:tuku_shop/src/features/settings/presentation/locale_controller.dart';
import 'package:tuku_shop/src/features/settings/presentation/theme_mode_controller.dart';

class MainMaterialApp extends StatelessWidget {
  const MainMaterialApp({super.key});

  @override
  Widget build(BuildContext context) {
    // App-wide state that tabs and pushed screens share.
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<FavoritesController>()..load()),
        BlocProvider.value(value: getIt<CartController>()..load()),
        BlocProvider.value(value: getIt<NotificationBadgeController>()..load()),
        BlocProvider.value(value: getIt<ChatUnreadController>()..load()),
        BlocProvider.value(value: getIt<LocaleController>()..load()),
        BlocProvider.value(value: getIt<ThemeModeController>()),
      ],
      child: Builder(
        builder: (BuildContext context) {
          final Locale? locale = context.watch<LocaleController>().state;
          final ThemeMode themeMode = context
              .watch<ThemeModeController>()
              .state;

          return ScreenUtilInit(
            designSize: SDScreenScale.designSize(
              MediaQuery.sizeOf(context),
              const Size(393, 852),
            ),
            minTextAdapt: true,
            splitScreenMode: true,
            // Built here, not passed as the child: the themes read the scaled text sizes.
            builder: (BuildContext _, Widget? _) {
              return MaterialApp.router(
                locale: locale,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                routerConfig: kAppRouter,
                debugShowCheckedModeBanner: false,
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                builder: _shell,
              );
            },
          );
        },
      ),
    );
  }

  /// Status bar icons follow the theme; screens with a coloured header (splash) set their own.
  /// Every app bar's cart badge reads the count from [CartCountScope].
  static Widget _shell(BuildContext context, Widget? child) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: BlocSelector<CartController, CartState, int>(
        selector: (CartState state) => state.itemCount,
        builder: (BuildContext _, int count) {
          return CartCountScope(count: count, child: child!);
        },
      ),
    );
  }
}
