import 'package:flutter/material.dart';
import 'app/app.dart';
import 'data/recent_pdfs_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = RecentPdfsStore();
  runApp(AppBootstrap(store: store));
}
