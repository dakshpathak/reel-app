import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reel_assignment/features/reels/domain/entities/reel_entity.dart';
import 'package:reel_assignment/features/reels/domain/usecases/get_reels_use_case.dart';

part 'reel_event.dart';
part 'reel_state.dart';

class ReelBloc extends Bloc<ReelEvent, ReelState> {
  ReelBloc({required GetReelsUseCase getReelsUseCase})
    : _getReelsUseCase = getReelsUseCase,
      super(const ReelInitial()) {
    on<LoadReels>(_onLoadReels);
  }

  final GetReelsUseCase _getReelsUseCase;

  Future<void> _onLoadReels(LoadReels event, Emitter<ReelState> emit) async {
    emit(const ReelLoading());
    try {
      final reels = await _getReelsUseCase();
      emit(ReelLoaded(reels));
    } catch (e) {
      emit(ReelError(e.toString()));
    }
  }
}
