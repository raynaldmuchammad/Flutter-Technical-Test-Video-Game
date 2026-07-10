import 'package:equatable/equatable.dart';

/// Domain-level representation of a game as shown in the list screen.
///
/// This is intentionally decoupled from the RAWG JSON shape (see
/// `data/models/game_model.dart`) so the presentation layer never needs to
/// know anything about the API's field names or structure.
class Game extends Equatable {
  final int id;
  final String name;
  final DateTime? released;
  final String? backgroundImage;
  final double? metacriticScore;

  const Game({
    required this.id,
    required this.name,
    required this.released,
    required this.backgroundImage,
    required this.metacriticScore,
  });

  @override
  List<Object?> get props => [id, name, released, backgroundImage, metacriticScore];
}

/// A single page of games plus whether another page is available, used by
/// the cubit to drive pagination.
class PaginatedGames extends Equatable {
  final List<Game> games;
  final bool hasNextPage;

  const PaginatedGames({required this.games, required this.hasNextPage});

  @override
  List<Object?> get props => [games, hasNextPage];
}
