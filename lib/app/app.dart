import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class SparkleLiteApp extends StatelessWidget {
  const SparkleLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sparkle Lite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
