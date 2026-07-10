import 'package:equatable/equatable.dart';
import '../../domain/entities/game.dart';

enum GamesListStatus { initial, loading, loadingMore, success, failure }

/// A single immutable state class (rather than one class per state) keeps
/// the "loading more while already showing a list" case simple: the UI can
/// show the existing [games] AND a trailing spinner at the same time by
/// checking `status == loadingMore` while `games.isNotEmpty`.
class GamesListState extends Equatable {
  final GamesListStatus status;
  final List<Game> games;
  final int currentPage;
  final bool hasNextPage;
  final String? errorMessage;

  const GamesListState({
    this.status = GamesListStatus.initial,
    this.games = const [],
    this.currentPage = 0,
    this.hasNextPage = true,
    this.errorMessage,
  });

  GamesListState copyWith({
    GamesListStatus? status,
    List<Game>? games,
    int? currentPage,
    bool? hasNextPage,
    String? errorMessage,
  }) {
    return GamesListState(
      status: status ?? this.status,
      games: games ?? this.games,
      currentPage: currentPage ?? this.currentPage,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, games, currentPage, hasNextPage, errorMessage];
}
