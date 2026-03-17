part of 'reel_bloc.dart';

sealed class ReelEvent {
  const ReelEvent();
}

final class LoadReels extends ReelEvent {
  const LoadReels();
}
