import 'package:flutter/material.dart';

import 'router.dart';
import 'theme.dart';

class SkyTravelApp extends StatelessWidget {
  const SkyTravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SkyTravel App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}
