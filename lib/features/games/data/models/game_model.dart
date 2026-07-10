import '../../domain/entities/game.dart';

/// Data Transfer Object mirroring a single entry in RAWG's
/// `GET /games` `results` array. Extends the domain [Game] entity so it can
/// be passed straight to the domain/presentation layers via `toEntity()`
/// (here, simply `this`, since GameModel *is* a Game) without any manual
/// mapping boilerplate, while still isolating JSON parsing to this file.
class GameModel extends Game {
  const GameModel({
    required super.id,
    required super.name,
    required super.released,
    required super.backgroundImage,
    required super.metacriticScore,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? 'Untitled',
      released: json['released'] == null
          ? null
          : DateTime.tryParse(json['released'] as String),
      backgroundImage: json['background_image'] as String?,
      metacriticScore: (json['metacritic'] as num?)?.toDouble(),
    );
  }
}

/// Wraps a single page of the RAWG `GET /games` response: the parsed
/// [results] plus whether a `next` page URL was present.
class PaginatedGamesModel {
  final List<GameModel> results;
  final bool hasNextPage;

  const PaginatedGamesModel({required this.results, required this.hasNextPage});

  factory PaginatedGamesModel.fromJson(Map<String, dynamic> json) {
    final results = (json['results'] as List<dynamic>? ?? [])
        .map((e) => GameModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return PaginatedGamesModel(
      results: results,
      hasNextPage: json['next'] != null,
    );
  }
}
