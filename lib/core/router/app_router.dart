import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../pages/login_page.dart';
import '../../pages/home_page.dart';
import '../../pages/favourites_page.dart';

final router = GoRouter(
  initialLocation: "/home",
  routes: [
    GoRoute(
      path: "/login",
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: "/home",
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: "/fav",
      builder: (context, state) => const FavouritesPage(),
    ),
  ],
  redirect: (context, state) async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('current_user');
    final isLoggedIn = currentUser != null && currentUser.isNotEmpty;
    final isLoggingIn = state.matchedLocation == '/login';

    if (!isLoggedIn) {
      return isLoggingIn ? null : '/login';
    }

    if (isLoggingIn) {
      return '/home';
    }

    return null;
  },
);
