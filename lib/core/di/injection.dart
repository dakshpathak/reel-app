import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:reel_assignment/features/reels/data/datasources/reel_remote_data_source.dart';
import 'package:reel_assignment/features/reels/data/repositories/reel_repository_impl.dart';
import 'package:reel_assignment/features/reels/domain/repositories/reel_repository.dart';
import 'package:reel_assignment/features/reels/domain/usecases/get_reels_use_case.dart';
import 'package:reel_assignment/features/reels/presentation/bloc/reel_bloc.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  getIt.registerLazySingleton<ReelRemoteDataSource>(
    () => ReelRemoteDataSource(getIt<FirebaseFirestore>()),
  );

  getIt.registerLazySingleton<ReelRepository>(
    () => ReelRepositoryImpl(remoteDataSource: getIt<ReelRemoteDataSource>()),
  );

  getIt.registerLazySingleton<GetReelsUseCase>(
    () => GetReelsUseCase(getIt<ReelRepository>()),
  );

  getIt.registerFactory<ReelBloc>(
    () => ReelBloc(getReelsUseCase: getIt<GetReelsUseCase>()),
  );
}
