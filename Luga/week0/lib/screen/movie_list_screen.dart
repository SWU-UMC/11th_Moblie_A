import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/models/tmdb_genre_dto.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../view_model/load_phase.dart';
import '../view_model/paged_movies_view_model.dart';
import '../widget/empty_view.dart';
import '../widget/error_view.dart';
import '../widget/loading_view.dart';
import '../widget/movie_page_footer.dart';
import '../widget/responsive_container.dart';
import '../theme/app_colors.dart';

class MovieListScreen extends StatelessWidget {
    const MovieListScreen({super.key});

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
            body: SafeArea(
                child: ResponsiveContainer(
                    child: Column(
                        children: [
                            // 제목: 가운데 정렬
                            Padding(
                                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                                child: Center(
                                    child: Text(
                                        '영화',
                                        style: textTheme.titleLarge?.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w700,
                                        ),
                                    ),
                                ),
                            ),
                            // 장르 칩 + 오른쪽 '검색'
                            const _GenreChipsRow(),
                            const SizedBox(height: 16),
                            Expanded(
                                child: Consumer<PagedMoviesViewModel>(
                                    builder: (context, vm, child) {
                                        void reload() => vm.genres.isEmpty
                                            ? vm.loadInitialWithGenres()
                                            : vm.loadInitial(genreId: vm.selectedGenreId);
                                        return switch (vm.phase) {
                                            LoadPhase.idle || LoadPhase.loading =>
                                                const LoadingView(),
                                            LoadPhase.error => ErrorView(onRetry: reload),
                                            LoadPhase.empty => EmptyView(
                                                message: '아직 등록된 영화가 없어요.',
                                                actionLabel: '새로고침',
                                                onAction: reload,
                                            ),
                                            LoadPhase.ready => Column(
                                                children: [
                                                    Expanded(child: _MovieList(vm: vm)),
                                                    MoviePageFooter(vm: vm),
                                                ],
                                            ),
                                        };
                                    },
                                ),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}

class _GenreChipsRow extends StatelessWidget {
    const _GenreChipsRow();

    @override
    Widget build(BuildContext context) {
        final genres = context
            .select<PagedMoviesViewModel, List<TmdbGenreDto>>((vm) => vm.genres);
        final selectedId =
            context.select<PagedMoviesViewModel, int?>((vm) => vm.selectedGenreId);
        final isLoading =
            context.select<PagedMoviesViewModel, bool>((vm) => vm.isLoading);

        return Padding(
            padding: const EdgeInsets.only(left: 24, right: 8),
            child: SizedBox(
                height: 40,
                child: Row(
                    children: [
                        // 칩은 남은 폭 안에서만 스크롤되어 '검색'과 겹치지 않습니다.
                        Expanded(
                            child: IgnorePointer(
                                ignoring: isLoading,
                                child: AnimatedOpacity(
                                    opacity: isLoading ? 0.5 : 1.0,
                                    duration: const Duration(milliseconds: 150),
                                    child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: genres.isEmpty ? 0 : genres.length + 1,
                                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                                        itemBuilder: (context, index) {
                                            final genre = index == 0 ? null : genres[index - 1];
                                            final isSelected = selectedId == genre?.id;
                                            return ChoiceChip(
                                                label: Text(
                                                    genre?.name ?? '전체',
                                                    softWrap: false,
                                                ),
                                                selected: isSelected,
                                                showCheckmark: false,
                                                onSelected: (_) => context
                                                    .read<PagedMoviesViewModel>()
                                                    .selectGenre(genre?.id),
                                                selectedColor: AppColors.primary,
                                                backgroundColor: AppColors.primaryLight,
                                                labelStyle: TextStyle(
                                                    color: isSelected
                                                        ? Colors.white
                                                        : AppColors.textPrimary,
                                                    fontWeight: FontWeight.w600,
                                                ),
                                                shape: const StadiumBorder(),
                                                side: BorderSide.none,
                                            );
                                        },
                                    ),
                                ),
                            ),
                        ),
                        TextButton(
                            onPressed: () => context.push('/movies/search'),
                            child: Text(
                                '검색',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                ),
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}

class _MovieList extends StatelessWidget {
    const _MovieList({required this.vm});

    final PagedMoviesViewModel vm;

    @override
    Widget build(BuildContext context) {
        final genreNames = {for (final g in vm.genres) g.id: g.name};

        return ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            itemCount: vm.movies.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
                final movie = vm.movies[index];
                final date = movie.releaseDate;
                final year = (date == null || date.length < 4) ? '' : date.substring(0, 4);
                final genres = movie.genreIds
                    .map((id) => genreNames[id])
                    .whereType<String>()
                    .take(2)
                    .toList();
                final subtitle = [
                    if (year.isNotEmpty) year,
                    if (genres.isNotEmpty) genres.join('/'),
                ].join(' · ');

                return _MovieCard(
                    movie: movie,
                    subtitle: subtitle,
                    onTap: () => context.push('/movies/${movie.id}', extra: movie),
                );
            },
        );
    }
}

class _MovieCard extends StatelessWidget {
    const _MovieCard({
        required this.movie,
        required this.subtitle,
        required this.onTap,
    });

    final TmdbMovieDto movie;
    final String subtitle;
    final VoidCallback onTap;

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;
        final posterUrl = movie.posterUrl;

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
                                    child: posterUrl == null
                                        ? const _Placeholder()
                                        : Image.network(
                                            posterUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => const _Placeholder(),
                                        ),
                                ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        Text(
                                            movie.title.isEmpty ? '제목 없음' : movie.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                            ),
                                        ),
                                        if (subtitle.isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            Text(
                                                subtitle,
                                                style: textTheme.bodyMedium?.copyWith(
                                                    color: AppColors.textSecondary,
                                                ),
                                            ),
                                        ],
                                        const SizedBox(height: 6),
                                        Text(
                                            '★ ${movie.voteAverage.toStringAsFixed(1)}',
                                            style: textTheme.bodyMedium?.copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w700,
                                            ),
                                        ),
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

class _Placeholder extends StatelessWidget {
    const _Placeholder();

    @override
    Widget build(BuildContext context) => Container(
        color: AppColors.primaryLight,
        child: const Center(
            child: Icon(Icons.movie_outlined, size: 28, color: AppColors.primary),
        ),
    );
}