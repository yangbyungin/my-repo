import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

import 'app_services.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/home_shell.dart';

class MaunyiApp extends StatefulWidget {
  const MaunyiApp({super.key, required this.services});

  final AppServices services;

  @override
  State<MaunyiApp> createState() => _MaunyiAppState();
}

class _MaunyiAppState extends State<MaunyiApp> {
  int _refreshTick = 0;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: widget.services,
      refreshTick: _refreshTick,
      onRefresh: () => setState(() => _refreshTick++),
      child: MaterialApp(
        title: '마운이',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        supportedLocales: const [Locale('ko'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: const HomeShell(),
      ),
    );
  }
}
