import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/tmdb_movie_service.dart';
import '../widgets/tmdb_poster_image.dart';
import 'movie_detail_screen.dart';
class MovieSearchScreen extends StatefulWidget {
  const MovieSearchScreen({super.key});
  @override State<MovieSearchScreen> createState()=>_SearchState();
}
class _SearchState extends State<MovieSearchScreen>{
  final controller=TextEditingController(); Timer? timer; int generation=0,page=0,total=1; String query=''; bool loading=false,error=false; List<TmdbMovieDto> movies=[];
  void change(String value){timer?.cancel();generation++;setState((){query=value.trim();movies=[];page=0;total=1;loading=false;error=false;});if(query.isNotEmpty)timer=Timer(const Duration(milliseconds:500),()=>search());}
  void submit(){timer?.cancel();change(controller.text);timer?.cancel();search();}
  Future<void> search() async {if(query.isEmpty||loading||page>=total)return;final g=generation;setState((){loading=true;error=false;});try{final r=await context.read<TmdbMovieService>().search(query,page+1);if(!mounted||g!=generation)return;setState((){movies={for(final m in [...movies,...r.results])m.id:m}.values.toList();page++;total=r.totalPages;loading=false;});}catch(_){if(mounted&&g==generation)setState((){loading=false;error=true;});}}
  @override void dispose(){timer?.cancel();generation++;controller.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('영화 검색')),body:Column(children:[Padding(padding:const EdgeInsets.all(16),child:TextField(controller:controller,onChanged:change,onSubmitted:(_)=>submit(),decoration:InputDecoration(hintText:'검색어 입력',border:const OutlineInputBorder(),suffixIcon:IconButton(onPressed:submit,icon:const Icon(Icons.search))))),Expanded(child:query.isEmpty?const Center(child:Text('영화 제목을 입력하세요.')):movies.isEmpty?Center(child:loading?const CircularProgressIndicator():error?Column(mainAxisSize:MainAxisSize.min,children:[const Text('검색 결과를 불러오지 못했습니다.'),FilledButton(onPressed:search,child:const Text('다시 시도'))]):const Text('검색 결과가 없습니다.')):ListView.builder(itemCount:movies.length+1,itemBuilder:(c,i){if(i==movies.length)return loading?const Center(child:CircularProgressIndicator()):page>=total?const Center(child:Text('모든 영화를 확인했습니다.')):FilledButton(onPressed:search,child:Text(error?'다시 시도':'검색 결과 더 보기'));final m=movies[i];return Card(child:ListTile(leading:SizedBox(width:45,child:TmdbPosterImage(path:m.posterPath)),title:Text(m.title),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>MovieDetailScreen(movie:m)))));}))]));
}
