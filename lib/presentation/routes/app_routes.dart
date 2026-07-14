import 'package:flutter/material.dart';
import '../views/login_view.dart';
import '../views/main_navigation_view.dart';

class AppRoutes {
  static const String login = "/";
  static const String main = "/main";

  static Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginView(),
    main: (context) => const MainNavigationView(),
  };
}
