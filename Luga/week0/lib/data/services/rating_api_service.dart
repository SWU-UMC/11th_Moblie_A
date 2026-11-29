import 'package:dio/dio.dart';
import '../models/common_response.dart';
import '../models/rating_dto.dart';
import '../../core/network/api_error.dart';


// v7 성공 응답은 {status, ..., result} 형태라고 보고 result만 꺼냅니다.
// 목록 조회가 result 없이 배열로 오는 경우도 같이 받습니다.
Object? _unwrapResult(Object? data) {
  if (data is! Map<String, dynamic>) throw StateError('응답 형식이 올바르지 않습니다.');
  return data['result'];
}

RatingDto parseRatingResult(Object? data) {
  if (data is! Map<String, dynamic>) throw StateError('평점 응답 형식이 올바르지 않습니다.');
  final common = CommonResponse<RatingDto>.fromJson(
    data, (value) => RatingDto.fromJson(value as Map<String, dynamic>),
  );
  final rating = common.result;
  if (rating == null) throw StateError('평점 result가 없습니다.');
  return rating;
}
List<RatingDto> parseRatingList(Object? data) {
  if (data is! List) throw StateError('평점 목록 응답은 배열이어야 합니다.');
  return data.map((value) => RatingDto.fromJson(value as Map<String, dynamic>)).toList();
}

class RatingApiService {
  RatingApiService(this._publicDio, this._authDio);
  final Dio _publicDio;
  final Dio _authDio;

  Future<List<RatingDto>> fetchMyRatings(int memberId) async {
    final response = await _publicDio.get('/v7/members/$memberId/ratings');
    return parseRatingList(response.data);
  }
  Future<RatingDto> createRating(CreateRatingRequest request) async {
    final response = await _authDio.post('/v7/ratings', data: request.toJson());
    return parseRatingResult(response.data);
  }
  Future<RatingDto> updateRating({required int ratingId, required int score, String? comment}) async {
    final response = await _authDio.patch('/v7/ratings/$ratingId', data: {'score': score, 'comment': comment});
    return parseRatingResult(response.data);
  }
  Future<void> deleteRating(int ratingId) async {
    final response = await _authDio.delete('/v7/ratings/$ratingId');
    if (response.statusCode != 200) throw StateError('예상하지 못한 삭제 응답');
  }
}

const _sessionExpiredCodes = {'AUTH401_2', 'AUTH401_3', 'AUTH401_4'};

/// 토큰이 없거나 무효이거나 만료된 경우. 세션을 정리해야 합니다.
/// AUTH401_1(로그인 입력 오류)은 포함하지 않습니다.
bool isSessionExpiredError(DioException error) =>
    _sessionExpiredCodes.contains(apiErrorCode(error));

/// 존재하지 않는 평점·회원이라 목록을 새로고침해야 하는 경우.
bool shouldRefreshAfterRatingError(DioException error) {
  final code = apiErrorCode(error);
  return code == 'RATING404_1' || code == 'MEMBER404_1';
}

/// 같은 영화에 이미 평점을 남긴 경우. 기존 기록을 확인하게 합니다.
bool isDuplicateRatingError(DioException error) =>
    apiErrorCode(error) == 'RATING409_1';

/// 입력값 검증 실패(별점 범위 등). 서버 message를 입력 필드 아래에 보여줍니다.
bool isValidationError(DioException error) =>
    apiErrorCode(error) == 'COMMON400';

String writeRatingErrorMessage(DioException error) {
  if(error.response == null) return '네트워크 연결을 확인해 주세요.';

  return switch(code) {
    if(error.response == null) return '네트워크 연결을 확인해 주세요.';

    'RATING403_1' => '내가 작성한 평점만 수정하거나 삭제할 수 있어요.',
    'RATING404_1' => '존재하지 않는 평점이에요.',
    'MEMBER404_1' => '존재하지 않는 회원이에요.',
    'RATING409_1' => '이미 이 영화에 평점을 남겼어요. 기존 기록을 확인해 주세요.',
    'COMMON400' => apiErrorMessage(error) ?? '입력값을 확인해 주세요.',
    'COMMON403' => '권한이 없어 처리할 수 없습니다.',
    'COMMON404' => '대상을 찾을 수 없습니다.',
    _ => writeErrorMessage(error),
  };
}

String writeMyRatingsErrorMessage(DioException error) {
  if(error.response == null) return '네트워크 연결을 확인해 주세요.';

  return switch (apiErrorCode(error)) {
    'MEMBER404_1' => '존재하지 않는 회원이에요.',
    'COMMON400' => apiErrorMessage(error) ?? '요청 형식을 확인해 주세요.',
    _ => '평점을 불러오지 못했어요. 잠시 후 다시 시도해 주세요.',
  };
}

bool shouldRefreshAfterRatingError(DioException error) {
  final data = error.response?.data;
  final code = data is Map<String, dynamic> ? data['code'] as String? : null;
  return code == 'COMMON403' || code == 'COMMON404';
}

class CreateRatingRequest {
  const CreateRatingRequest({
    required this.movieId,
    required this.score,
    this.comment,
  });

  final int movieId;
  final int score;
  final String? comment;

  Map<String, dynamic> toJson() => {
    'movieId': movieId,
    'score': score,
    'comment': comment,
  };
}