import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../injection/injection_container.dart';
import '../../domain/entities/game_detail.dart';
import '../cubit/game_detail_cubit.dart';
import '../cubit/game_detail_state.dart';
import '../widgets/error_view.dart';
import '../widgets/metacritic_badge.dart';

class GameDetailPage extends StatelessWidget {
  final int gameId;

  const GameDetailPage({super.key, required this.gameId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GameDetailCubit>()..fetchDetail(gameId),
      child: BlocBuilder<GameDetailCubit, GameDetailState>(
        builder: (context, state) {
          switch (state.status) {
            case GameDetailStatus.initial:
            case GameDetailStatus.loading:
              return Scaffold(
                appBar: AppBar(),
                body: const Center(child: CircularProgressIndicator()),
              );
            case GameDetailStatus.failure:
              return Scaffold(
                appBar: AppBar(),
                body: ErrorView(
                  message: state.errorMessage ?? 'Failed to load game details.',
                  onRetry: () => context.read<GameDetailCubit>().fetchDetail(gameId),
                ),
              );
            case GameDetailStatus.success:
              return _GameDetailContent(detail: state.gameDetail!);
          }
        },
      ),
    );
  }
}

class _GameDetailContent extends StatelessWidget {
  final GameDetail detail;

  const _GameDetailContent({required this.detail});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final releaseLabel =
        detail.released != null ? DateFormat.yMMMd().format(detail.released!) : 'Unknown';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(detail.name, style: const TextStyle(fontSize: 14)),
              background: detail.backgroundImage != null
                  ? CachedNetworkImage(imageUrl: detail.backgroundImage!, fit: BoxFit.cover)
                  : Container(color: theme.colorScheme.surfaceContainerHighest),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(detail.name, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Released: $releaseLabel', style: theme.textTheme.bodyMedium),
                    const Spacer(),
                    MetacriticBadge(score: detail.metacriticScore),
                  ],
                ),
                const SizedBox(height: 16),
                if (detail.genres.isNotEmpty) ...[
                  Text('Genres', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        detail.genres.map((g) => Chip(label: Text(g))).toList(growable: false),
                  ),
                  const SizedBox(height: 16),
                ],
                Text('Description', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  detail.description.isNotEmpty ? detail.description : 'No description available.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                if (detail.platforms.isNotEmpty) ...[
                  Text('Available Platforms', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(detail.platforms.join(', ')),
                  const SizedBox(height: 16),
                ],
                if (detail.developers.isNotEmpty) ...[
                  Text('Developers', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(detail.developers.join(', ')),
                  const SizedBox(height: 16),
                ],
                if (detail.publishers.isNotEmpty) ...[
                  Text('Publishers', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(detail.publishers.join(', ')),
                  const SizedBox(height: 16),
                ],
                if (detail.screenshots.isNotEmpty) ...[
                  Text('Screenshots', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: detail.screenshots.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: detail.screenshots[index],
                          width: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
