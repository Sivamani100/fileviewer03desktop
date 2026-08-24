import 'package:flutter/material.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback toggleTheme;

  const SettingsScreen({
    Key? key,
    required this.isDarkMode,
    required this.toggleTheme,
  }) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _darkMode = widget.isDarkMode;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Display Settings
            _buildSectionHeader('Display'),
            SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Use dark theme for comfortable reading'),
              value: _darkMode,
              onChanged: (value) {
                setState(() => _darkMode = value);
                widget.toggleTheme();
              },
            ),
            const Divider(),

            // Viewing Options
            _buildSectionHeader('Viewing Options'),
            ListTile(
              title: const Text('Page View Mode'),
              subtitle: const Text('Single page'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Page view: Single page')),
                );
              },
            ),
            ListTile(
              title: const Text('Zoom Level'),
              subtitle: const Text('Fit to width'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Zoom: Fit to width')),
                );
              },
            ),
            const Divider(),

            // File Management
            _buildSectionHeader('File Management'),
            ListTile(
              title: const Text('Storage Location'),
              subtitle: const Text('Internal Storage'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Location: Internal Storage')),
                );
              },
            ),
            const Divider(),

            // About
            _buildSectionHeader('About'),
            const ListTile(
              title: Text('App Version'),
              subtitle: Text('1.0.0'),
            ),
            ListTile(
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Privacy Policy')),
                );
              },
            ),
            ListTile(
              title: const Text('Terms of Service'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Terms of Service')),
                );
              },
            ),
            ListTile(
              title: const Text('Send Feedback'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email: pdfreaderappfeedback@gmail.com')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: AppStyles.headingMedium.copyWith(
            color: AppConstants.primaryColor,
          ),
        ),
      ),
    );
  }
}
