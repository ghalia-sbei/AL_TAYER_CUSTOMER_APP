import 'package:al_tayer_customer_app/app/router/app_router.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Al Tayer Customer App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.gray100,
        fontFamily: 'DINNext',
      ),
      routerConfig: AppRouter.router,
    );
  }
}
