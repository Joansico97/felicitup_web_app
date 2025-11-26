part of 'app_bloc.dart';

@freezed
class AppState with _$AppState {
  const factory AppState({required bool isLoading}) = _AppState;

  factory AppState.initial() => AppState(isLoading: false);
}
