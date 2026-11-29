import 'package:dio/dio.dart';
import '../models/rating_dto.dart';
import 'auth_api_service.dart';
class FavoriteApiService {
  FavoriteApiService(this.dio);
  final Dio dio;
  Future<List<int>> list() async {
    final r = await dio.get('/v8/favorites');
    return ((r.data as Map)['result'] as List).map((e) => (e['movieId'] as num).toInt()).toList();
  }
  Future<bool> status(int id) async => responseResult((await dio.get('/v8/favorites/$id')).data)['isFavorite'] == true;
  Future<void> add(int id) async { await dio.post('/v8/favorites',data:{'movieId':id}); }
  Future<void> remove(int id) async { await dio.delete('/v8/favorites/$id'); }
  Future<RatingDto> record(int id,int score,String? comment,bool favorite) async {
    final r = await dio.post('/v8/movie-records',data:{'movieId':id,'score':score,'comment':comment,'addToFavorites':favorite});
    return RatingDto.fromJson(Map<String,dynamic>.from(responseResult(r.data)['rating'] as Map));
  }
}
