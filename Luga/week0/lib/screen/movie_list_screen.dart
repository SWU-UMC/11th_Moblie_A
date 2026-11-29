import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/tmdb_genre_dto.dart';
import '../view_model/load_phase.dart';
import '../view_model/paged_movies_view_model.dart';
import '../widget/empty_view.dart';
import '../widget/error_view.dart';
import '../widget/loading_view.dart';
import '../widget/movie_grid.dart';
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
                            Padding(
                                padding: const EdgeInsets.all(24),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                        Text(
                                            '영화',
                                            style: textTheme.titleLarge
                                                ?.copyWith(color: AppColors.primary),
                                        ),
                                        GestureDetector(
                                            onTap: () {},
                                            child: const Icon(Icons.search),
                                        ),
                                    ],
                                ),
                            ),
                            const _GenreChips(),
                            const SizedBox(height: 16),
                            Expanded(
                                child: Consumer<PagedMoviesViewModel>(
                                    builder: (context, vm, child) {
                                        final genreId = vm.selectedGenreId;
                                        return switch (vm.phase) {
                                            LoadPhase.idle || LoadPhase.loading =>
                                                const LoadingView(),
                                            LoadPhase.error => ErrorView(
                                                onRetry: () => vm.loadInitial(genreId: genreId),
                                            ),
                                            LoadPhase.empty => EmptyView(
                                                message: '아직 등록된 영화가 없어요.',
                                                actionLabel: '새로고침',
                                                onAction: () => vm.loadInitial(genreId: genreId),
                                            ),
                                            LoadPhase.ready => Column(
                                                children: [
                                                    Expanded(
                                                        child: MovieGrid(
                                                            movies: vm.movies,
                                                            genreNames: {
                                                                for (final g in vm.genres) g.id: g.name,
                                                            },
                                                        ),
                                                    ),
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

class _GenreChips extends StatelessWidget {
    const _GenreChips();

    @override
    Widget build(BuildContext context) {
        final genres = context
            .select<PagedMoviesViewModel, List<TmdbGenreDto>>((vm) => vm.genres);
        final selectedId =
            context.select<PagedMoviesViewModel, int?>((vm) => vm.selectedGenreId);
        final isLoading =
            context.select<PagedMoviesViewModel, bool>((vm) => vm.isLoading);

        if (genres.isEmpty) return const SizedBox(height: 40);

        return IgnorePointer(
            ignoring: isLoading,
            child: AnimatedOpacity(
                opacity: isLoading ? 0.5 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SizedBox(
                        height: 40,
                        child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: genres.length + 1,
                            separatorBuilder: (_, _) => const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                                final genre = index == 0 ? null : genres[index - 1];
                                final isSelected = selectedId == genre?.id;

                                return ChoiceChip(
                                    label: Text(
                                        genre?.name ?? '전체',
                                        overflow: TextOverflow.visible,
                                        softWrap: false,
                                    ),
                                    selected: isSelected,
                                    showCheckmark: false,
                                    onSelected: (_) => context
                                        .read<PagedMoviesViewModel>()
                                        .loadInitial(genreId: genre?.id),
                                    selectedColor: AppColors.primary,
                                    backgroundColor: AppColors.primaryLight,
                                    labelStyle: TextStyle(
                                        color: isSelected ? Colors.white : AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                    ),
                                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                                    shape: const StadiumBorder(),
                                    side: BorderSide.none,
                                );
                            },
                        ),
                    ),
                ),
            ),
        );
    }
}