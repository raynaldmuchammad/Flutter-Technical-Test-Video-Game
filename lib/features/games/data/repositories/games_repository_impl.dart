import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/game.dart';
import '../../domain/entities/game_detail.dart';
import '../../domain/repositories/games_repository.dart';
import '../datasources/games_remote_data_source.dart';

/// Concrete implementation of [GamesRepository]. This is the only place in
/// the app that knows both about the remote data source AND the domain
/// contract — it translates data-layer [Exception]s into domain-layer
/// [Failure]s so nothing above it ever touches Dio or RAWG-specific errors.
class GamesRepositoryImpl implements GamesRepository {
  final GamesRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  GamesRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, PaginatedGames>> getLatestPs5Games({required int page}) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = await remoteDataSource.getLatestPs5Games(page: page);
      return Right(PaginatedGames(games: model.results, hasNextPage: model.hasNextPage));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, GameDetail>> getGameDetail({required int id}) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final model = await remoteDataSource.getGameDetail(id: id);
      return Right(model);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}
