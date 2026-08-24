import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/viewer_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/ai_chat_screen.dart';
import 'theme/app_theme.dart';
import 'services/recent_files_service.dart';
import 'models/recent_file.dart';
import 'package:path/path.dart' as path;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PureReadApp());
}

class PureReadApp extends StatefulWidget {
  const PureReadApp({super.key});

  @override
  State<PureReadApp> createState() => _PureReadAppState();
}

class _PureReadAppState extends State<PureReadApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription? _intentDataStreamSubscription;
  String? _sharedFilePath;
  String? _sharedFileName;
  bool _isFirstLaunch = false;

  @override
  void initState() {
    super.initState();
    _initSharingIntent();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final hasLaunched = prefs.getBool('has_launched') ?? false;
    
    if (!hasLaunched) {
      await prefs.setBool('has_launched', true);
      setState(() => _isFirstLaunch = true);
    }
  }

  void _initSharingIntent() {
    // For sharing files opened when app is already running
    _intentDataStreamSubscription =
        ReceiveSharingIntent.instance.getMediaStream().listen(
      (List<SharedMediaFile> value) {
        if (value.isNotEmpty) {
          _handleSharedFile(value.first.path, value.first.type);
        }
      },
      onError: (err) {
        debugPrint("getIntentDataStream error: $err");
      },
    );

    // For sharing files opened when app is closed
    ReceiveSharingIntent.instance.getInitialMedia().then(
      (List<SharedMediaFile> value) {
        if (value.isNotEmpty) {
          _handleSharedFile(value.first.path, value.first.type);
        }
      },
    );
  }

  Future<void> _handleSharedFile(String? filePath, SharedMediaType? type) async {
    if (filePath == null) return;
    
    // Check if it's a PDF
    final isPdf = filePath.toLowerCase().endsWith('.pdf') ||
        (type == SharedMediaType.file);
    
    if (!isPdf) return;

    // Wait a bit for the navigator to be ready if needed
    await Future.delayed(const Duration(milliseconds: 500));

    final file = File(filePath);
    if (!await file.exists()) return;

    final stat = await file.stat();
    final fileName = path.basename(filePath);

    // Add to recent files
    final recentFile = RecentFile(
      fileName: fileName,
      filePath: filePath,
      fileSize: stat.size,
      lastOpenedAt: DateTime.now(),
    );
    await RecentFilesService.addRecentFile(recentFile);

    setState(() {
      _sharedFilePath = filePath;
      _sharedFileName = fileName;
    });

    // Navigate to viewer
    _navigatorKey.currentState?.pushNamed(
      '/viewer',
      arguments: {
        'filePath': filePath,
        'fileName': fileName,
      },
    );
  }

  @override
  void dispose() {
    _intentDataStreamSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Dark icons for light mode
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'PureRead',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: _getInitialRoute(),
      onGenerateRoute: (settings) {
        if (settings.name == '/viewer') {
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
            builder: (context) => ViewerScreen(
              filePath: args?['filePath'] ?? _sharedFilePath ?? '',
              fileName: args?['fileName'] ?? _sharedFileName ?? 'Document',
              initialPage: args?['initialPage'],
            ),
          );
        }
        return null;
      },
      routes: {
        '/': (context) => const HomeScreen(),
        '/home': (context) => const HomeScreen(),
        '/bookmarks': (context) => const BookmarksScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/ai_chat': (context) => const AiChatScreen(),
      },
    );
  }

  String _getInitialRoute() {
    if (_sharedFilePath != null) {
      return '/viewer';
    }
    if (_isFirstLaunch) {
      return '/onboarding';
    }
    return '/';
  }
}
