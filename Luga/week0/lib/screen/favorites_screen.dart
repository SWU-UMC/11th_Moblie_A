import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_movie_dto.dart';
import '../view_model/favorites_view_model.dart';
import '../view_model/load_phase.dart';
import '../widget/common_app_bar.dart';
import '../theme/app_colors.dart';
import '../widget/poster_placeholder.dart';

class FavoritesScreen extends StatefulWidget {
    const FavoritesScreen({ super.key, required this.onOpenMovie });

    final Future<void> Function(TmdbMovieDto movie) onOpenMovie;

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

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const CommonAppBar(
            title: '내 즐겨찾기',
            centerTitle: true,
            showBackButton: true,
            fallbackLocation: '/my',
        ),
        body: Consumer<FavoritesViewModel>(
            builder: (context, vm, _) {
                if (vm.phase == LoadPhase.idle ||
                    vm.phase == LoadPhase.loading) {
                    return const Center(
                        child: CircularProgressIndicator(),
                    );
                }

                if (vm.phase == LoadPhase.empty) {
                    return const _EmptyState();
                }

                if (vm.phase == LoadPhase.error) {
                    return _ErrorState(
                        message: vm.errorMessage ?? '즐겨찾기를 불러오지 못했습니다.',
                        onRetry: vm.refresh,
                    );
                }

                return RefreshIndicator(
                    onRefresh: vm.refresh,
                    child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(24),
                        itemCount: vm.items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                            final item = vm.items[index]; 
                            final movie = item.movie;

                            final date = movie?.releaseDate;
                            final year = (date == null || date.length < 4) ? '' : date.substring(0, 4);
                            final genreNames = movie?.genres.map((g) => g.name).toList() ?? const [];
                            final subtitle = [
                                if (year.isNotEmpty) year,
                                if (genreNames.isNotEmpty) genreNames.join('/'),
                            ].join(' · ');
                            return _FavoriteCard(
                                title: movie?.title ?? 'TMDB #${item.favorite.movieId}',
                                subtitle: subtitle,
                                posterPath: movie?.posterPath,
                                failed: movie == null,
                                onRetry: () => vm.refresh(),
                                onTap: movie == null
                                    ? null
                                    : () async {
                                        await widget.onOpenMovie(movie);
                                        if (!mounted) return;
                                        await vm.refresh();
                                    },
                            );
                        },
                    ),
                );
            },
        ),
    );
}

class _FavoriteCard extends StatelessWidget {
    const _FavoriteCard({
        required this.title,
        required this.subtitle,
        required this.posterPath,
        required this.failed,
        required this.onRetry,
        required this.onTap,
    });

    static const _imageBase = 'https://image.tmdb.org/t/p/w185';

    final String title;
    final String subtitle;
    final String? posterPath;
    final bool failed;
    final VoidCallback onRetry;
    final VoidCallback? onTap;

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;

        return Material(
            color: AppColors.surfaceLowest,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.primaryContainer, width: 1.5),
            ),
            child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                    width: 64,
                                    height: 96,
                                    child: posterPath == null || failed
                                        ? const PosterPlaceholder()
                                        : Image.network(
                                            '$_imageBase$posterPath',
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) =>
                                                const PosterPlaceholder(),
                                        ),
                                ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        Text(
                                            title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                            ),
                                        ),
                                        const SizedBox(height: 6),
                                        if(subtitle.isNotEmpty)
                                            Text(
                                                subtitle,
                                                style: textTheme.bodyMedium?.copyWith(
                                                    color: AppColors.textSecondary,
                                                ),
                                            ),
                                        const SizedBox(height: 6),
                                        Text(
                                            '즐겨찾기한 영화',
                                            style: textTheme.bodyMedium?.copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w700,
                                            ),
                                        ),
                                        if (failed) ...[
                                            const SizedBox(height: 6),
                                            GestureDetector(
                                                onTap: onRetry,
                                                child: Text(
                                                    '정보 다시 불러오기',
                                                    style: textTheme.bodyMedium?.copyWith(
                                                        color: AppColors.primary,
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                            ),
                                        ],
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

class _EmptyState extends StatelessWidget {
    const _EmptyState();

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;
        return Center(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                    const Icon(Icons.bookmark_border, size: 36, color: AppColors.primary),
                    const SizedBox(height: 20),
                    Text(
                        '아직 즐겨찾기한 영화가 없습니다.',
                        style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                        ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                        '영화 상세에서 북마크를 눌러보세요.',
                        style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                ],
            ),
        );
    }
}

class _ErrorState extends StatelessWidget {
    const _ErrorState({required this.message, required this.onRetry});

    final String message;
    final VoidCallback onRetry;

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;
        return Center(
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        Text(
                            message,
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                            ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                                onPressed: onRetry,
                                style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                    ),
                                ),
                                child: const Text('다시 시도'),
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}