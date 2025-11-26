part of './injection_container.dart';

void _initBlocsInjection() {
  di
    ..registerFactory(() => AppBloc())
    ..registerFactory(() => InitBloc(felicitupRepository: di()));
}
