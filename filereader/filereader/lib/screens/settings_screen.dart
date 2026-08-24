import 'package:flutter/material.dart';

import '../app/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: appState.themeMode == ThemeMode.dark,
                  onChanged: (_) => appState.toggleTheme(),
                  title: const Text('Dark mode'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_rounded),
                  title: const Text('Clear recent list'),
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Clear recents?'),
                          content: const Text('This will remove all items from the app list.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Clear'),
                            ),
                          ],
                        );
                      },
                    );
                    if (confirmed == true) {
                      await appState.store.clearAll();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Cleared.')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About'),
                  subtitle: const Text('PDF Reader'),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'PDF Reader',
                      applicationVersion: '1.0.0',
                      children: const [
                        Text('A clean and fast PDF viewer built with Flutter.'),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

