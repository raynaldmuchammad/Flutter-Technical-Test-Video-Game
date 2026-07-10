import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ps5_games_app/core/error/failures.dart';
import 'package:ps5_games_app/features/games/domain/entities/game_detail.dart';
import 'package:ps5_games_app/features/games/domain/usecases/get_game_detail.dart';
import 'package:ps5_games_app/features/games/presentation/cubit/game_detail_cubit.dart';
import 'package:ps5_games_app/features/games/presentation/cubit/game_detail_state.dart';

class MockGetGameDetail extends Mock implements GetGameDetail {}

void main() {
  late MockGetGameDetail getGameDetail;
  late GameDetailCubit cubit;

  setUpAll(() {
    registerFallbackValue(const GetGameDetailParams(id: 1));
  });

  setUp(() {
    getGameDetail = MockGetGameDetail();
    cubit = GameDetailCubit(getGameDetail: getGameDetail);
  });

  tearDown(() => cubit.close());

  const tDetail = GameDetail(
    id: 437049,
    name: 'FIFA 21',
    released: null,
    backgroundImage: null,
    metacriticScore: 79,
    description: 'A football game.',
    genres: ['Sports'],
    platforms: ['PlayStation 5'],
    developers: ['EA Vancouver'],
    publishers: ['Electronic Arts'],
    screenshots: [],
  );

  blocTest<GameDetailCubit, GameDetailState>(
    'emits [loading, success] when detail is fetched successfully',
    setUp: () {
      when(() => getGameDetail(const GetGameDetailParams(id: 437049)))
          .thenAnswer((_) async => const Right(tDetail));
    },
    build: () => cubit,
    act: (c) => c.fetchDetail(437049),
    expect: () => [
      const GameDetailState(status: GameDetailStatus.loading),
      const GameDetailState(status: GameDetailStatus.success, gameDetail: tDetail),
    ],
  );

  blocTest<GameDetailCubit, GameDetailState>(
    'emits [loading, failure] when the use case fails',
    setUp: () {
      when(() => getGameDetail(const GetGameDetailParams(id: 437049)))
          .thenAnswer((_) async => const Left(ServerFailure('Server responded with 500')));
    },
    build: () => cubit,
    act: (c) => c.fetchDetail(437049),
    expect: () => [
      const GameDetailState(status: GameDetailStatus.loading),
      const GameDetailState(
        status: GameDetailStatus.failure,
        errorMessage: 'Server responded with 500',
      ),
    ],
  );
}
