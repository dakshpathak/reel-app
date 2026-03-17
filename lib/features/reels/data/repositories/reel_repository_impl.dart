import 'package:reel_assignment/features/reels/data/datasources/reel_remote_data_source.dart';
import 'package:reel_assignment/features/reels/domain/entities/reel_entity.dart';
import 'package:reel_assignment/features/reels/domain/repositories/reel_repository.dart';

class ReelRepositoryImpl implements ReelRepository {
  ReelRepositoryImpl({required ReelRemoteDataSource remoteDataSource})
    : _remote = remoteDataSource;

  final ReelRemoteDataSource _remote;

  @override
  Future<List<ReelEntity>> getReels() async {
    final models = await _remote.getReels();
    return models.map((model) => model.toEntity()).toList();
  }
}
