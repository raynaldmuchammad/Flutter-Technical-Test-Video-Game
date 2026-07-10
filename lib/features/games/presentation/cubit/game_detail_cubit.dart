import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_game_detail.dart';
import 'game_detail_state.dart';

/// Loads full details for a single game. Kept separate from
/// [GamesListCubit] so the detail screen has its own independent lifecycle
/// (e.g. it can be pushed/popped repeatedly without re-fetching the list),
/// and each cubit stays focused on a single responsibility.
class GameDetailCubit extends Cubit<GameDetailState> {
  final GetGameDetail getGameDetail;

  GameDetailCubit({required this.getGameDetail}) : super(const GameDetailState());

  Future<void> fetchDetail(int id) async {
    emit(state.copyWith(status: GameDetailStatus.loading));
    final result = await getGameDetail(GetGameDetailParams(id: id));
    result.fold(
      (failure) => emit(state.copyWith(
        status: GameDetailStatus.failure,
        errorMessage: failure.message,
      )),
      (detail) => emit(state.copyWith(
        status: GameDetailStatus.success,
        gameDetail: detail,
      )),
    );
  }
}
