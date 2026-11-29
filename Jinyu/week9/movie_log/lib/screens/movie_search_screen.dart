import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_movie_dto.dart';
import '../view_models/load_phase.dart';
import '../view_models/paged_movies_view_model.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_list_empty.dart';
import '../widgets/movie_list_error.dart';
import '../widgets/movie_list_loading.dart';
import '../widgets/movie_page_footer.dart';

class MovieSearchScreen extends StatefulWidget {
  const MovieSearchScreen({super.key});

  @override
  State<MovieSearchScreen> createState() => _MovieSearchScreenState();
}

class _MovieSearchScreenState extends State<MovieSearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitSearch() {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    context.read<PagedMoviesViewModel>().loadInitial(query: query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: '영화 제목을 검색해 보세요',
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                setState(() {});
              },
            ),
          ),
          onSubmitted: (_) => _submitSearch(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _submitSearch,
          ),
        ],
      ),
      body: Consumer<PagedMoviesViewModel>(
        builder: (context, vm, _) {
          if (vm.phase == LoadPhase.idle) {
            return const Center(
              child: Text('검색어를 입력하고 검색 버튼을 눌러주세요.'),
            );
          }

          return switch (vm.phase) {
            LoadPhase.idle => const SizedBox.shrink(),
            LoadPhase.loading => const MovieListLoading(),
            LoadPhase.error => MovieListError(
                onRetry: _submitSearch,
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
                          final dto = vm.movies[index];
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
                        childCount: vm.movies.length,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: MoviePageFooter(vm: vm),
                  ),
                ],
              ),
          };
        },
      ),
    );
  }
}