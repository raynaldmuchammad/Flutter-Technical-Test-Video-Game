import 'package:equatable/equatable.dart';

class GameDetail extends Equatable {
  final int id;
  final String name;
  final DateTime? released;
  final String? backgroundImage;
  final double? metacriticScore;
  final String description;
  final List<String> genres;
  final List<String> platforms;
  final List<String> developers;
  final List<String> publishers;
  final List<String> screenshots;

  const GameDetail({
    required this.id,
    required this.name,
    required this.released,
    required this.backgroundImage,
    required this.metacriticScore,
    required this.description,
    required this.genres,
    required this.platforms,
    required this.developers,
    required this.publishers,
    required this.screenshots,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        released,
        backgroundImage,
        metacriticScore,
        description,
        genres,
        platforms,
        developers,
        publishers,
        screenshots,
      ];
}
