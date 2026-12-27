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

const publicPaths = {'/login', '/register'};

// Ролиор нь нүүр хуудсыг сонгоно
String homeFor(AppUser user) => user.isAdmin ? '/admin' : '/home';

// Хэрэглэгч зөвхөн /home, админ зөвхөн /admin замуудыг нээж чадна
bool canOpen(AppUser user, String path) {
  final home = homeFor(user);
  return path == home || path.startsWith('$home/');
}

// Аппын бүх замыг үүсгэнэ. Нэвтрээгүй бол /login, эрхгүй бол өөрийн нүүр рүү буцаана
GoRouter createRouter({
  String initialLocation = '/splash',
  required AuthProvider auth,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;
      if (auth.isRestoring) return path == '/splash' ? null : '/splash';
      final user = auth.user;
      if (user == null) return publicPaths.contains(path) ? null : '/login';
      return canOpen(user, path) ? null : homeFor(user);
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const UserHomeScreen(),
      ),
      GoRoute(
        path: '/home/add',
        builder: (context, state) => const ParcelFormScreen(),
      ),
      GoRoute(
        path: '/home/parcel/:id',
        builder: (context, state) =>
            ParcelDetailScreen(parcelId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/home/parcel/:id/edit',
        builder: (context, state) =>
            ParcelFormScreen(parcelId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: '/admin/parcel/:id',
        builder: (context, state) =>
            AdminParcelScreen(parcelId: state.pathParameters['id']!),
      ),
    ],
  );
}
