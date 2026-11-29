import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_movie_dto.dart';
import '../view_models/favorites_view_model.dart';
import '../view_models/load_phase.dart';
import '../widgets/movielog_button.dart';
import '../widgets/tmdb_poster_image.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({
    super.key,
    required this.onOpenMovie,
  });

  final Future<void> Function(int movieId, TmdbMovieDto? movie) onOpenMovie;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<FavoritesViewModel>().refresh();
      }
    });
  }

  Future<void> _openDetail(
    BuildContext context,
    int movieId,
    TmdbMovieDto? movie,
  ) async {
    await widget.onOpenMovie(movieId, movie);
    if (!context.mounted) return;
    await context.read<FavoritesViewModel>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('내 즐겨찾기'),
        centerTitle: true,
      ),
      body: Consumer<FavoritesViewModel>(
        builder: (context, vm, _) {
          return switch (vm.phase) {
            LoadPhase.idle || LoadPhase.loading => const Center(
                child: CircularProgressIndicator(),
              ),
            LoadPhase.error => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        vm.errorMessage ?? '내 즐겨찾기 목록을 불러오지 못했습니다.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      MovieLogButton(
                        label: '다시 시도',
                        onPressed: vm.refresh,
                      ),
                    ],
                  ),
                ),
              ),
            LoadPhase.empty => const Center(
                child: Text('저장한 즐겨찾기 영화가 없습니다.'),
              ),
            LoadPhase.ready => RefreshIndicator(
                onRefresh: vm.refresh,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: vm.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = vm.items[index];
                    final movie = item.movie;
                    final title = movie?.title ?? '영화 #${item.favorite.movieId}';

                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: TmdbPosterImage(
                            posterPath: movie?.posterPath,
                            width: 52,
                            height: 78,
                          ),
                        ),
                        title: Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          movie != null
                              ? '${movie.releaseDate ?? ''} · 평점 ${movie.voteAverage}'
                              : (item.errorMessage ?? '영화 정보를 불러오지 못했습니다.'),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openDetail(
                          context,
                          item.favorite.movieId,
                          movie,
                        ),
                      ),
                    );
                  },
                ),
              ),
          };
        },
      ),
    );
  }
}