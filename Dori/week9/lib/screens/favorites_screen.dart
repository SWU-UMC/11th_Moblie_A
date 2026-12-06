import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/services/favorite_api_service.dart';
import '../data/services/tmdb_movie_service.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../view_models/auth_view_model.dart';
import '../widgets/tmdb_poster_image.dart';
import 'movie_detail_screen.dart';
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override State<FavoritesScreen> createState()=>_FavoritesState();
}
class _FavoritesState extends State<FavoritesScreen> {
  List<int> ids=[]; final movies=<int,TmdbMovieDto>{}; bool loading=true,error=false; int generation=0;
  @override void initState(){super.initState(); load();}
  Future<void> load() async {
    final g=++generation; final auth=context.read<AuthViewModel>(); final email=auth.member?.email;
    final api=context.read<FavoriteApiService>(); final tmdb=context.read<TmdbMovieService>();
    setState((){loading=true;error=false;});
    try { final result=await api.list(); final enriched=<int,TmdbMovieDto>{};
      for(var i=0;i<result.length;i+=4){await Future.wait(result.skip(i).take(4).map((id) async {try{enriched[id]=await tmdb.fetchMovieDetail(id);}catch(_){} })); if(!mounted||g!=generation||auth.member?.email!=email)return;}
      if(mounted&&g==generation&&auth.member?.email==email)setState((){ids=result;movies..clear()..addAll(enriched);loading=false;});
    }catch(_){if(mounted&&g==generation)setState((){loading=false;error=true;});}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('내 즐겨찾기')),body:loading?const Center(child:CircularProgressIndicator()):error?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('즐겨찾기를 불러오지 못했습니다.'),FilledButton(onPressed:load,child:const Text('다시 시도'))])):ids.isEmpty?const Center(child:Text('아직 즐겨찾기한 영화가 없습니다.')):RefreshIndicator(onRefresh:load,child:ListView.builder(itemCount:ids.length,itemBuilder:(c,i){final id=ids[i];final m=movies[id];return Card(child:ListTile(leading:SizedBox(width:48,child:TmdbPosterImage(path:m?.posterPath)),title:Text(m?.title??'영화 #$id'),subtitle:Text(m==null?'정보 다시 불러오기':'즐겨찾기한 영화'),onTap:()async{if(m==null){await load();return;}await Navigator.push(context,MaterialPageRoute(builder:(_)=>MovieDetailScreen(movie:m)));if(mounted)await load();}));})));
}
