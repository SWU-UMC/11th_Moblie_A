import 'package:flutter/foundation.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/tmdb_movie_service.dart';
enum LoadStatus { loading, success, empty, error }
class MovieHomeViewModel extends ChangeNotifier {
  MovieHomeViewModel(this.service);
  final TmdbMovieService service;
  LoadStatus status = LoadStatus.loading;
  List<TmdbMovieDto> movies = [];
  Future<void> load() async {
    status = LoadStatus.loading; notifyListeners();
    try { movies = (await service.fetchPopular()).results.take(5).toList();
      status = movies.isEmpty ? LoadStatus.empty : LoadStatus.success;
    } catch (_) { status = LoadStatus.error; }
    notifyListeners();
  }
}
class MovieListViewModel extends ChangeNotifier {
  MovieListViewModel(this.service);
  final TmdbMovieService service;
  LoadStatus status = LoadStatus.loading;
  List<TmdbMovieDto> movies = [];
  List<TmdbGenreDto> genres = [];
  int? selectedGenreId;
  int _version = 0;
  bool _disposed = false;
  Future<void> loadInitial() async {
    try { genres = await service.fetchGenres();
    } catch (_) { status = LoadStatus.error; if (!_disposed) notifyListeners(); return; }
    await selectGenre(selectedGenreId);
  }
  int page=0,totalPages=1;
  bool moreLoading=false,moreError=false;
  Future<void> selectGenre(int? id) async {
    selectedGenreId=id; final v=++_version;
    page=0;totalPages=1;movies=[];moreLoading=false;moreError=false;status=LoadStatus.loading;notifyListeners();
    try {final r=await service.discoverMovies(page:1,genreId:id);if(_disposed||v!=_version)return;movies=r.results;page=1;totalPages=r.totalPages;status=movies.isEmpty?LoadStatus.empty:LoadStatus.success;}catch(_){if(_disposed||v!=_version)return;status=LoadStatus.error;}notifyListeners();
  }
  Future<void> more() async {
    if(moreLoading||page>=totalPages||status!=LoadStatus.success)return;
    final v=_version;moreLoading=true;moreError=false;notifyListeners();
    try{final r=await service.discoverMovies(page:page+1,genreId:selectedGenreId);if(_disposed||v!=_version)return;movies={for(final m in [...movies,...r.results])m.id:m}.values.toList();page++;totalPages=r.totalPages;}catch(_){if(_disposed||v!=_version)return;moreError=true;}if(!_disposed&&v==_version){moreLoading=false;notifyListeners();}
  }
  @override void dispose(){_disposed=true;_version++;super.dispose();}
}
