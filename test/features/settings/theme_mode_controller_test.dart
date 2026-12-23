import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:tuku_shop/src/features/settings/data/settings_repository_impl.dart';
import 'package:tuku_shop/src/features/settings/domain/domain.dart';
import 'package:tuku_shop/src/features/settings/presentation/theme_mode_controller.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  ThemeModeController build() {
    final repo = SettingsRepositoryImpl();
    return ThemeModeController(GetThemeUsecase(repo), SetThemeUsecase(repo));
  }

  test('follows the device until a theme is picked', () async {
    final ThemeModeController c = build();
    await c.load();
    expect(c.state, ThemeMode.system);
  });

  test('a picked theme survives a relaunch; system clears it', () async {
    await build().select(ThemeMode.dark);
    final ThemeModeController relaunched = build();
    await relaunched.load();
    expect(relaunched.state, ThemeMode.dark);

    await relaunched.select(ThemeMode.system);
    final ThemeModeController again = build();
    await again.load();
    expect(again.state, ThemeMode.system);
  });
}
