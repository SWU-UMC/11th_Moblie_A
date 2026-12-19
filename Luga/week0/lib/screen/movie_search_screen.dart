import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/tmdb_movie_dto.dart';
import '../theme/app_colors.dart';
import '../view_model/load_phase.dart';
import '../view_model/paged_movies_view_model.dart';
import '../widget/movie_log_button.dart';
import '../widget/movie_page_footer.dart';

class MovieSearchScreen extends StatefulWidget {
    const MovieSearchScreen({super.key, required this.onOpenMovie});

    final Future<void> Function(TmdbMovieDto movie) onOpenMovie;

    @override
    State<MovieSearchScreen> createState() => _MovieSearchScreenState();
}

class _MovieSearchScreenState extends State<MovieSearchScreen> {
    final text = TextEditingController();

    String submittedQuery = '';
    String? inputError;

    void submitSearch(String value) {
        final query = value.trim();

        if (query.isEmpty) {
            setState(() => inputError = '검색어를 입력합니다.');
            return;
        }

        FocusScope.of(context).unfocus();
        setState(() {
            inputError = null;
            submittedQuery = query;
        });

        context.read<PagedMoviesViewModel>().loadInitial(query: query);
    }

    @override
    void dispose() {
        text.dispose();
        super.dispose();
    }

    OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: 1.2),
    );

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
            appBar: AppBar(
                title: Text(
                    '영화 검색',
                    style: textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                    ),
                ),
                centerTitle: true,
            ),
            body: SafeArea(
                child: Column(
                    children: [
                        Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                            child: TextField(
                                controller: text,
                                textInputAction: TextInputAction.search,
                                onSubmitted: submitSearch,
                                decoration: InputDecoration(
                                    hintText: '검색어 예시',
                                    errorText: inputError,
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                    ),
                                    suffixIcon: TextButton(
                                        onPressed: () => submitSearch(text.text),
                                        child: Text(
                                            '검색',
                                            style: textTheme.bodyMedium?.copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w700,
                                            ),
                                        ),
                                    ),
                                    border: _border(AppColors.primaryContainer),
                                    enabledBorder: _border(AppColors.primaryContainer),
                                    focusedBorder: _border(AppColors.primary),
                                ),
                            ),
                        ),
                        Expanded(
                            child: Consumer<PagedMoviesViewModel>(
                                builder: (context, vm, _) {
                                    // 검색 전에는 빈 화면
                                    if (vm.phase == LoadPhase.idle) {
                                        return const SizedBox.shrink();
                                    }
                                    if (vm.phase == LoadPhase.loading) {
                                        return const Center(child: CircularProgressIndicator());
                                    }
                                    if (vm.phase == LoadPhase.error) {
                                        return Center(
                                            child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                    Text(
                                                        '검색 결과를 불러오지 못했습니다.',
                                                        style: textTheme.titleMedium?.copyWith(
                                                            fontWeight: FontWeight.w700,
                                                            color: AppColors.textSecondary,
                                                        ),
                                                    ),
                                                    const SizedBox(height: 24),
                                                    MovieLogButton(
                                                        label: '다시 시도',
                                                        onPressed: () =>
                                                            vm.loadInitial(query: submittedQuery),
                                                    ),
                                                ],
                                            ),
                                        );
                                    }
                                    if (vm.phase == LoadPhase.empty) {
                                        return Center(
                                            child: Text(
                                                '검색 결과가 없습니다.',
                                                style: textTheme.titleMedium?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.textSecondary,
                                                ),
                                            ),
                                        );
                                    }

                                    return Column(
                                        children: [
                                            Expanded(
                                                child: _ResultList(
                                                    vm: vm,
                                                    onOpen: widget.onOpenMovie,
                                                ),
                                            ),
                                            MoviePageFooter(
                                                vm: vm,
                                                moreLabel: '검색 결과 더 보기',
                                            ),
                                        ],
                                    );
                                },
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}

class _ResultList extends StatelessWidget {
    const _ResultList({required this.vm, required this.onOpen});

    final PagedMoviesViewModel vm;
    final Future<void> Function(TmdbMovieDto movie) onOpen;

    @override
    Widget build(BuildContext context) {
        final textTheme = Theme.of(context).textTheme;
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
                final posterUrl = movie.posterUrl;

                return Material(
                    color: AppColors.surfaceLowest,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: AppColors.primaryContainer, width: 1.5),
                    ),
                    child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => onOpen(movie),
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
            },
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