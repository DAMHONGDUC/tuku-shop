import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/main_material_app.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/settings/presentation/theme_mode_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initialisation();

  runApp(const MainMaterialApp());
}

Future<void> initialisation() async {
  try {
    Injector.config();
    Bloc.observer = AppBlocObserver();
    // Before the first frame, so a dark app never flashes light.
    await getIt<ThemeModeController>().load();
  } catch (e, stackTrace) {
    SDLogger.error(
      'Startup',
      'initialisation failed',
      error: e,
      stackTrace: stackTrace,
    );
  }
}
