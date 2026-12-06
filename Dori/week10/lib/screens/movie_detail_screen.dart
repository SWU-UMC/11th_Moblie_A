
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/rating_requests.dart';
import '../data/services/favorite_api_service.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/rating_api_service.dart';
import '../view_models/auth_view_model.dart';
import '../widgets/rating_dialog.dart';
import '../widgets/tmdb_poster_image.dart';

class MovieDetailScreen extends StatefulWidget {
  const MovieDetailScreen({
    super.key,
    required this.movie,
  });

  final TmdbMovieDto movie;

  @override State<MovieDetailScreen> createState() => _DetailState();
}
class _DetailState extends State<MovieDetailScreen> {
  TmdbMovieDto get movie => widget.movie;
  bool? favorite;
  bool busy = false;
  @override void initState() { super.initState(); refresh(); }
  Future<void> refresh() async {
    if (!mounted) return;
    final auth = context.read<AuthViewModel>();
    final email = auth.member?.email;
    setState(() => busy = true);
    try { final value = await context.read<FavoriteApiService>().status(movie.id); if (mounted && auth.member?.email == email) setState(() => favorite = value); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("즐겨찾기 조회 실패. 다시 시도해 주세요."))); } finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> toggle() async {
    if (busy) return;
    if (favorite == null) { await refresh(); return; }
    final api = context.read<FavoriteApiService>();
    final auth = context.read<AuthViewModel>();
    final email = auth.member?.email;
    setState(() => busy = true);
    try { if (favorite!) { await api.remove(movie.id); } else { await api.add(movie.id); } if (mounted && auth.member?.email == email) setState(() => favorite = !favorite!); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("저장하지 못했습니다. 다시 시도해 주세요."))); } finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> _addRating(BuildContext context) async {
    final auth = context.read<AuthViewModel>();
    if (auth.status != AuthStatus.signedIn) return;

    final service = context.read<RatingApiService>();
    final favorites = context.read<FavoriteApiService>();
    final email = auth.member?.email;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RatingDialog(
        title: '평점을 남겨주세요',
        showFavorite: favorite == false,
        onSubmit: (input) async {
          try {
            final created = favorite == false ? await favorites.record(movie.id,input.score,input.comment,input.addToFavorites) : await service.createRating(
              CreateRatingRequest(
                movieId: movie.id,
                score: input.score,
                comment: input.comment,
              ),
            );
            if (auth.member?.email == email && auth.status == AuthStatus.signedIn) auth.addRating(created);
          } on DioException catch (error) {
            if (const {'AUTH401_2', 'AUTH401_3', 'AUTH401_4'}.contains(error.response?.data is Map ? (error.response?.data as Map)['code'] : null)) {
              await auth.expireSession();
            }
            throw Exception(
              writeMyRatingsErrorMessage(error),
            );
          }
        },
      ),
    );

    if (!context.mounted) return;

    if (saved == true) {
      await refresh();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('평점이 등록되었습니다.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(movie.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SizedBox(
            height: 280,
            child: TmdbPosterImage(path: movie.posterPath),
          ),
          const SizedBox(height: 20),
          Row(children: [Expanded(child: Text(
            movie.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          )), IconButton(tooltip: "즐겨찾기", onPressed: busy ? null : toggle, icon: busy ? const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2)) : Icon(favorite == true ? Icons.bookmark : Icons.bookmark_border))]),
          const SizedBox(height: 8),
          Text(
            'TMDB 평점: ${movie.voteAverage.toStringAsFixed(1)}',
          ),
          const SizedBox(height: 20),
          Text(
            movie.overview.isEmpty
                ? '줄거리 정보가 없습니다.'
                : movie.overview,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: busy || favorite == null ? null : () => _addRating(context),
            icon: const Icon(Icons.star),
            label: const Text('내 평점 등록하기'),
          ),
        ],
      ),
    );
  }
}
