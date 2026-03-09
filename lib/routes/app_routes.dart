// import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home/home_screen.dart';

class AppRoutes {
  static const login = '/login';
  static const home = '/home';

  static final routes = {
    login: (_) => const LoginScreen(),
    home: (_) => const HomeScreen(),
  };
}
