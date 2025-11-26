part of 'init_bloc.dart';

@freezed
class InitEvent with _$InitEvent {
  const factory InitEvent.getFelicitupData({required String felicitupId}) =
      _getFelicitupData;
}
