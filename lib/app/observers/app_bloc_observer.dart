import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/logging/app_logger.dart';

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onEvent(Bloc bloc, Object? event) {
    AppLogger.debug(
      'Bloc event',
      data: {'bloc': bloc.runtimeType.toString(), 'event': event.toString()},
    );
    super.onEvent(bloc, event);
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    AppLogger.debug(
      'Bloc change',
      data: {
        'bloc': bloc.runtimeType.toString(),
        'currentState': change.currentState.toString(),
        'nextState': change.nextState.toString(),
      },
    );
    super.onChange(bloc, change);
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    AppLogger.error(
      'Bloc error',
      error: error,
      stackTrace: stackTrace,
      data: {'bloc': bloc.runtimeType.toString()},
    );
    super.onError(bloc, error, stackTrace);
  }
}
