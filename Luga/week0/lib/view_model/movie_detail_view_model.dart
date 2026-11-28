import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/rating_api_service.dart';
import 'submit_status.dart';
import '../core/network/api_error.dart';
import 'auth_view_model.dart';

class MovieDetailViewModel extends ChangeNotifier {
    MovieDetailViewModel(this._ratingService, this._auth, this.movie);

    final RatingApiService _ratingService;
    final AuthViewModel _auth;
    final TmdbMovieDto movie;

    SubmitStatus submitStatus = SubmitStatus.idle;
    String? submitMessage;
    bool _disposed = false;

    /// 성공하면 정상 반환, 실패하면 예외를 던집니다 (RatingDialog가 catch).
    Future<void> createRating({required int score, String? comment}) async {
        if (submitStatus == SubmitStatus.submitting) return;

        final sessionVersion = _auth.sessionVersion; // 요청 시작 시점의 세션
        submitStatus = SubmitStatus.submitting;
        submitMessage = null;
        _notify();

        try {
            final created = await _ratingService.createRating(
                CreateRatingRequest(movieId: movie.id, score: score, comment: comment),
            );
            if (_disposed || sessionVersion != _auth.sessionVersion) return; // 늦은 응답 무시
            _auth.addSessionRating(created);
            submitStatus = SubmitStatus.success;
        } on DioException catch (error) {
            if (_disposed || sessionVersion != _auth.sessionVersion) return;

            final code = apiErrorCode(error);
            if (code == 'AUTH401_2' || code == 'AUTH401_3' || code == 'AUTH401_4') {
                await _auth.expireSession(); // Router가 /login으로 이동
                return;
            }

            // 400, 403, 409 등: 안내만 하고 로그인 상태는 유지
            submitStatus = SubmitStatus.error;
            submitMessage = writeRatingErrorMessage(error);
            _notify();
            throw StateError(submitMessage!);
        }
        _notify();
    }

    void clearSubmitState() {
        submitStatus = SubmitStatus.idle;
        submitMessage = null;
    }

    void _notify() {
        if(!_disposed) notifyListeners();
    }

    @override
    void dispose() {
        _disposed = true;
        super.dispose();
    }
}