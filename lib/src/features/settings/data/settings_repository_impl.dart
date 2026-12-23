import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/settings/domain/domain.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const kLanguageKey = 'settings_language_code';
  static const kThemeKey = 'settings_theme_name';

  final SharedPreferencesAsync _prefs;

  @override
  Future<Either<Failure, String?>> getLanguageCode() => _read(kLanguageKey);

  @override
  Future<Either<Failure, Unit>> setLanguageCode(String? code) =>
      _write(kLanguageKey, code);

  @override
  Future<Either<Failure, String?>> getThemeName() => _read(kThemeKey);

  @override
  Future<Either<Failure, Unit>> setThemeName(String? name) =>
      _write(kThemeKey, name);

  Future<Either<Failure, String?>> _read(String key) async {
    try {
      return Right<Failure, String?>(await _prefs.getString(key));
    } catch (e, stackTrace) {
      SDLogger.error(
        'Settings',
        'read $key failed',
        error: e,
        stackTrace: stackTrace,
      );
      return Left<Failure, String?>(CacheFailure());
    }
  }

  Future<Either<Failure, Unit>> _write(String key, String? value) async {
    try {
      value == null
          ? await _prefs.remove(key)
          : await _prefs.setString(key, value);
      return const Right<Failure, Unit>(unit);
    } catch (e, stackTrace) {
      SDLogger.error(
        'Settings',
        'write $key failed',
        error: e,
        stackTrace: stackTrace,
      );
      return Left<Failure, Unit>(CacheFailure());
    }
  }
}
