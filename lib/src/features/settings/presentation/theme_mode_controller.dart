import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/settings/domain/domain.dart';

/// Light, dark or the device's; kept across launches.
class ThemeModeController extends Cubit<ThemeMode> {
  ThemeModeController(this._getTheme, this._setTheme) : super(ThemeMode.system);

  final GetThemeUsecase _getTheme;
  final SetThemeUsecase _setTheme;

  Future<void> load() async {
    final result = await _getTheme.call(NoParams());
    result.fold(
      (_) {},
      (String? name) =>
          emit(ThemeMode.values.asNameMap()[name] ?? ThemeMode.system),
    );
  }

  Future<void> select(ThemeMode mode) async {
    final ThemeMode before = state;
    emit(mode);
    final result = await _setTheme.call(
      mode == ThemeMode.system ? null : mode.name,
    );
    result.fold((_) => emit(before), (_) {});
  }
}
