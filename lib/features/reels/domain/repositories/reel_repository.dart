import 'package:reel_assignment/features/reels/domain/entities/reel_entity.dart';

abstract class ReelRepository {
  Future<List<ReelEntity>> getReels();
}
