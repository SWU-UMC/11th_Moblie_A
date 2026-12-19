import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../data/services/tmdb_movie_service.dart';
import '../view_model/movie_home_view_model.dart';
import '../screen/login_screen.dart';
import '../screen/edit_profile_screen.dart';
import '../view_model/auth_view_model.dart';
import '../view_model/edit_profile_view_model.dart';
import '../data/services/member_api_service.dart';
import '../widget/movie_log_button.dart';
import '../screen/sign_up_screen.dart';
import '../screen/home_screen.dart';
import '../screen/movie_list_screen.dart';
import '../screen/profile_screen.dart';
import '../screen/main_screen.dart';
import '../screen/my_ratings_screen.dart';
import '../data/services/rating_api_service.dart';
import '../view_model/my_ratings_view_model.dart';
import '../screen/splash_screen.dart';
import '../view_model/sign_up_view_model.dart';
import '../data/services/sign_up_service.dart';
import '../view_model/paged_movies_view_model.dart';
import '../screen/movie_search_screen.dart';
import '../core/session/session_guard.dart';
import '../view_model/favorite_detail_view_model.dart';
import '../view_model/favorites_view_model.dart';
import '../data/services/favorite_api_service.dart';
import '../screen/favorites_screen.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../screen/movie_detail_loader.dart';

String? authRedirect(AuthStatus status, String location) {
  const publicPaths = {'/login', '/register', '/signup'};
  final atStart = location == '/start';
  final atPublic = publicPaths.contains(location);

  return switch (status) {
    AuthStatus.initializing ||
    AuthStatus.retryRequired => atStart ? null : '/start',
    AuthStatus.signedOut ||
    AuthStatus.authenticating => atPublic ? null : '/login',
    AuthStatus.signedIn => (atStart || atPublic) ? '/home' : null,
  };
}

class AppInfoService {
  Future<String> getAppVersionLabel() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  }
}

class AppRouter {
  AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthViewModel authViewModel) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/start',
      refreshListenable: authViewModel,
      redirect: (context, state) {
        return authRedirect(authViewModel.status, state.uri.path);
      },
      routes: [
        GoRoute(
          path: '/start',
          builder: (context, state) {
            final auth = context.watch<AuthViewModel>();
            return SplashScreen(
              message: auth.message,
              onRetry: auth.status == AuthStatus.retryRequired ? auth.restoreSession : null,
            );
          },
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => ChangeNotifierProvider<SignUpViewModel>(
            create: (context) => SignUpViewModel(context.read<SignUpService>()),
            child: const SignUpScreen(),
          ),
        ),
        ShellRoute(
          builder: (context, state, child) {
            return MainScreen(
              currentIndex: _indexFromLocation(state.uri.path),
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => PopScope(
                canPop: false,
                child: ChangeNotifierProvider<MovieHomeViewModel>(
                  create: (context) => MovieHomeViewModel(
                    context.read<TmdbMovieService>(),
                  )..loadPopular(),
                  child: const HomeScreen(),
                ),
              ),
            ),
            GoRoute(
              path: '/movies',
              builder: (context, state) => ChangeNotifierProvider<PagedMoviesViewModel>(
                create: (context) => PagedMoviesViewModel(
                  tmdbApi: context.read<TmdbMovieService>(),
                )..loadInitialWithGenres(),
                child: const MovieListScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'search',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => ChangeNotifierProvider(
                    create: (_) => PagedMoviesViewModel(
                      tmdbApi: context.read<TmdbMovieService>(),
                    ),
                    child: MovieSearchScreen(
                      onOpenMovie: (movie) async {
                        await context.push('/movies/${movie.id}', extra: movie);
                      },
                    ),
                  ),
                ),
                GoRoute(
                  path: ':movieId',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) {
                    final movieId = int.parse(state.pathParameters['movieId']!);
                    final member = context.watch<AuthViewModel>().member;
                    final guard = context.read<SessionGuard>();
                    final extra = state.extra;

                    // 내 정보가 준비되고, 현재 세션과 일치할 때까지 로딩
                    if (member == null || guard.accountId != member.email) {
                      return const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      );
                    }

                    return ChangeNotifierProvider(
                      key: ValueKey('${member.email}:${guard.generation}'),
                      create: (_) => FavoriteDetailViewModel(
                        movieId: movieId,
                        favoriteApi: context.read<FavoriteApiService>(),
                        sessionGuard: guard,
                        accountId: member.email,
                      ),
                      child: MovieDetailLoader(
                        key: ValueKey(movieId),
                        movieId: movieId,
                        initialMovie: extra is TmdbMovieDto && extra.id == movieId ? extra : null,
                      ),
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              path: '/my',
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'ratings',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => ChangeNotifierProvider<MyRatingsViewModel>(
                    create: (context) => MyRatingsViewModel(
                      context.read<RatingApiService>(),
                      context.read<TmdbMovieService>(),
                      context.read<AuthViewModel>(),
                    )..load(),
                    child: const MyRatingsScreen(),
                  ),
                ),
                GoRoute(
                  path: 'edit',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) {
                    final auth = context.watch<AuthViewModel>();
                    if(auth.member == null) {
                      return Scaffold(
                        appBar: AppBar(centerTitle: true, title: const Text('프로필 수정')),
                        body: Center(
                          child: auth.memberStatus == MemberLoadStatus.error
                            ? MovieLogButton(label: '다시 시도', onPressed: () => auth.loadMember(force: true))
                            : const CircularProgressIndicator(),
                        ),
                      );
                    }
                    return ChangeNotifierProvider<EditProfileViewModel>(
                      create: (context) => EditProfileViewModel(context.read<MemberApiService>(), auth),
                      child: const EditProfileScreen(),
                    );
                  },
                ),
                GoRoute(
                  path: 'favorites',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) {
                    final auth = context.watch<AuthViewModel>();
                    final member = auth.member;
                    final guard = context.read<SessionGuard>();
                    if (member == null) {
                      return Scaffold(
                        appBar: AppBar(title: const Text('내 즐겨찾기'), centerTitle: true),
                        body: Center(child: auth.memberStatus == MemberLoadStatus.error
                          ? FilledButton(onPressed: auth.loadMember, child: const Text('내 정보 다시 조회'))
                          : const CircularProgressIndicator()),
                      );
                    }
                    if (guard.accountId != member.email) {
                      return const Scaffold(body: Center(child: CircularProgressIndicator()));
                    }
                    return ChangeNotifierProvider(
                      key: ValueKey('${member.email}:${guard.generation}'),
                      create: (_) => FavoritesViewModel(
                        favoriteApi: context.read<FavoriteApiService>(),
                        tmdbApi: context.read<TmdbMovieService>(),
                        sessionGuard: guard, accountId: member.email,
                      ),
                      child: FavoritesScreen(
                        onOpenMovie: (movie) async {
                          await context.push('/movies/${movie.id}', extra: movie);
                        },
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: 'about',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => ChangeNotifierProvider(
                    create: (_) => AboutViewModel(AppInfoService())..load(),
                    child: const AboutScreen(),
                  ),
                )
              ],
            ),
          ],
        ),
      ],
    );
  }

  static int _indexFromLocation(String path) {
    if (path.startsWith('/movies')) return 1;
    if (path.startsWith('/my')) return 2;
    return 0;
  }
}