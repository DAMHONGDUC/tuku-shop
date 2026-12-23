import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:system_design/system_design.dart';

/// Logs the life of every cubit; [SDLogger] decides which builds print.
class AppBlocObserver extends BlocObserver {
  static const String _tag = 'BLOC';

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    SDLogger.debug(_tag, '${bloc.runtimeType} created');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    SDLogger.debug(
      _tag,
      '${bloc.runtimeType}: ${change.currentState.runtimeType} => ${change.nextState.runtimeType}',
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    SDLogger.error(
      _tag,
      '${bloc.runtimeType} failed',
      error: error,
      stackTrace: stackTrace,
    );
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    SDLogger.debug(_tag, '${bloc.runtimeType} closed');
  }
}
