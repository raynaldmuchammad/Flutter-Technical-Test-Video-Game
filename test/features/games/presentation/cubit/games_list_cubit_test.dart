import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ps5_games_app/core/error/failures.dart';
import 'package:ps5_games_app/features/games/domain/entities/game.dart';
import 'package:ps5_games_app/features/games/domain/usecases/get_latest_ps5_games.dart';
import 'package:ps5_games_app/features/games/presentation/cubit/games_list_cubit.dart';
import 'package:ps5_games_app/features/games/presentation/cubit/games_list_state.dart';

class MockGetLatestPs5Games extends Mock implements GetLatestPs5Games {}

void main() {
  late MockGetLatestPs5Games getLatestPs5Games;
  late GamesListCubit cubit;

  setUpAll(() {
    registerFallbackValue(const GetLatestPs5GamesParams(page: 1));
  });

  setUp(() {
    getLatestPs5Games = MockGetLatestPs5Games();
    cubit = GamesListCubit(getLatestPs5Games: getLatestPs5Games);
  });

  tearDown(() => cubit.close());

  const gamePage1 = PaginatedGames(
    games: [
      Game(
          id: 1,
          name: 'Returnal',
          released: null,
          backgroundImage: null,
          metacriticScore: 86),
    ],
    hasNextPage: true,
  );

  const gamePage2 = PaginatedGames(
    games: [
      Game(
          id: 2,
          name: 'Ratchet & Clank',
          released: null,
          backgroundImage: null,
          metacriticScore: 88),
    ],
    hasNextPage: false,
  );

  test('initial state is correct', () {
    expect(cubit.state, const GamesListState());
  });

  group('fetchFirstPage', () {
    blocTest<GamesListCubit, GamesListState>(
      'emits [loading, success] when data is fetched successfully',
      setUp: () {
        when(() => getLatestPs5Games(const GetLatestPs5GamesParams(page: 1)))
            .thenAnswer((_) async => const Right(gamePage1));
      },
      build: () => cubit,
      act: (c) => c.fetchFirstPage(),
      expect: () => [
        const GamesListState(status: GamesListStatus.loading),
        GamesListState(
          status: GamesListStatus.success,
          games: gamePage1.games,
          currentPage: 1,
          hasNextPage: true,
        ),
      ],
    );

    blocTest<GamesListCubit, GamesListState>(
      'emits [loading, failure] when the use case returns a Failure',
      setUp: () {
        when(() => getLatestPs5Games(const GetLatestPs5GamesParams(page: 1)))
            .thenAnswer((_) async =>
                const Left(NetworkFailure('No internet connection.')));
      },
      build: () => cubit,
      act: (c) => c.fetchFirstPage(),
      expect: () => [
        const GamesListState(status: GamesListStatus.loading),
        const GamesListState(
          status: GamesListStatus.failure,
          errorMessage: 'No internet connection.',
        ),
      ],
    );
  });

  group('fetchNextPage', () {
    blocTest<GamesListCubit, GamesListState>(
      'appends the next page and updates hasNextPage/currentPage',
      setUp: () {
        when(() => getLatestPs5Games(const GetLatestPs5GamesParams(page: 1)))
            .thenAnswer((_) async => const Right(gamePage1));
        when(() => getLatestPs5Games(const GetLatestPs5GamesParams(page: 2)))
            .thenAnswer((_) async => const Right(gamePage2));
      },
      build: () => cubit,
      act: (c) async {
        await c.fetchFirstPage();
        await c.fetchNextPage();
      },
      expect: () => [
        const GamesListState(status: GamesListStatus.loading),
        GamesListState(
          status: GamesListStatus.success,
          games: gamePage1.games,
          currentPage: 1,
          hasNextPage: true,
        ),
        GamesListState(
          status: GamesListStatus.loadingMore,
          games: gamePage1.games,
          currentPage: 1,
          hasNextPage: true,
        ),
        GamesListState(
          status: GamesListStatus.success,
          games: [...gamePage1.games, ...gamePage2.games],
          currentPage: 2,
          hasNextPage: false,
        ),
      ],
    );

    blocTest<GamesListCubit, GamesListState>(
      'does nothing when hasNextPage is false',
      seed: () => const GamesListState(
        status: GamesListStatus.success,
        games: [],
        currentPage: 1,
        hasNextPage: false,
      ),
      build: () => cubit,
      act: (c) => c.fetchNextPage(),
      expect: () => <GamesListState>[],
      verify: (_) {
        verifyNever(() => getLatestPs5Games(any()));
      },
    );
  });
}
