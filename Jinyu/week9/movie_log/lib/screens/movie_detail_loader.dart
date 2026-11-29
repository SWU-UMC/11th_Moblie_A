import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/session/auth_session_bridge.dart';
import '../core/storage/my_ratings_storage.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/favorite_api_service.dart';
import '../data/services/rating_api_service.dart';
import '../data/services/tmdb_movie_service.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/favorite_detail_view_model.dart';
import '../view_models/movie_detail_view_model.dart';
import 'movie_detail_screen.dart';

class MovieDetailLoader extends StatefulWidget {
  const MovieDetailLoader({
    super.key,
    required this.movieId,
    this.initialMovie,
  });

  final int movieId;
  final TmdbMovieDto? initialMovie;

  @override
  State<MovieDetailLoader> createState() => _MovieDetailLoaderState();
}

class _MovieDetailLoaderState extends State<MovieDetailLoader> {
  late final Future<TmdbMovieDto> _movieFuture;

  @override
  void initState() {
    super.initState();
    _movieFuture = widget.initialMovie != null
        ? Future.value(widget.initialMovie!)
        : context.read<TmdbMovieService>().fetchMovieDetail(widget.movieId);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthViewModel>();
    final bridge = context.read<AuthSessionBridge>();
    final accountId = auth.member?.email ?? '';

    return FutureBuilder<TmdbMovieDto>(
      future: _movieFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError || snapshot.data == null) {
          return const Scaffold(
            body: Center(child: Text('영화를 불러오지 못했습니다.')),
          );
        }

        return MultiProvider(
          providers: [
            ChangeNotifierProvider<MovieDetailViewModel>(
              create: (context) => MovieDetailViewModel(
                context.read<RatingApiService>(),
                auth,
                snapshot.data!,
                context.read<MyRatingsStorage>(),
              )..loadSavedRating(),
            ),
            ChangeNotifierProvider<FavoriteDetailViewModel>(
              create: (context) => FavoriteDetailViewModel(
                movieId: snapshot.data!.id,
                favoriteApi: context.read<FavoriteApiService>(),
                sessionGuard: bridge.guard,
                accountId: accountId,
                authViewModel: auth,
              )..load(),
            ),
          ],
          child: const MovieDetailScreen(),
        );
      },
    );
  }
}