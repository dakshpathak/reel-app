import 'package:reel_assignment/features/reels/domain/entities/reel_entity.dart';
import 'package:reel_assignment/features/reels/domain/repositories/reel_repository.dart';

class GetReelsUseCase {
  const GetReelsUseCase(this._repository);

  final ReelRepository _repository;

  Future<List<ReelEntity>> call() {
    return _repository.getReels();
  }
}
