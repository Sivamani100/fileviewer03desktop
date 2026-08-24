import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/permission_handler_util.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(currentThemeModeProvider);
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // Appearance Section
          _buildSectionHeader(context, AppStrings.appearance),
          _buildCard(
            context,
            children: [
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text(AppStrings.theme),
                subtitle: Text(_getThemeLabel(themeMode)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SegmentedButton<AppThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: AppThemeMode.light,
                      label: Text(AppStrings.light),
                      icon: Icon(Icons.light_mode),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.dark,
                      label: Text(AppStrings.dark),
                      icon: Icon(Icons.dark_mode),
                    ),
                    ButtonSegment(
                      value: AppThemeMode.system,
                      label: Text(AppStrings.system),
                      icon: Icon(Icons.brightness_auto),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    ref.read(themeProvider.notifier).setThemeMode(selection.first);
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // PDF Settings Section
          _buildSectionHeader(context, AppStrings.pdfSettings),
          _buildCard(
            context,
            children: [
              ListTile(
                leading: const Icon(Icons.swipe_vertical),
                title: const Text(AppStrings.scrollDirection),
                subtitle: Text(settingsNotifier.getScrollDirectionLabel(settings.pdfScrollDirection)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SegmentedButton<ScrollDirection>(
                  segments: const [
                    ButtonSegment(
                      value: ScrollDirection.vertical,
                      label: Text(AppStrings.vertical),
                      icon: Icon(Icons.arrow_downward),
                    ),
                    ButtonSegment(
                      value: ScrollDirection.horizontal,
                      label: Text(AppStrings.horizontal),
                      icon: Icon(Icons.arrow_forward),
                    ),
                  ],
                  selected: {settings.pdfScrollDirection},
                  onSelectionChanged: (selection) {
                    settingsNotifier.setPdfScrollDirection(selection.first);
                  },
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.nights_stay),
                title: const Text('${AppStrings.nightMode} Default'),
                subtitle: const Text('Enable night mode when opening PDFs'),
                value: settings.pdfNightModeDefault,
                onChanged: (_) => settingsNotifier.togglePdfNightModeDefault(),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // File Manager Settings
          _buildSectionHeader(context, AppStrings.fileManagerSettings),
          _buildCard(
            context,
            children: [
              ListTile(
                leading: const Icon(Icons.view_list),
                title: const Text(AppStrings.defaultView),
                subtitle: Text(settingsNotifier.getViewLabel(settings.defaultView)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SegmentedButton<ViewMode>(
                  segments: const [
                    ButtonSegment(
                      value: ViewMode.list,
                      label: Text(AppStrings.list),
                      icon: Icon(Icons.view_list),
                    ),
                    ButtonSegment(
                      value: ViewMode.grid,
                      label: Text(AppStrings.grid),
                      icon: Icon(Icons.grid_view),
                    ),
                  ],
                  selected: {settings.defaultView},
                  onSelectionChanged: (selection) {
                    settingsNotifier.setDefaultView(selection.first);
                  },
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.sort),
                title: const Text(AppStrings.defaultSort),
                trailing: DropdownButton<SortOption>(
                  value: settings.defaultSort,
                  underline: const SizedBox(),
                  onChanged: (value) {
                    if (value != null) {
                      settingsNotifier.setDefaultSort(value);
                    }
                  },
                  items: SortOption.values.map((sort) {
                    return DropdownMenuItem(
                      value: sort,
                      child: Text(settingsNotifier.getSortLabel(sort)),
                    );
                  }).toList(),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.visibility),
                title: const Text(AppStrings.showHiddenFiles),
                value: settings.showHiddenFiles,
                onChanged: (_) => settingsNotifier.toggleShowHiddenFiles(),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Storage Section
          _buildSectionHeader(context, AppStrings.storage),
          _buildCard(
            context,
            children: [
              FutureBuilder<bool>(
                future: PermissionHandlerUtil.checkStoragePermission(),
                builder: (context, snapshot) {
                  final hasPermission = snapshot.data ?? false;
                  return ListTile(
                    leading: Icon(
                      hasPermission ? Icons.check_circle : Icons.error,
                      color: hasPermission ? AppColors.success : AppColors.error,
                    ),
                    title: const Text(AppStrings.permissionStatus),
                    trailing: Chip(
                      label: Text(
                        hasPermission ? AppStrings.granted : AppStrings.denied,
                        style: TextStyle(
                          color: hasPermission ? AppColors.success : AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: hasPermission 
                          ? AppColors.success.withOpacity(0.12)
                          : AppColors.error.withOpacity(0.12),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text(AppStrings.managePermission),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => openAppSettings(),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // About Section
          _buildSectionHeader(context, AppStrings.about),
          _buildCard(
            context,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Version'),
                trailing: Text(
                  '${AppStrings.appName} v${AppStrings.appVersion}',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text(AppStrings.rateApp),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  // Implement app rating
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Rate app feature coming soon')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text(AppStrings.privacyPolicy),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () async {
                  final url = Uri.parse('https://example.com/privacy');
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, {required List<Widget> children}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: children,
      ),
    );
  }

  String _getThemeLabel(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return AppStrings.light;
      case AppThemeMode.dark:
        return AppStrings.dark;
      case AppThemeMode.system:
        return AppStrings.system;
    }
  }
}
