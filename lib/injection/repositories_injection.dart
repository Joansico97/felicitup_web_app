part of './injection_container.dart';

void _initRepositoriesInjection() {
  di.registerLazySingleton<FelicitupRepository>(
    () => FelicitupFirebaseResource(firestore: di()),
  );
}
