import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/tmdb_movie_service.dart';
import '../view_models/movie_view_models.dart';
import '../widgets/tmdb_poster_image.dart';
import 'my_page_screen.dart';
import 'movie_search_screen.dart';
import 'movie_detail_screen.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});
  @override State<MovieListScreen> createState() => _MovieListScreenState();
}
class _MovieListScreenState extends State<MovieListScreen> {
  int tab = 1;
  @override Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create:(c)=>MovieHomeViewModel(c.read<TmdbMovieService>())..load()),
      ChangeNotifierProvider(create:(c)=>MovieListViewModel(c.read<TmdbMovieService>())..loadInitial()),
    ],
    child: Scaffold(
      backgroundColor:const Color(0xFFFAF9F6),
      appBar:AppBar(title:Text(['홈','영화','마이'][tab]),backgroundColor:const Color(0xFFFAF9F6)),
      body:IndexedStack(index:tab,children:const [_HomeTab(),_MovieTab(),MyPageScreen()]),
      bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [
        NavigationDestination(icon:Icon(Icons.home_outlined),label:'홈'),
        NavigationDestination(icon:Icon(Icons.movie_outlined),label:'영화'),
        NavigationDestination(icon:Icon(Icons.person_outline),label:'마이'),
      ]),
    ),
  );
}
class _HomeTab extends StatelessWidget {
  const _HomeTab();
  @override Widget build(BuildContext context) => Consumer<MovieHomeViewModel>(builder:(c,vm,_)=>
    _StatusBody(status:vm.status,onRetry:vm.load,success:ListView(children:[
      const Padding(padding:EdgeInsets.all(16),child:Text('인기 영화 TOP 5',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold))),
      SizedBox(height:270,child:ListView.separated(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:16),itemCount:vm.movies.length,separatorBuilder:(_,_)=>const SizedBox(width:12),itemBuilder:(c,i)=>SizedBox(width:145,child:_MovieTile(movie:vm.movies[i])))),
    ])));
}
class _MovieTab extends StatelessWidget {
  const _MovieTab();
  @override Widget build(BuildContext context) => Consumer<MovieListViewModel>(builder:(c,vm,_)=>Column(children:[
    Row(children:[Expanded(child:SizedBox(height:52,child:ListView(scrollDirection:Axis.horizontal,children:[_genreChip(vm,null,'전체'),for(final g in vm.genres)_genreChip(vm,g.id,g.name)]))),TextButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const MovieSearchScreen())),child:const Text('검색'))]),
    Expanded(child:_StatusBody(status:vm.status,onRetry:()=>vm.selectGenre(vm.selectedGenreId),success:NotificationListener<ScrollNotification>(onNotification:(n){if(n is ScrollUpdateNotification && n.metrics.extentAfter<200 && !vm.moreError)vm.more();return false;},child:ListView.builder(padding:const EdgeInsets.all(16),itemCount:vm.movies.length+1,itemBuilder:(c,i){if(i==vm.movies.length)return Padding(padding:const EdgeInsets.all(12),child:vm.moreLoading?const Center(child:CircularProgressIndicator()):vm.page>=vm.totalPages?const Center(child:Text('모든 영화를 확인했습니다.')):FilledButton(onPressed:vm.more,child:Text(vm.moreError?'다음 페이지 다시 시도':'더 보기')));final m=vm.movies[i];return Card(child:ListTile(leading:SizedBox(width:45,child:TmdbPosterImage(path:m.posterPath)),title:Text(m.title),subtitle:Text('★ ${m.voteAverage}'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>MovieDetailScreen(movie:m)))));})))),
  ]));
  Widget _genreChip(MovieListViewModel vm,int? id,String label)=>Padding(
    padding:const EdgeInsets.symmetric(horizontal:4,vertical:5),child:ChoiceChip(
      label:Text(label),selected:vm.selectedGenreId==id,
      onSelected:vm.status==LoadStatus.loading?null:(_)=>vm.selectGenre(id),
    ),
  );
}
class _StatusBody extends StatelessWidget {
  const _StatusBody({required this.status,required this.onRetry,required this.success});
  final LoadStatus status;
  final VoidCallback onRetry;
  final Widget success;
  @override Widget build(BuildContext context) => switch(status) {
    LoadStatus.loading => const Center(child:CircularProgressIndicator()),
    LoadStatus.empty => const Center(child:Text('영화가 없어요.')),
    LoadStatus.error => Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('영화를 불러오지 못했어요.'),const SizedBox(height:12),ElevatedButton(onPressed:onRetry,child:const Text('다시 시도'))])),
    LoadStatus.success => success,
  };
}


class _MovieTile extends StatelessWidget {
  const _MovieTile({required this.movie});

  final TmdbMovieDto movie;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MovieDetailScreen(movie: movie),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: double.infinity,
                  child: TmdbPosterImage(
                    path: movie.posterPath,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '★ ${movie.voteAverage.toStringAsFixed(1)}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      );
}
