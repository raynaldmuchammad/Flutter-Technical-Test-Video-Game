import '../../domain/entities/game_detail.dart';

/// DTO mirroring RAWG's `GET /games/{id}` response.
///
/// Note: RAWG returns screenshots via a separate
/// `/games/{id}/screenshots` endpoint. To keep the assignment's single
/// "fetch game detail" call simple, this model accepts an optional
/// pre-fetched screenshot URL list that the remote data source merges in
/// after making a second, best-effort request.
class GameDetailModel extends GameDetail {
  const GameDetailModel({
    required super.id,
    required super.name,
    required super.released,
    required super.backgroundImage,
    required super.metacriticScore,
    required super.description,
    required super.genres,
    required super.platforms,
    required super.developers,
    required super.publishers,
    required super.screenshots,
  });

  factory GameDetailModel.fromJson(
    Map<String, dynamic> json, {
    List<String> screenshots = const [],
  }) {
    return GameDetailModel(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? 'Untitled',
      released: json['released'] == null
          ? null
          : DateTime.tryParse(json['released'] as String),
      backgroundImage: json['background_image'] as String?,
      metacriticScore: (json['metacritic'] as num?)?.toDouble(),
      // RAWG descriptions come as raw HTML; strip tags for plain display.
      description: _stripHtml((json['description'] as String?) ?? ''),
      genres: _extractNames(json['genres']),
      platforms: _extractPlatformNames(json['platforms']),
      developers: _extractNames(json['developers']),
      publishers: _extractNames(json['publishers']),
      screenshots: screenshots,
    );
  }

  static List<String> _extractNames(dynamic list) {
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => e['name'] as String?)
        .whereType<String>()
        .toList();
  }

  static List<String> _extractPlatformNames(dynamic list) {
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => (e['platform'] as Map<String, dynamic>?)?['name'] as String?)
        .whereType<String>()
        .toList();
  }

  static String _stripHtml(String htmlOrText) {
    return htmlOrText.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }
}
