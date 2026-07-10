import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_latest_ps5_games.dart';
import 'games_list_state.dart';

/// Drives the games list screen: initial load, pull-to-refresh, and
/// "load next page when the user scrolls to the bottom" pagination.
///
/// A Cubit (rather than a full Bloc) is used here because the interactions
/// are simple method calls (`fetchFirstPage`, `fetchNextPage`) with no need
/// for the event-transformation power (debounce/throttle/etc.) that Bloc's
/// event streams offer.
class GamesListCubit extends Cubit<GamesListState> {
  final GetLatestPs5Games getLatestPs5Games;

  GamesListCubit({required this.getLatestPs5Games}) : super(const GamesListState());

  Future<void> fetchFirstPage() async {
    emit(state.copyWith(status: GamesListStatus.loading));
    final result = await getLatestPs5Games(const GetLatestPs5GamesParams(page: 1));
    result.fold(
      (failure) => emit(state.copyWith(
        status: GamesListStatus.failure,
        errorMessage: failure.message,
      )),
      (page) => emit(state.copyWith(
        status: GamesListStatus.success,
        games: page.games,
        currentPage: 1,
        hasNextPage: page.hasNextPage,
      )),
    );
  }

  Future<void> refresh() => fetchFirstPage();

  Future<void> fetchNextPage() async {
    // Guard against duplicate fetches (e.g. multiple scroll-listener
    // callbacks firing before the first request resolves) and against
    // fetching past the last page.
    if (state.status == GamesListStatus.loadingMore || !state.hasNextPage) {
      return;
    }
    if (state.status != GamesListStatus.success) {
      return;
    }

    emit(state.copyWith(status: GamesListStatus.loadingMore));
    final nextPage = state.currentPage + 1;
    final result = await getLatestPs5Games(GetLatestPs5GamesParams(page: nextPage));
    result.fold(
      (failure) => emit(state.copyWith(
        // Keep already-loaded games visible; only surface the error and
        // revert to success so the user can retry scrolling.
        status: GamesListStatus.success,
        errorMessage: failure.message,
      )),
      (page) => emit(state.copyWith(
        status: GamesListStatus.success,
        games: [...state.games, ...page.games],
        currentPage: nextPage,
        hasNextPage: page.hasNextPage,
        errorMessage: null,
      )),
    );
  }
}
