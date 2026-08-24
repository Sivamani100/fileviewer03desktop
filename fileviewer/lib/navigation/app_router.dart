import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/home/home_screen.dart';
import '../screens/file_manager/file_manager_screen.dart';
import '../screens/file_manager/folder_browser_screen.dart';
import '../screens/pdf_viewer/pdf_viewer_screen.dart';
import '../screens/recents/recents_screen.dart';
import '../screens/bookmarks/bookmarks_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../widgets/permission_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

class MainShell extends StatelessWidget {
  final StatefulNavigationShell shell;

  const MainShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Files',
          ),
          NavigationDestination(
            icon: Icon(Icons.access_time_outlined),
            selectedIcon: Icon(Icons.access_time_filled),
            label: 'Recents',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Bookmarks',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/files',
  debugLogDiagnostics: false,
  routes: [
    // Permission screen (outside of shell)
    GoRoute(
      path: '/permission',
      builder: (context, state) => const PermissionScreen(),
    ),

    // Main app shell with bottom navigation
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(shell: navigationShell);
      },
      branches: [
        // Files branch
        StatefulShellBranch(
          navigatorKey: _shellNavigatorKey,
          routes: [
            GoRoute(
              path: '/files',
              builder: (context, state) => const FileManagerScreen(),
              routes: [
                GoRoute(
                  path: 'folder',
                  builder: (context, state) {
                    final path = state.uri.queryParameters['path'] ?? '/storage/emulated/0';
                    final filterType = state.uri.queryParameters['filter'];
                    return FolderBrowserScreen(
                      path: path,
                      filterType: filterType,
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // Recents branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/recents',
              builder: (context, state) => const RecentsScreen(),
            ),
          ],
        ),

        // Bookmarks branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/bookmarks',
              builder: (context, state) => const BookmarksScreen(),
            ),
          ],
        ),

        // Settings branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),

    // PDF Viewer (fullscreen, outside shell)
    GoRoute(
      path: '/pdf',
      builder: (context, state) {
        final path = state.uri.queryParameters['path'] ?? '';
        final name = state.uri.queryParameters['name'] ?? 'PDF Document';
        final startPage = int.tryParse(state.uri.queryParameters['page'] ?? '1') ?? 1;
        
        return PDFViewerScreen(
          filePath: path,
          fileName: name,
          startPage: startPage,
        );
      },
    ),
  ],
);

// Navigation helpers
extension GoRouterExtension on BuildContext {
  void goToFolder(String path, {String? filterType}) {
    final queryParams = <String, String>{'path': path};
    if (filterType != null) {
      queryParams['filter'] = filterType;
    }
    pushNamed('/files/folder', queryParameters: queryParams);
  }

  void goToPdf(String path, String name, {int startPage = 1}) {
    pushNamed('/pdf', queryParameters: {
      'path': path,
      'name': name,
      'page': startPage.toString(),
    });
  }

  void goToPermission() {
    pushReplacement('/permission');
  }
}
