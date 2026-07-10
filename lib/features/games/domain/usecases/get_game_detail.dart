import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/game_detail.dart';
import '../repositories/games_repository.dart';

class GetGameDetailParams extends Equatable {
  final int id;

  const GetGameDetailParams({required this.id});

  @override
  List<Object?> get props => [id];
}

class GetGameDetail implements UseCase<GameDetail, GetGameDetailParams> {
  final GamesRepository repository;

  GetGameDetail(this.repository);

  @override
  Future<Either<Failure, GameDetail>> call(GetGameDetailParams params) {
    return repository.getGameDetail(id: params.id);
  }
}
