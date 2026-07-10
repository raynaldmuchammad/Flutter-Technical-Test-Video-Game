import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../injection/injection_container.dart';
import '../cubit/games_list_cubit.dart';
import '../cubit/games_list_state.dart';
import '../widgets/error_view.dart';
import '../widgets/game_list_item.dart';
import 'game_detail_page.dart';

class GamesListPage extends StatelessWidget {
  const GamesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GamesListCubit>()..fetchFirstPage(),
      child: const _GamesListView(),
    );
  }
}

class _GamesListView extends StatefulWidget {
  const _GamesListView();

  @override
  State<_GamesListView> createState() => _GamesListViewState();
}

class _GamesListViewState extends State<_GamesListView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Trigger the next page slightly before hitting the absolute bottom so
    // the new items are ready by the time the user gets there.
    const threshold = 300.0;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - threshold) {
      context.read<GamesListCubit>().fetchNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Latest PS5 Games')),
      body: BlocBuilder<GamesListCubit, GamesListState>(
        builder: (context, state) {
          switch (state.status) {
            case GamesListStatus.initial:
            case GamesListStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case GamesListStatus.failure:
              return ErrorView(
                message: state.errorMessage ?? 'Failed to load games.',
                onRetry: () => context.read<GamesListCubit>().fetchFirstPage(),
              );
            case GamesListStatus.success:
            case GamesListStatus.loadingMore:
              if (state.games.isEmpty) {
                return const Center(child: Text('No games found for the last 12 months.'));
              }
              return RefreshIndicator(
                onRefresh: () => context.read<GamesListCubit>().refresh(),
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: state.games.length + 1,
                  itemBuilder: (context, index) {
                    if (index == state.games.length) {
                      return _buildFooter(state);
                    }
                    final game = state.games[index];
                    return GameListItem(
                      game: game,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => GameDetailPage(gameId: game.id)),
                      ),
                    );
                  },
                ),
              );
          }
        },
      ),
    );
  }

  Widget _buildFooter(GamesListState state) {
    if (state.status == GamesListStatus.loadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (!state.hasNextPage) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text("You've reached the end 🎮")),
      );
    }
    return const SizedBox(height: 24);
  }
}
