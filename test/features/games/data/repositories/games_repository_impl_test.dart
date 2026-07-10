import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ps5_games_app/core/error/exceptions.dart';
import 'package:ps5_games_app/core/error/failures.dart';
import 'package:ps5_games_app/core/network/network_info.dart';
import 'package:ps5_games_app/features/games/data/datasources/games_remote_data_source.dart';
import 'package:ps5_games_app/features/games/data/models/game_model.dart';
import 'package:ps5_games_app/features/games/data/repositories/games_repository_impl.dart';

class MockRemoteDataSource extends Mock implements GamesRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late GamesRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockNetworkInfo networkInfo;

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    networkInfo = MockNetworkInfo();
    repository = GamesRepositoryImpl(
      remoteDataSource: remoteDataSource,
      networkInfo: networkInfo,
    );
  });

  const tModel = PaginatedGamesModel(
    results: [
      GameModel(id: 1, name: 'Returnal', released: null, backgroundImage: null, metacriticScore: 86),
    ],
    hasNextPage: true,
  );

  group('getLatestPs5Games', () {
    test('returns NetworkFailure when device is offline (data source not called)', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.getLatestPs5Games(page: 1);

      expect(result, const Left<Failure, dynamic>(NetworkFailure()));
      expect(result.isLeft(), true);
      // Confirm the remote data source was never touched when offline.
      verifyNever(() => remoteDataSource.getLatestPs5Games(page: any(named: 'page')));
    });

    test('maps data source result to Right(PaginatedGames) when online', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.getLatestPs5Games(page: 1)).thenAnswer((_) async => tModel);

      final result = await repository.getLatestPs5Games(page: 1);

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('expected Right'),
        (paginated) {
          expect(paginated.games.length, 1);
          expect(paginated.hasNextPage, true);
        },
      );
    });

    test('maps ServerException to ServerFailure', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.getLatestPs5Games(page: 1))
          .thenThrow(const ServerException('boom'));

      final result = await repository.getLatestPs5Games(page: 1);

      expect(result, const Left<Failure, dynamic>(ServerFailure('boom')));
    });
  });
}
