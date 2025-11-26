part of 'init_bloc.dart';

enum InitEnum { initial, success, error }

@freezed
class InitState with _$InitState {
  const factory InitState({
    required InitEnum status,
    String? errorMessage,
    FelicitupModel? currentFelicitup,
  }) = _InitState;

  factory InitState.initial() => const InitState(status: InitEnum.initial);
}
