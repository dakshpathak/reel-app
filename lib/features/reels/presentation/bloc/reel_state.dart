part of 'reel_bloc.dart';

sealed class ReelState {
  const ReelState();
}

final class ReelInitial extends ReelState {
  const ReelInitial();
}

final class ReelLoading extends ReelState {
  const ReelLoading();
}

final class ReelLoaded extends ReelState {
  const ReelLoaded(this.reels);

  final List<ReelEntity> reels;
}

final class ReelError extends ReelState {
  const ReelError(this.message);

  final String message;
}
