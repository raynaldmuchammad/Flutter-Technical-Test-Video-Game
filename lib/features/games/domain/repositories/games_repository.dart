import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/game.dart';
import '../entities/game_detail.dart';

/// Contract the domain layer depends on. The concrete implementation lives
/// in the data layer (`GamesRepositoryImpl`) and is injected via DI — the
/// use cases and cubits below never know RAWG or Dio exist.
abstract class GamesRepository {
  /// Fetches the latest released PS5 games, [page] at a time.
  Future<Either<Failure, PaginatedGames>> getLatestPs5Games({required int page});

  /// Fetches full details for a single game by its RAWG [id].
  Future<Either<Failure, GameDetail>> getGameDetail({required int id});
}
