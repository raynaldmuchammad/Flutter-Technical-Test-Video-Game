import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ps5_games_app/core/error/failures.dart';
import 'package:ps5_games_app/features/games/domain/entities/game.dart';
import 'package:ps5_games_app/features/games/domain/repositories/games_repository.dart';
import 'package:ps5_games_app/features/games/domain/usecases/get_latest_ps5_games.dart';

class MockGamesRepository extends Mock implements GamesRepository {}

void main() {
  late GetLatestPs5Games useCase;
  late MockGamesRepository repository;

  setUp(() {
    repository = MockGamesRepository();
    useCase = GetLatestPs5Games(repository);
  });

  const page = 1;
  const tPaginatedGames = PaginatedGames(
    games: [
      Game(
        id: 1,
        name: 'Returnal',
        released: null,
        backgroundImage: null,
        metacriticScore: 86,
      ),
    ],
    hasNextPage: true,
  );

  test('should request page 1 of PS5 games from the repository and return it', () async {
    when(() => repository.getLatestPs5Games(page: page))
        .thenAnswer((_) async => const Right(tPaginatedGames));

    final result = await useCase(const GetLatestPs5GamesParams(page: page));

    expect(result, const Right(tPaginatedGames));
    verify(() => repository.getLatestPs5Games(page: page)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('should propagate a Failure when the repository call fails', () async {
    when(() => repository.getLatestPs5Games(page: page))
        .thenAnswer((_) async => const Left(NetworkFailure()));

    final result = await useCase(const GetLatestPs5GamesParams(page: page));

    expect(result, const Left(NetworkFailure()));
  });
}
