import 'package:bloc/bloc.dart';
import 'package:felicitup_web_app/data/models/felicitup_models/felicitup_models.dart';
import 'package:felicitup_web_app/data/repositories/repositories.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'init_event.dart';
part 'init_state.dart';
part 'init_bloc.freezed.dart';

class InitBloc extends Bloc<InitEvent, InitState> {
  InitBloc({required FelicitupRepository felicitupRepository})
    : _felicitupRepository = felicitupRepository,
      super(InitState.initial()) {
    on<InitEvent>(
      (events, emit) => events.map(
        getFelicitupData: (event) => _getFelicitupData(emit, event.felicitupId),
      ),
    );
  }

  final FelicitupRepository _felicitupRepository;

  Future<void> _getFelicitupData(
    Emitter<InitState> emit,
    String felicitupId,
  ) async {
    emit(state.copyWith(status: InitEnum.initial));

    try {
      final response = await _felicitupRepository.getFelicitupById(felicitupId);

      response.fold(
        (failure) => emit(
          state.copyWith(status: InitEnum.error, errorMessage: failure.message),
        ),
        (success) => emit(
          state.copyWith(status: InitEnum.success, currentFelicitup: success),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: InitEnum.error, errorMessage: e.toString()));
    }
  }
}
