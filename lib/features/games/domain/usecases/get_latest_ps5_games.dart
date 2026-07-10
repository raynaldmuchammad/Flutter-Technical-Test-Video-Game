import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/game.dart';
import '../repositories/games_repository.dart';

class GetLatestPs5GamesParams extends Equatable {
  final int page;

  const GetLatestPs5GamesParams({required this.page});

  @override
  List<Object?> get props => [page];
}

/// Encapsulates the single business rule of this feature: "get the latest
/// released PS5 games, page by page". Keeping this as its own use case
/// (rather than calling the repository directly from the Cubit) means the
/// business rule is unit-testable in isolation and reusable from anywhere
/// (e.g. a future search feature, widgets, background refresh, etc.).
class GetLatestPs5Games implements UseCase<PaginatedGames, GetLatestPs5GamesParams> {
  final GamesRepository repository;

  GetLatestPs5Games(this.repository);

  @override
  Future<Either<Failure, PaginatedGames>> call(GetLatestPs5GamesParams params) {
    return repository.getLatestPs5Games(page: params.page);
  }
}
