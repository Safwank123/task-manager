import 'package:go_router/go_router.dart';
import '../main.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/task_edit_screen.dart';
import '../models/task_model.dart';

abstract class AppRoutes {
  static final router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: RouteNames.initial.name,
        builder: (context, state) => const AuthWrapper(),
      ),
      GoRoute(
        path: '/login',
        name: RouteNames.login.name,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: RouteNames.signup.name,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/home',
        name: RouteNames.home.name,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/task-edit',
        name: RouteNames.taskEdit.name,
        builder: (context, state) {
          final task = state.extra as TaskModel?;
          return TaskEditScreen(task: task);
        },
      ),
    ],
  );
}

enum RouteNames { initial, login, signup, home, taskEdit }
