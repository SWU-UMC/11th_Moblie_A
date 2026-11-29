import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_genre_dto.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/tmdb_movie_service.dart';
import '../themes/app_colors.dart';
import '../view_models/load_phase.dart';
import '../view_models/paged_movies_view_model.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_list_empty.dart';
import '../widgets/movie_list_error.dart';
import '../widgets/movie_list_loading.dart';
import '../widgets/movie_page_footer.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  List<TmdbGenreDto> _genres = const [];
  int? _selectedGenreId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final tmdb = context.read<TmdbMovieService>();
      try {
        final genres = await tmdb.fetchGenres();
        if (mounted) {
          setState(() => _genres = genres);
        }
      } catch (_) {}
      if (mounted) {
        context.read<PagedMoviesViewModel>().loadInitial(
              genreId: _selectedGenreId,
            );
      }
    });
  }

  void _onSelectGenre(int? genreId) {
    setState(() => _selectedGenreId = genreId);
    context.read<PagedMoviesViewModel>().loadInitial(genreId: genreId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '영화',
          style: TextStyle(
            color: AppColors.violet,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.search,
              color: AppColors.violet,
            ),
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: Consumer<PagedMoviesViewModel>(
        builder: (context, viewModel, child) {
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('전체'),
                        selected: _selectedGenreId == null,
                        showCheckmark: false,
                        backgroundColor: AppColors.violet.withOpacity(0.1),
                        selectedColor: AppColors.violet,
                        side: BorderSide.none,
                        shape: const StadiumBorder(),
                        labelStyle: TextStyle(
                          color: _selectedGenreId == null
                              ? Colors.white
                              : AppColors.gray,
                        ),
                        onSelected: (_) => _onSelectGenre(null),
                      ),
                    ),
                    ..._genres.map(
                      (genre) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(genre.name),
                          selected: _selectedGenreId == genre.id,
                          showCheckmark: false,
                          backgroundColor: AppColors.violet.withOpacity(0.1),
                          selectedColor: AppColors.violet,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: TextStyle(
                            color: _selectedGenreId == genre.id
                                ? Colors.white
                                : AppColors.gray,
                          ),
                          onSelected: (_) => _onSelectGenre(genre.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: switch (viewModel.phase) {
                  LoadPhase.idle || LoadPhase.loading =>
                    const MovieListLoading(),
                  LoadPhase.error => MovieListError(
                      onRetry: () => viewModel.loadInitial(
                        genreId: _selectedGenreId,
                      ),
                    ),
                  LoadPhase.empty => const MovieListEmpty(),
                  LoadPhase.ready => CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 24,
                              childAspectRatio: 0.65,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final dto = viewModel.movies[index];
                                return GestureDetector(
                                  onTap: () => context.push(
                                    '/movies/${dto.id}',
                                    extra: dto,
                                  ),
                                  child: IgnorePointer(
                                    child: MovieCard(movie: dto.toDomain()),
                                  ),
                                );
                              },
                              childCount: viewModel.movies.length,
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: MoviePageFooter(vm: viewModel),
                        ),
                      ],
                    ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}