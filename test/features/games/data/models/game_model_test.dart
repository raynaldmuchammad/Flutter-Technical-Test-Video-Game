import 'package:flutter_test/flutter_test.dart';
import 'package:ps5_games_app/features/games/data/models/game_model.dart';

void main() {
  group('GameModel.fromJson', () {
    test('parses a complete RAWG game JSON object', () {
      final json = {
        'id': 437049,
        'name': 'FIFA 21',
        'released': '2020-10-06',
        'background_image': 'https://example.com/fifa21.jpg',
        'metacritic': 79,
      };

      final model = GameModel.fromJson(json);

      expect(model.id, 437049);
      expect(model.name, 'FIFA 21');
      expect(model.released, DateTime(2020, 10, 6));
      expect(model.backgroundImage, 'https://example.com/fifa21.jpg');
      expect(model.metacriticScore, 79.0);
    });

    test('falls back gracefully when optional fields are missing/null', () {
      final json = {
        'id': 1,
        'name': null,
        'released': null,
        'background_image': null,
        'metacritic': null,
      };

      final model = GameModel.fromJson(json);

      expect(model.name, 'Untitled');
      expect(model.released, isNull);
      expect(model.backgroundImage, isNull);
      expect(model.metacriticScore, isNull);
    });
  });

  group('PaginatedGamesModel.fromJson', () {
    test('reports hasNextPage true when a next URL is present', () {
      final json = {
        'next': 'https://api.rawg.io/api/games?page=2',
        'results': [
          {'id': 1, 'name': 'Returnal'},
        ],
      };

      final model = PaginatedGamesModel.fromJson(json);

      expect(model.hasNextPage, true);
      expect(model.results.length, 1);
    });

    test('reports hasNextPage false when next is null', () {
      final json = {'next': null, 'results': []};

      final model = PaginatedGamesModel.fromJson(json);

      expect(model.hasNextPage, false);
      expect(model.results, isEmpty);
    });
  });
}
