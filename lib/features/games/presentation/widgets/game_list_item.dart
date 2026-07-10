import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/game.dart';
import 'metacritic_badge.dart';

/// A single row in the games list showing the background image, name,
/// release date, and Metacritic score, as required by the assignment.
class GameListItem extends StatelessWidget {
  final Game game;
  final VoidCallback onTap;

  const GameListItem({super.key, required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final releaseLabel = game.released != null
        ? DateFormat.yMMMd().format(game.released!)
        : 'Unknown release date';

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: game.backgroundImage != null
                      ? CachedNetworkImage(
                          imageUrl: game.backgroundImage!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(color: theme.colorScheme.surfaceContainerHighest),
                          errorWidget: (_, __, ___) => const Icon(Icons.videogame_asset),
                        )
                      : Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.videogame_asset),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(releaseLabel, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    MetacriticBadge(score: game.metacriticScore),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
