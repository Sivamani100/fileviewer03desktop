import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'dart:ui';

class ViewerSettingsSheet extends StatelessWidget {
  final bool isNightMode;
  final bool isSinglePage;
  final VoidCallback onNightModeToggle;
  final VoidCallback onLayoutToggle;
  final VoidCallback? onRotate;

  const ViewerSettingsSheet({
    super.key,
    required this.isNightMode,
    required this.isSinglePage,
    required this.onNightModeToggle,
    required this.onLayoutToggle,
    this.onRotate,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: Theme.of(context).cardTheme.color?.withOpacity(0.9),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reader Settings',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 32),
              _buildSettingTile(
                context,
                'Night Mode',
                isNightMode ? 'On' : 'Off',
                isNightMode ? Icons.nights_stay_rounded : Icons.wb_sunny_rounded,
                onNightModeToggle,
              ),
              _buildSettingTile(
                context,
                'Layout View',
                isSinglePage ? 'Horizontal' : 'Vertical',
                isSinglePage ? Icons.view_carousel_rounded : Icons.unfold_more_rounded,
                onLayoutToggle,
              ),
              _buildSettingTile(
                context,
                'Rotate',
                '90° Clockwise',
                Icons.rotate_right_rounded,
                onRotate ?? () {},
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Apply Settings'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, String title, String value, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.premiumBlue, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(value, style: TextStyle(color: AppTheme.greyAccent, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppTheme.greyAccent),
            ],
          ),
        ),
      ),
    );
  }
}
