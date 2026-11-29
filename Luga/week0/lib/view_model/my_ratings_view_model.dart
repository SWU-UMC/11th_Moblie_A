import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../data/models/rating_with_movie.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/rating_api_service.dart';
import '../data/services/tmdb_movie_service.dart';
import 'auth_view_model.dart';
import '../core/network/api_error.dart';

enum MyRatingsLoadStatus { idle, loading, success, empty, error }

class MyRatingsViewModel extends ChangeNotifier {
  MyRatingsViewModel(this._service, this._movieService, this._auth) {
    _auth.addListener(_onAuthChanged);
  }

  final RatingApiService _service;
  final TmdbMovieService _movieService;
  final AuthViewModel _auth;

  final Map<int, TmdbMovieDto?> _movieCache = {};
  int _requestVersion = 0;
  bool _disposed = false;
  bool _isWriting = false;
  bool get isWriting => _isWriting;

  List<RatingWithMovie> ratings = const [];
  MyRatingsLoadStatus status = MyRatingsLoadStatus.idle;
  String? message;

  void _onAuthChanged() {
    if(_disposed || _isWriting) return;
    load();
  }

  Future<void> load({bool silent = false}) async {
    final version = ++_requestVersion;
    final source = List.of(_auth.sessionRatings);

    if(source.isEmpty) {
      ratings = const [];
      status = MyRatingsLoadStatus.empty;
      message = null;
      _notify();
      return;
    }

    // 이미 목록이 있으면 로딩 화면으로 바꾸지 않고 갱신합니다.
    if (ratings.isEmpty) status = MyRatingsLoadStatus.loading;
    message = null;
    _notify();

    try {
      final entries = <RatingWithMovie>[];
      var missingMovies = 0;
      
      // 같은 movieId는 캐시를 쓰고, 영화 조회 실패가 평점 목록을 지우지 않습니다.
      for (final rating in source) {
        if (_disposed || version != _requestVersion) return;
        if (!_movieCache.containsKey(rating.movieId)) {
          try {
            _movieCache[rating.movieId] =
                await _movieService.findMovieById(rating.movieId);
          } on DioException {
            // 일시적 네트워크 실패는 캐시하지 않습니다. 다음 로딩에서 재시도합니다.
          }
        }
        final movie = _movieCache[rating.movieId];
        if (movie == null) missingMovies++;
        entries.add(RatingWithMovie(rating: rating, movie: movie));
      }

      if (_disposed || version != _requestVersion) return;
      ratings = entries;
      status = MyRatingsLoadStatus.success;
      if (missingMovies > 0) {
        message = '일부 영화 정보를 가져오지 못해 제목·포스터를 대신 표시합니다.';
      }
    } catch (_) {
      if (_disposed || version != _requestVersion) return;
      status = MyRatingsLoadStatus.error;
      message = '평점을 불러오지 못했습니다. 잠시 후 다시 시도해 주세요.';
    }

    if (!_disposed && version == _requestVersion) _notify();
  }

  Future<void> updateRating({
    required int ratingId,
    required int score,
    String? comment,
  }) async {
    if (_isWriting) throw StateError('이미 처리 중입니다.');
    final sessionVersion = _auth.sessionVersion;
    _isWriting = true;
    _notify();

    try {
      final updated = await _service.updateRating(
        ratingId: ratingId,
        score: score,
        comment: comment,
      );
      if (_disposed || sessionVersion != _auth.sessionVersion) return;
      _isWriting = false;
      _auth.replaceSessionRating(updated);
    } on DioException catch (error) {
      if (_disposed || sessionVersion != _auth.sessionVersion) return;

      if (isSessionExpiredError(error)) {
        _isWriting = false;
        await _auth.expireSession();
        throw const SessionExpiredException();
      }

      // RATING403_1 등: 안내만 하고 로그인 상태는 유지합니다.
      final errorMessage = writeRatingErrorMessage(error);
      await _refreshIfMissing(error, ratingId);
      message = errorMessage;
      throw StateError(errorMessage);
    } finally {
      if (!_disposed && _isWriting) {
        _isWriting = false;
        _notify();
      }
    }
  }

  Future<void> deleteRating(int ratingId) async {
    if (_isWriting) return;
    final sessionVersion = _auth.sessionVersion;
    _isWriting = true;
    _notify();

    try {
      await _service.deleteRating(ratingId);
      if (_disposed || sessionVersion != _auth.sessionVersion) return;
      _isWriting = false;
      _auth.removeSessionRating(ratingId);
    } on DioException catch (error) {
      if (_disposed || sessionVersion != _auth.sessionVersion) return;

      if (isSessionExpiredError(error)) {
        _isWriting = false;
        await _auth.expireSession();
        return;
      }

      final errorMessage = writeRatingErrorMessage(error);
      await _refreshIfMissing(error, ratingId);
      message = errorMessage;
      rethrow;
    } finally {
      if (!_disposed && _isWriting) {
        _isWriting = false;
        _notify();
      }
    }
  }

  // 서버에 없는 평점/회원이면 세션 목록을 갱신합니다.
  Future<void> _refreshIfMissing(DioException error, int ratingId) async {
    _isWriting = false;                 // 리스너의 load()가 막히지 않게 함
    if (apiErrorCode(error) == 'RATING404_1') {
      _auth.removeSessionRating(ratingId);  // 리스너가 load()를 호출
    } else if (shouldRefreshAfterRatingError(error)) {
      await load();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _disposed = true;
    _requestVersion++;
    super.dispose();
  }
}