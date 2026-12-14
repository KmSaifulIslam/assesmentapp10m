import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/debug_settings_provider.dart';
import '../providers/notices_provider.dart';
import '../providers/providers.dart';

class DebugBottomSheet extends ConsumerWidget {
  const DebugBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debugSettings = ref.watch(debugSettingsNotifierProvider);
    final debugNotifier = ref.read(debugSettingsNotifierProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bug_report, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'debug_title'.tr(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            // Simulate Fetch Error Switch
            SwitchListTile(
              title: Text('sim_fetch_error'.tr()),
              subtitle: const Text('Causes GET /notices to fail with a network error'),
              value: debugSettings.simFetchError,
              activeTrackColor: AppColors.primary,
              onChanged: (_) {
                debugNotifier.toggleFetchError();
                ref.read(noticesNotifierProvider.notifier).refreshNotices();
              },
            ),

            // Simulate Save Error Switch (Rollback test)
            SwitchListTile(
              title: Text('sim_save_error'.tr()),
              subtitle: const Text('Causes POST mark read/unread/read-all to fail & roll back'),
              value: debugSettings.simSaveError,
              activeTrackColor: AppColors.error,
              onChanged: (_) {
                debugNotifier.toggleSaveError();
              },
            ),

            // 5-Second Delay Switch for Skeleton Testing
            SwitchListTile(
              title: Text('api_delay'.tr()),
              subtitle: Text(debugSettings.isFiveSecDelay ? 'Current delay: 5.0s (Skeleton visible)' : 'Current delay: 0.5s (Fast response)'),
              value: debugSettings.isFiveSecDelay,
              activeTrackColor: AppColors.primary,
              onChanged: (_) {
                debugNotifier.toggleDelay();
              },
            ),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('Clear Local Cache & Reset State'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () async {
                  final localDs = ref.read(noticeLocalDataSourceProvider);
                  await localDs.clearAll();
                  await ref.read(noticesNotifierProvider.notifier).loadNotices();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Local storage cleared & notices reloaded.')),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
