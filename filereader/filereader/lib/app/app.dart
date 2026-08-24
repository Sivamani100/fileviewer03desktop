import 'package:flutter/material.dart';

import '../data/recent_pdfs_store.dart';
import '../screens/main_shell.dart';
import 'app_state.dart';
import 'theme.dart';

class AppBootstrap extends StatefulWidget {
  final RecentPdfsStore store;

  const AppBootstrap({super.key, required this.store});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = widget.store.init();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(home: SplashScreen());
        }

        final themeMode = widget.store.getThemeMode();
        final appState = AppState(store: widget.store, themeMode: themeMode);

        return AppStateScope(
          notifier: appState,
          child: AnimatedBuilder(
            animation: appState,
            builder: (context, _) {
              return MaterialApp(
                title: 'PDF Reader',
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: appState.themeMode,
                debugShowCheckedModeBanner: false,
                home: const MainShell(),
              );
            },
          ),
        );
      },
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.picture_as_pdf_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'PDF Reader',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      ),
    );
  }
}

