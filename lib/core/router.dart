import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../provider/auth_provider.dart';
import '../screens/admin_home_screen.dart';
import '../screens/admin_parcel_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/parcel_detail_screen.dart';
import '../screens/parcel_form_screen.dart';
import '../screens/user_home_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const userHome = '/home';
  static const adminHome = '/admin';
  static const addParcel = '$userHome/add';

  static String userParcel(String id) => '$userHome/parcel/$id';
  static String editParcel(String id) => '$userHome/parcel/$id/edit';
  static String adminParcel(String id) => '$adminHome/parcel/$id';
}

String? redirectFor({
  required bool isRestoring,
  required AppUser? user,
  required String location,
}) {
  if (isRestoring) return location == Routes.splash ? null : Routes.splash;

  if (user == null) {
    const publicRoutes = [Routes.login, Routes.register];
    return publicRoutes.contains(location) ? null : Routes.login;
  }

  final home = user.isAdmin ? Routes.adminHome : Routes.userHome;
  final isAllowed = location == home || location.startsWith('$home/');
  return isAllowed ? null : home;
}

GoRouter createRouter(AuthProvider auth) => GoRouter(
  initialLocation: Routes.splash,
  refreshListenable: auth,
  redirect: (context, state) => redirectFor(
    isRestoring: auth.isRestoring,
    user: auth.user,
    location: state.uri.path,
  ),
  routes: [
    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: Routes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: Routes.register,
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: Routes.userHome,
      builder: (context, state) => const UserHomeScreen(),
      routes: [
        GoRoute(
          path: 'add',
          builder: (context, state) => const ParcelFormScreen(),
        ),
        GoRoute(
          path: 'parcel/:id',
          builder: (context, state) =>
              ParcelDetailScreen(parcelId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: 'parcel/:id/edit',
          builder: (context, state) =>
              ParcelFormScreen(parcelId: state.pathParameters['id']),
        ),
      ],
    ),
    GoRoute(
      path: Routes.adminHome,
      builder: (context, state) => const AdminHomeScreen(),
      routes: [
        GoRoute(
          path: 'parcel/:id',
          builder: (context, state) =>
              AdminParcelScreen(parcelId: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);
