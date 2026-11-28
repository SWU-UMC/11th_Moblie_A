import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/services/tmdb_movie_service.dart';
import '../view_model/movie_home_view_model.dart';
import '../view_model/movie_list_model.dart';
import '../screen/login_screen.dart';
import '../screen/edit_profile.dart';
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
import '../view_model/sign_up_view_model.dart';
import '../screen/movie_detail_loader.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/sign_up_service.dart';
import '../view_model/learning_member_session.dart';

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

class AppRouter {
  AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthViewModel authViewModel) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/start',
      refreshListenable: session,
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
          builder: (context, state) => const SignUpScreen(),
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
              builder: (context, state) =>
                  ChangeNotifierProvider<MovieListViewModel>(
                create: (context) => MovieListViewModel(
                  context.read<TmdbMovieService>(),
                )..loadInitial(),
                child: const MovieListScreen(),
              ),
              routes: [
                GoRoute(
                  path: ':movieId',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) {
                    final id = int.tryParse(state.pathParameters['movieId'] ?? '');
                    if (id == null || id < 1) {
                      return const Scaffold(
                        body: Center(child: Text('영화 ID가 올바르지 않습니다.')),
                      );
                    }
                    final extra = state.extra;
                    return MovieDetailLoader(
                      key: ValueKey(id),
                      movieId: id,
                      initialMovie: extra is TmdbMovieDto && extra.id == id ? extra : null,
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
                  builder: (context, state) {
                    final id = context.read<LearningMemberSession>().memberId;
                    if(id == null) {
                      return Scaffold(
                        appBar: AppBar(centerTitle: true, title: const Text('내가 등록한 평점')),
                        body: const Center(child: Text('학습용 회원가입이 필요합니다.')),
                      );
                    }
                    return ChangeNotifierProvider<MyRatingsViewModel>(
                      create: (context) => MyRatingsViewModel(
                        context.read<RatingApiService>(),
                        context.read<TmdbMovieService>(),
                        id,
                      )..load(),
                      child: const MyRatingsScreen(),
                    );
                  },
                ),
                GoRoute(
                  path: 'profile/edit',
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