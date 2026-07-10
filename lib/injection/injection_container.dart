import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import '../core/network/api_client.dart';
import '../core/network/network_info.dart';
import '../features/games/data/datasources/games_remote_data_source.dart';
import '../features/games/data/repositories/games_repository_impl.dart';
import '../features/games/domain/repositories/games_repository.dart';
import '../features/games/domain/usecases/get_game_detail.dart';
import '../features/games/domain/usecases/get_latest_ps5_games.dart';
import '../features/games/presentation/cubit/game_detail_cubit.dart';
import '../features/games/presentation/cubit/games_list_cubit.dart';

/// Global service locator. Registering dependencies here (rather than
/// threading them through constructors by hand across the widget tree)
/// keeps `main.dart` and the pages lean, and gives tests a single place to
/// override registrations with mocks/fakes if needed.
final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ---- Features: Games ----
  // Cubits are registered as factories: a fresh instance per screen so
  // pushing the detail page twice, for example, doesn't share state.
  sl.registerFactory(() => GamesListCubit(getLatestPs5Games: sl()));
  sl.registerFactory(() => GameDetailCubit(getGameDetail: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetLatestPs5Games(sl()));
  sl.registerLazySingleton(() => GetGameDetail(sl()));

  // Repository
  sl.registerLazySingleton<GamesRepository>(
    () => GamesRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Data sources
  sl.registerLazySingleton<GamesRemoteDataSource>(
    () => GamesRemoteDataSourceImpl(sl()),
  );

  // ---- Core ----
  sl.registerLazySingleton(() => ApiClient());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton(() => InternetConnection());
}
